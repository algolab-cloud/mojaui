// What a person does to an element with a phx-* attribute runs the commands in
// it. The same attributes and the same order of things as in LiveView.
import { execJS } from "./commands.js";
import { setClass } from "./keep.js";
import { arrived, bindDrops, describe, track } from "./uploads.js";

const visible = (el) => el.getClientRects().length > 0;
const closest = (node, attribute) => {
  for (let el = node instanceof Element ? node : node?.parentElement; el; el = el.parentElement) {
    if (el.hasAttribute(attribute)) return el.disabled ? null : el;
  }
  return null;
};

export function bind() {
  let pressedOn = null;
  window.addEventListener("mousedown", (e) => (pressedOn = e.target), true);
  window.addEventListener("click", (e) => {
    const start = e.detail === 0 ? e.target : (pressedOn ?? e.target);
    pressedOn = null;
    away(e, start);
    const el = closest(e.target, "phx-click");
    if (!el) return;
    if (el.getAttribute("href") === "#") e.preventDefault();
    // Its last press is not answered yet.
    if (el.hasAttribute("data-phx-ref-src")) return;
    later(el, e, () => run(el, "phx-click", "click", e));
  });

  for (const type of ["keydown", "keyup"])
    window.addEventListener(type, (e) => {
      const key = { key: e.key };
      const el = closest(e.target, `phx-${type}`);
      const fits = (one) =>
        !one.hasAttribute("phx-key") ||
        one.getAttribute("phx-key").toLowerCase() === e.key?.toLowerCase();
      if (el) {
        if (fits(el)) later(el, e, () => run(el, `phx-${type}`, type, e, key));
        return;
      }
      for (const one of document.querySelectorAll(`[phx-window-${type}]`))
        if (fits(one)) later(one, e, () => run(one, `phx-window-${type}`, type, e, key));
    });

  for (const [type, event] of [["focus", "focusin"], ["blur", "focusout"]])
    window.addEventListener(event, (e) => {
      const el = e.target instanceof Element && e.target;
      if (el && el.hasAttribute(`phx-${type}`)) run(el, `phx-${type}`, type, e);
    });

  window.addEventListener("input", change);
  window.addEventListener("change", change);
  window.addEventListener("submit", submit);
  window.addEventListener("reset", (e) => {
    for (const el of e.target.elements ?? []) used.delete(el);
  });
  bindDrops(setClass);
}

function run(el, attribute, type, event, more = {}) {
  execJS(el, el.getAttribute(attribute), type, event, { values: more });
}

function away(event, start) {
  if (!(start instanceof Element) || !visible(start)) return;
  for (const el of document.querySelectorAll("[phx-click-away]"))
    if (!el.contains(start) && visible(el)) run(el, "phx-click-away", "click", event);
}

// --- Forms ------------------------------------------------------------------

const used = new WeakSet(); // fields that the person has touched
const lastInput = new WeakMap();
let count = 0;

function change(event) {
  const el = event.target;
  const own = el.getAttribute?.("phx-change");
  const encoded = own ?? el.form?.getAttribute("phx-change");
  if (!encoded) return;
  if (el.type === "number" && el.validity?.badInput) return;
  // A browser sends `input` and then `change` for the same thing.
  const now = count++;
  const last = lastInput.get(el);
  if (event.type === "change" && last === now - 1) return;
  if (event.type === "input") lastInput.set(el, now);
  if (el.type === "file" && el.files.length) track(el);

  later(el, event, () => {
    used.add(el);
    const values = { _target: el.name ?? "", ...(own ? { [el.name]: el.value } : unused(el.form)) };
    if (el.type === "file") Object.assign(values, describe(el.form));
    execJS(el, encoded, "change", event, { form: el.form, values });
  });
}

// _unused_name says that a field was not touched yet: moja.Used reads it, so
// that an empty field is not called wrong before its turn.
function unused(form) {
  const state = {};
  for (const el of form.elements)
    if (el.name && !(el instanceof HTMLButtonElement)) {
      state[el.name] ??= { used: false, hidden: true };
      state[el.name].used ||= used.has(el);
      state[el.name].hidden &&= el.type === "hidden";
    }
  return Object.fromEntries(
    Object.entries(state)
      .filter(([, { used, hidden }]) => !used && !hidden)
      .map(([name]) => [name.replace(/([^[]*)(\]?)$/, "_unused_$1$2"), ""]),
  );
}

function submit(event) {
  const form = event.target;
  const encoded = form.getAttribute("phx-submit");
  if (!encoded) return;
  event.preventDefault();
  for (const el of form.elements) {
    used.add(el);
    waiting.get(el)?.drop();
  }
  const { submitter } = event;
  const values = submitter?.name ? { [submitter.name]: submitter.value } : {};
  // Its files first. With a mistake in one of them it is not sent.
  const ready = arrived(form);
  if (!ready) return;
  const focused = document.activeElement;
  focused?.blur?.();
  const release = hold(form);
  const back = () => {
    if (focused?.isConnected && document.activeElement === document.body) focused.focus({ preventScroll: true });
  };
  const go = () => {
    let sent = null;
    const extra = { form, values, release, sent: (one) => (sent ??= one) };
    execJS(form, encoded, "submit", event, extra);
    if (!sent) release();
    void Promise.resolve(sent).then(back);
  };
  if (ready === true) return go();
  void ready.then((all) => {
    if (all) return go();
    release();
    back();
  });
}

// A form on its way is not sent twice, and nothing in it changes.
function hold(form) {
  const ours = [...form.elements].filter((el) => !el.closest("[phx-update=ignore]"));
  const undo = [];
  for (const el of ours) {
    const name = el.matches("button, input[type=file]") ? "disabled" : el.matches("input, textarea") ? "readOnly" : null;
    if (!name || el[name]) continue;
    el[name] = true;
    undo.push(() => (el[name] = false));
  }
  return () => undo.splice(0).forEach((one) => one());
}

// --- phx-debounce and phx-throttle ------------------------------------------

const waiting = new WeakMap();

function later(el, event, run) {
  const debounce = el.getAttribute("phx-debounce");
  const throttle = el.getAttribute("phx-throttle");
  if (debounce === null && throttle === null) return run();
  waiting.get(el)?.drop();
  const leave = () => state.go();
  const state = {
    drop() {
      clearTimeout(state.timer);
      el.removeEventListener("blur", leave);
      waiting.delete(el);
    },
    go() {
      state.drop();
      if (el.isConnected) run();
    },
  };
  if (debounce !== null) {
    waiting.set(el, state);
    el.addEventListener("blur", leave, { once: true });
    if (debounce !== "blur") state.timer = setTimeout(state.go, Number(debounce || 300));
    return;
  }
  const last = throttled.get(el);
  const again = event.type === "keydown" && last?.key !== event.key;
  if (last && !again && performance.now() - last.at < Number(throttle || 300)) return;
  throttled.set(el, { at: performance.now(), key: event.key });
  run();
}

const throttled = new WeakMap();
