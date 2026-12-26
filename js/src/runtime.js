// MojaUI runtime (plan 6.2). Bundled into every widget entry; a global guard
// keeps one instance per page however many entries import it.
//
// - UI SDK elements are defined only after the LiveView has joined (the first
//   phx:page-loading-stop), never on import: the join patch would strip what
//   UI SDK wrote before it (docs/decisions/M0-01-container-strategy.md).
// - A widget's UI SDK module is loaded only once the page holds one of its
//   elements, so a host that splits its bundle downloads only what a page uses.
//   A download that fails is tried again; when every try failed, the window
//   gets `moja:load-error` with the widget's name.
// - One MutationObserver writes the wrapper's data-moja-* attributes to the
//   element's properties, only when they differ. A property write fires no
//   UI SDK event, so a server value is never echoed back.
// - moja:open, moja:close, moja:toggle and moja:set-value (from MojaUI.JS)
//   act on the element of the nearest [data-moja-root].
// - UI SDK's change events are re-sent as moja:change and moja:open-change on
//   the wrapper and pushed to the server with liveSocket.execJS
//   (docs/decisions/M1-02-push.md).
// - The server-search protocol of docs/decisions/M0-03-server-search.md: a
//   debounced query push with a sequence number, items in one JSON attribute,
//   stale replies dropped, the value re-sent after a reconnect.
// - LiveView writes the attributes of an ignored root even while a newer press
//   waits for its answer. A value or open state that arrives then belongs to an
//   older press: it is kept back, and what the server says last is written once
//   nothing is pending.
// - An answer that changes nothing is a refusal in an app that keeps the value,
//   and means nothing in one that does not, and the page looks the same. So a
//   widget goes back to the server's value only when an answer has brought one
//   of its own presses before, or when the root has data-moja-controlled.

const KEY = "__mojaUI";
const ROOT = "[data-moja-root]";
const SYNCED = [
  "data-moja-text",
  "data-moja-value-label",
  "data-moja-items",
  "data-moja-value",
  "data-moja-open",
];
// LiveView's mark on a root whose press the server has not answered. It goes with
// the answer to the newest press, in the same task as that answer's patch.
const LOCK = "data-phx-ref-lock";
const ANSWERS = ["data-moja-value", "data-moja-open"];
const CHANGE_EVENTS = ["valuechange", "checkedchange", "pressedchange"];
const OPEN_EVENTS = ["openchange"];
// A failed download is tried three times more: after 1, 3 and 9 seconds.
const RETRIES = 3;
const RETRY_AFTER = 1000;
const COMMANDS = {
  "moja:open": (el) => (el.open = true),
  "moja:close": (el) => (el.open = false),
  "moja:toggle": (el) => (el.open = !el.open),
  "moja:set-value": (el, detail) => (el.value = detail?.value ?? null),
};

export function install(win) {
  if (win[KEY]) return win[KEY];
  const doc = win.document;
  const loaders = new Map(); // name -> {load, selector, promise}
  const states = new WeakMap(); // element -> state
  let ready = false;
  let warned = false;

  const state = (el) => {
    let st = states.get(el);
    if (!st) {
      st = { sent: 0, applied: 0, dropped: 0, stale: false, labels: null, held: new Set(), asked: new Set() };
      states.set(el, st);
    }
    return st;
  };

  const elementOf = (root) =>
    [...root.children].find((c) => c.hasAttribute("data-moja-el")) ||
    root.querySelector("[data-moja-el]");

  const rootOf = (node) =>
    node && typeof node.closest === "function" ? node.closest(ROOT) : null;

  const norm = (v) => (v === undefined || v === "" ? null : v);
  const same = (a, b) =>
    Array.isArray(a) || Array.isArray(b)
      ? JSON.stringify(a) === JSON.stringify(b)
      : norm(a) === norm(b);
  const json = (raw) => {
    try {
      return raw ? JSON.parse(raw) : null;
    } catch (_e) {
      return null;
    }
  };

  // For comparing what was sent with what the server renders: several values in
  // any order are the same, and so are one item and a list of it (a single
  // toggle group renders the list and sends the item).
  const key = (v) => {
    const list = typeof v === "string" && v.startsWith("[") ? json(v) : v;
    if (!Array.isArray(list)) return String(v ?? "");
    return list.length > 1
      ? JSON.stringify(list.map(String).sort())
      : String(list[0] ?? "");
  };

  // The newest press is answered. See "An answer that changes nothing" above.
  const settle = (root, st, answered) => {
    const said = root.getAttribute("data-moja-value");
    if (answered) st.keeps ||= st.asked.has(key(said));
    else if (
      said !== null &&
      !st.stale &&
      key(said) !== st.last &&
      (st.keeps || root.hasAttribute("data-moja-controlled"))
    )
      // Written again, it reaches all who follow it, such as a picker's text.
      root.setAttribute("data-moja-value", said);
    st.asked.clear();
  };

  // Run fn once the element's class is defined.
  const whenUpgraded = (el, fn) => {
    const tag = el.localName;
    if (!tag.includes("-") || win.customElements.get(tag)) fn();
    else win.customElements.whenDefined(tag).then(fn);
  };

  const labelsOf = (el, st) => {
    if (!st.labels) {
      st.labels = new Map();
      el.itemToLabel = (v) => st.labels.get(v) ?? String(v ?? "");
    }
    return st.labels;
  };

  const syncText = (root, el) => {
    const t = json(root.getAttribute("data-moja-text"));
    if (!t || !("announcement" in el)) return;
    el.announcement = (change) => {
      if (change.type !== "results") return null;
      if (change.loading) return t.loading ?? null;
      if (change.count === 0) return t.no_results ?? null;
      if (change.count === 1) return t.one_result ?? null;
      return (t.results ?? "").replace("{count}", String(change.count));
    };
  };

  const syncLabel = (root, el, st) => {
    const value = root.getAttribute("data-moja-value");
    const label = root.getAttribute("data-moja-value-label");
    if (value && label) labelsOf(el, st).set(value, label);
  };

  const syncItems = (root, el, st) => {
    const raw = root.getAttribute("data-moja-items");
    const payload = json(raw);
    if (!payload || !("items" in el)) return;
    if (payload.seq !== undefined) {
      const seq = Number(payload.seq);
      // Replies arrive out of order: one older than the last applied is dropped.
      if (seq < st.applied) {
        st.dropped += 1;
        return;
      }
      if (seq === st.applied && st.appliedRaw === raw) return;
      st.applied = seq;
      if (seq >= st.sent) el.setAttribute("status", "idle");
    }
    st.appliedRaw = raw;
    const items = payload.items || [];
    if (st.labels || root.hasAttribute("data-moja-on-search")) {
      const labels = labelsOf(el, st);
      for (const item of items) labels.set(item.value, item.label);
    }
    el.items = items;
  };

  // An option whose value is "" ("All", as `options_for_select` takes it) is a
  // choice of its own: the control shows its label and the form sends "".
  const emptyOption = (el) =>
    (el.localName === "ui-select" || el.localName === "ui-combobox") &&
    [...el.querySelectorAll(`${el.localName}-item`)].some(
      (item) => item.getAttribute("value") === "",
    );

  const syncValue = (root, el, st, initial) => {
    // While the LiveView rejoins, the new process renders a value that form
    // recovery could not give it; the element keeps its own (M0-03).
    if (st.stale) st.missed = true;
    if (st.stale || !("value" in el)) return;
    const raw = root.getAttribute("data-moja-value");
    if (raw === null) return;
    let next = raw === "" && !emptyOption(el) ? null : raw;
    // A calendar for a range has no list to show while it is empty.
    const many =
      Array.isArray(el.value) ||
      (el.localName === "ui-calendar" && el.mode !== "single");
    if (next && raw.startsWith("[") && many) next = json(raw);
    // On first sight an empty server value leaves the markup's default alone.
    if (initial && next === null) return;
    if (!same(el.value, next)) el.value = next;
    if (!initial) showMonthOf(el, next);
  };

  // A calendar given a new value by the server turns to its month, as it does
  // for a first value; a value in a month already on show leaves the view alone.
  const showMonthOf = (el, value) => {
    if (el.localName !== "ui-calendar" || !el.api) return;
    const first = Array.isArray(value) ? value[0] : value;
    const month = /^\d{4}-\d{2}/.exec(first || "")?.[0];
    if (!month) return;
    const shown = Math.max(1, Number(el.months) || 1);
    const [y, m] = el.api.getMonth().split("-").map(Number);
    const at = Number(month.slice(0, 4)) * 12 + Number(month.slice(5, 7));
    if (at >= y * 12 + m && at < y * 12 + m + shown) return;
    el.api.setMonth(month);
  };

  const syncOpen = (root, el) => {
    const raw = root.getAttribute("data-moja-open");
    if (raw === null || !("open" in el)) return;
    const next = raw === "true";
    if (Boolean(el.open) !== next) el.open = next;
  };

  const bind = (root, el, st) => {
    if (st.bound || !root.hasAttribute("data-moja-on-search")) return;
    st.bound = true;
    // The query input has no name, but its input and change events would
    // still reach the form's phx-change: stop them at the wrapper.
    const stop = (e) => {
      if (e.target !== el && el.contains(e.target) && e.target.matches("input"))
        e.stopPropagation();
    };
    root.addEventListener("input", stop);
    root.addEventListener("change", stop);
  };

  function sync(root, names = SYNCED, initial = false) {
    const el = elementOf(root);
    if (!el) return;
    const st = state(el);
    const tag = el.localName;
    if (tag.includes("-") && !win.customElements.get(tag)) {
      // Not upgraded yet: a property set now would shadow the class's own
      // accessor. Sync everything once the element is defined.
      if (st.waiting) return;
      st.waiting = true;
      win.customElements.whenDefined(tag).then(() => {
        st.waiting = false;
        sync(root, SYNCED, true);
      });
      return;
    }
    bind(root, el, st);
    if (!initial && root.hasAttribute(LOCK)) {
      for (const n of names) if (ANSWERS.includes(n)) st.held.add(n);
      names = names.filter((n) => !ANSWERS.includes(n));
    } else if (st.held.size) {
      names = [...names, ...st.held];
      st.held.clear();
    }
    if (st.asked.size && !root.hasAttribute(LOCK))
      settle(root, st, names.includes("data-moja-value"));
    if (names.includes("data-moja-text")) syncText(root, el);
    if (names.includes("data-moja-value-label")) syncLabel(root, el, st);
    if (names.includes("data-moja-items")) syncItems(root, el, st);
    if (names.includes("data-moja-value")) syncValue(root, el, st, initial);
    if (names.includes("data-moja-open")) syncOpen(root, el);
  }

  const rootsIn = (node) => {
    if (node.nodeType !== 1) return [];
    const found = [...node.querySelectorAll(ROOT)];
    if (node.matches(ROOT)) found.unshift(node);
    return found;
  };

  const changed = (records) => {
    if (ready) loadUsed(records);
    const byRoot = new Map();
    for (const r of records) {
      if (r.type === "attributes") {
        if (!r.target.matches(ROOT)) continue;
        // A root added in this batch is synced whole ("initial").
        if (byRoot.get(r.target) === "initial") continue;
        if (!byRoot.has(r.target)) byRoot.set(r.target, new Set());
        byRoot.get(r.target).add(r.attributeName);
      } else if (ready) {
        for (const n of r.addedNodes)
          for (const root of rootsIn(n)) byRoot.set(root, "initial");
      }
    }
    for (const [root, names] of byRoot) {
      if (names === "initial") sync(root, SYNCED, true);
      else
        sync(
          root,
          SYNCED.filter((n) => names.has(n)),
        );
    }
  };
  const observer = new win.MutationObserver(changed);
  observer.observe(doc.documentElement, {
    subtree: true,
    childList: true,
    attributes: true,
    attributeFilter: [...SYNCED, LOCK],
  });

  // --- Server pushes ------------------------------------------------------

  const push = (root, attr, payload) => {
    const encoded = root.getAttribute(attr);
    if (!encoded) return;
    const ls = win.liveSocket;
    if (!ls || typeof ls.execJS !== "function") {
      if (!warned) {
        warned = true;
        win.console.warn(
          "moja_ui: window.liveSocket is not set, so widget events cannot reach the server. Keep `window.liveSocket = liveSocket` in app.js.",
        );
      }
      return;
    }
    const ops = json(encoded);
    if (!Array.isArray(ops)) return;
    const merged = ops.map(([op, args]) =>
      op === "push"
        ? [op, { ...args, value: { ...(args.value || {}), ...payload } }]
        : [op, args],
    );
    ls.execJS(root, JSON.stringify(merged));
  };

  // The component's logical id: data-moja-id, which MojaUI.SDK.sdk_root
  // renders from the caller's id. The wrapper's DOM id may carry a remount
  // hash ("fruit-1a2b3c"), so it is only the fallback.
  const idOf = (root) => root.getAttribute("data-moja-id") || root.id;

  const emit = (root, kind, value) => {
    const change = kind === "change";
    // A group whose value is an array but holds at most one item (a single
    // toggle group) sends that item, or null.
    if (change && Array.isArray(value) && root.hasAttribute("data-moja-single"))
      value = value[0] ?? null;
    const id = idOf(root);
    const detail = change ? { id, value } : { id, open: !!value };
    root.dispatchEvent(
      new win.CustomEvent(change ? "moja:change" : "moja:open-change", {
        bubbles: true,
        detail,
      }),
    );
    push(
      root,
      change ? "data-moja-on-change" : "data-moja-on-open-change",
      detail,
    );
    if (change && root.hasAttribute(LOCK)) {
      const st = state(elementOf(root));
      st.asked.add((st.last = key(value)));
    }
  };

  // UI SDK's events do not bubble (they are composed), so one capture
  // listener on window sees them all. They are requests that a listener may
  // cancel, so the relay runs last at the target and skips a cancelled one.
  //
  // Only the root's own element speaks for the widget: a part inside it (a
  // ui-toggle in a ui-toggle-group fires pressedchange before the group's
  // valuechange) is not relayed.
  const relay = (kind) => (e) => {
    const target = e.target;
    const root = rootOf(target);
    if (!root || target !== elementOf(root)) return;
    // A sub-menu opens and closes inside its menu: that is not the menu's own
    // open state, so it is never pushed as the root's.
    if (kind === "open" && target.localName === "ui-menu-sub") return;
    // A widget whose value is more than its element's (a date with a time)
    // sends its own change, through `emit`.
    if (kind === "change" && root.hasAttribute("data-moja-own-change")) return;
    const after = (ev) => {
      target.removeEventListener(e.type, after);
      if (ev === e && !e.defaultPrevented) emit(root, kind, e.detail?.value);
    };
    target.addEventListener(e.type, after);
  };
  for (const type of CHANGE_EVENTS)
    win.addEventListener(type, relay("change"), true);
  for (const type of OPEN_EVENTS)
    win.addEventListener(type, relay("open"), true);

  // Server search: debounced query with a sequence number.
  win.addEventListener(
    "querychange",
    (e) => {
      const root = rootOf(e.target);
      if (!root || !root.hasAttribute("data-moja-on-search")) return;
      const el = elementOf(root);
      if (e.target !== el) return;
      const { value, reason, composing } = e.detail || {};
      if (composing || reason !== "input-change") return;
      const st = state(el);
      win.clearTimeout(st.timer);
      el.setAttribute("status", "loading");
      const wait = Number(root.getAttribute("data-moja-debounce") || 200);
      st.timer = win.setTimeout(() => {
        st.sent += 1;
        push(root, "data-moja-on-search", {
          id: idOf(root),
          q: value,
          seq: st.sent,
        });
      }, wait);
    },
    true,
  );

  // --- Commands from MojaUI.JS ---------------------------------------------

  for (const [name, run] of Object.entries(COMMANDS)) {
    win.addEventListener(name, (e) => {
      // A widget added or patched in this same task is synced first: synced
      // after the command, the server's value would undo it.
      const records = observer.takeRecords();
      if (records.length) changed(records);
      const root = rootOf(e.target);
      const el = root && elementOf(root);
      if (el) whenUpgraded(el, () => run(el, e.detail));
    });
  }

  // --- Defining the elements after the LiveView joins -----------------------

  const load = (name, entry) => {
    if (!entry.promise) {
      const attempt = async (left, wait) => {
        try {
          return await entry.load();
        } catch (error) {
          if (left === 0) throw error;
          await new Promise((done) => win.setTimeout(done, wait));
          return attempt(left - 1, wait * 3);
        }
      };
      entry.promise = attempt(RETRIES, RETRY_AFTER).catch((error) => {
        // The next element of this kind starts it over.
        entry.promise = null;
        win.console.error(`moja_ui: ${name} did not load`, error);
        win.dispatchEvent(
          new win.CustomEvent("moja:load-error", { detail: { name, error } }),
        );
      });
    }
    return entry.promise;
  };

  const uses = (node, selector) =>
    !selector ||
    (typeof node.matches === "function" && node.matches(selector)) ||
    node.querySelector(selector) !== null;

  // The widgets whose elements a patch has just brought to the page.
  const loadUsed = (records) => {
    const waiting = [...loaders].filter(([, entry]) => !entry.promise);
    if (waiting.length === 0) return;
    for (const r of records)
      for (const node of r.addedNodes)
        if (node.nodeType === 1)
          for (const [name, entry] of waiting)
            if (!entry.promise && uses(node, entry.selector)) load(name, entry);
  };

  const start = () => {
    if (ready) return;
    ready = true;
    for (const [name, entry] of loaders)
      if (uses(doc, entry.selector)) load(name, entry);
    for (const root of doc.querySelectorAll(ROOT)) sync(root, SYNCED, true);
  };

  const joined = () => {
    const views = doc.querySelectorAll("[data-phx-session]");
    // No LiveView on the page: nothing will patch it.
    if (views.length === 0) return true;
    return [...views].some((v) => v.classList.contains("phx-connected"));
  };

  // A rejoin renders the page again from a new process. Mark the roots stale
  // for its patch; afterwards re-send each form value (M0-03), and give a
  // calendar the value the server rendered meanwhile. A dropped
  // socket starts with kind "error" (LiveView's displayError) and no "initial"
  // start: the channel rejoins by itself and the join's original stop callback
  // fires again, with kind "initial". So both kinds mark the roots stale, and
  // the "initial" stop (or an "error" one, should LiveView ever send it)
  // clears them.
  const REJOIN = ["initial", "error"];
  win.addEventListener("phx:page-loading-start", (e) => {
    if (!ready || !REJOIN.includes(e.detail?.kind)) return;
    for (const root of doc.querySelectorAll(ROOT)) {
      const el = elementOf(root);
      if (!el) continue;
      const st = state(el);
      st.stale = true;
      st.asked.clear();
      // A choice the server has not answered (LiveView's mark on the element
      // that pushed) is lost with the socket. The rendered value never changed
      // for it, so the rejoin may bring no change to notice either.
      if (root.hasAttribute("data-phx-ref-src")) st.missed = true;
    }
  });
  win.addEventListener("phx:page-loading-stop", (e) => {
    if (!ready) return start();
    if (!REJOIN.includes(e.detail?.kind)) return;
    // The join patch's attribute records reach the observer in a microtask
    // queued before this one, so they are still ignored.
    queueMicrotask(() => {
      for (const root of doc.querySelectorAll(ROOT)) {
        const el = elementOf(root);
        const st = el && states.get(el);
        if (!st || !st.stale) continue;
        st.stale = false;
        // A calendar has no form value to give back to the new process, so a day
        // that process does not know would stay marked: it shows the server's.
        // Written again, the value reaches all who follow it, such as the text
        // on a date picker's button.
        const shown = root.getAttribute("data-moja-value");
        if (st.missed && el.localName === "ui-calendar" && shown !== null)
          root.setAttribute("data-moja-value", shown);
        st.missed = false;
        if (el.name && el.value != null && (el.value !== "" || emptyOption(el)))
          el.dispatchEvent(new win.Event("input", { bubbles: true }));
      }
    });
  });

  const api = {
    // Called by each widget entry: load() imports the UI SDK module, and the
    // selector finds the elements that need it. Without one it is always loaded.
    register(name, loadFn, selector) {
      if (!loaders.has(name)) loaders.set(name, { load: loadFn, selector });
      const entry = loaders.get(name);
      return ready && uses(doc, entry.selector) ? load(name, entry) : undefined;
    },
    // Fetches a widget's code before the page holds one, so the first dialog
    // opens without a wait. One quiet try: a failure is no news, the widget's
    // first element loads it the usual way.
    preload(name) {
      const entry = loaders.get(name);
      if (!ready || !entry) return Promise.resolve(false);
      if (entry.promise) return entry.promise.then(() => !!entry.promise);
      return Promise.resolve()
        .then(() => entry.load())
        .then(
          (mod) => {
            entry.promise ||= Promise.resolve(mod);
            return true;
          },
          () => false,
        );
    },
    // For a widget that sends its own change (data-moja-own-change).
    emit,
    isReady: () => ready,
    sync: (root) => sync(root, SYNCED, true),
    state,
  };
  win[KEY] = api;

  if (doc.readyState === "loading") {
    doc.addEventListener("DOMContentLoaded", () => joined() && start(), {
      once: true,
    });
  } else if (joined()) {
    start();
  }
  return api;
}

export function register(name, load, selector) {
  return install(window).register(name, load, selector);
}

if (typeof window !== "undefined") install(window);
