// The combobox widget: UI SDK's combobox elements, defined by the runtime once
// the LiveView has joined (docs/decisions/M0-01-container-strategy.md), with
// the server-search protocol of docs/decisions/M0-03-server-search.md in the
// runtime.
//
// The combobox puts its search field inside the popup, opened by a button that
// shows the chosen label (shadcn's popover + command). UI SDK leaves that
// button to the page, so this entry:
//
// - writes the chosen label (or the placeholder) into the button, after a
//   user's choice and after a value the server set;
// - empties the search field each time the list opens, and gives the focus
//   back to the button when the list closes with the focus inside it;
// - in the variant that is typed into, leaves the text and the focus to UI SDK,
//   and tells it the labels of the choices the page began with;
// - names the button of each chip in the page's language;
// - copies the wrapper's data-moja-invalid and data-moja-describedby to the
//   button's aria-invalid and aria-describedby, so a validation updates the
//   button without mounting the combobox again (which would close the list).
import { register } from "./runtime.js";
import { ARIA_WATCHED, syncTriggerAria } from "./shared/trigger_aria.js";

const ROOT = "[data-moja-combobox]";
const WATCHED = ["data-moja-value", ...ARIA_WATCHED];

function install(win) {
  if (win.__mojaCombobox) return;
  win.__mojaCombobox = true;
  const doc = win.document;

  const rootOf = (node) =>
    node && typeof node.closest === "function" ? node.closest(ROOT) : null;
  const elementOf = (root) => root.querySelector(":scope > [data-moja-el]");
  const buttonOf = (root) => root.querySelector("ui-combobox-trigger > button");

  const typed = (root) => root.getAttribute("data-moja-combobox") === "input";
  const fieldOf = (root) => root.querySelector("ui-combobox-input input");
  // What carries the error and the description: the field, or the button.
  const controlOf = (root) => (typed(root) ? fieldOf(root) : buttonOf(root));

  const itemLabel = (root, value) => {
    const item = [...root.querySelectorAll("ui-combobox-item[value]")].find(
      (i) => i.getAttribute("value") === value,
    );
    return item && (item.getAttribute("label") || item.textContent.trim());
  };

  const labelOf = (root, el, value) => {
    const label = itemLabel(root, value);
    if (label) return label;
    if (typeof el.itemToLabel === "function") {
      const known = el.itemToLabel(value);
      if (known) return known;
    }
    return value;
  };

  // The options are in the page while the list is closed, but UI SDK learns
  // their labels only when it opens. A server search has its own (runtime.js).
  const bindLabels = (root, el) => {
    if (!typed(root) || root.hasAttribute("data-moja-on-search")) return;
    el.itemToLabel = (value) =>
      itemLabel(root, String(value)) ?? String(value ?? "");
  };

  const nameChips = (root) => {
    const text = root.getAttribute("data-moja-remove-text");
    if (!text) return;
    for (const chip of root.querySelectorAll("ui-combobox-chip")) {
      const button = chip.querySelector("ui-combobox-chip-remove > button");
      const name = text.replace("{label}", chip.textContent.trim());
      if (button && button.getAttribute("aria-label") !== name)
        button.setAttribute("aria-label", name);
    }
  };

  const showValue = (root, el, value) => {
    if (typed(root)) return queueMicrotask(() => nameChips(root));
    const button = buttonOf(root);
    const slot = button && button.querySelector("[data-moja-combobox-value]");
    if (!slot) return;
    const values = Array.isArray(value)
      ? value
      : value === null || value === undefined
        ? []
        : [value];
    const text = values.map((v) => labelOf(root, el, String(v))).join(", ");
    slot.textContent = text || button.getAttribute("data-moja-placeholder");
    button.toggleAttribute("data-placeholder", !text);
  };

  // The search field has no name, but its input and change events would
  // still reach the form's phx-change (one push per keystroke): stop them at
  // the wrapper. UI SDK listens below it; the element's own input (a chosen
  // value) is not stopped. The runtime does this only for server search.
  const bound = new WeakSet();
  const bindRoot = (root) => {
    if (bound.has(root)) return;
    bound.add(root);
    const stop = (e) => {
      const el = elementOf(root);
      if (
        el &&
        e.target !== el &&
        el.contains(e.target) &&
        e.target.matches("input")
      )
        e.stopPropagation();
    };
    root.addEventListener("input", stop);
    root.addEventListener("change", stop);
  };

  const whenDefined = (el, fn) => {
    if (win.customElements.get(el.localName)) fn();
    else win.customElements.whenDefined(el.localName).then(fn);
  };

  // A user's choice (or a form reset). Runs after UI SDK has applied it.
  win.addEventListener(
    "valuechange",
    (e) => {
      const root = rootOf(e.target);
      if (!root || e.target !== elementOf(root)) return;
      const el = e.target;
      queueMicrotask(
        () => !e.defaultPrevented && showValue(root, el, el.value),
      );
    },
    true,
  );

  win.addEventListener(
    "openchange",
    (e) => {
      const root = rootOf(e.target);
      if (!root || e.target !== elementOf(root)) return;
      // Each opening starts with an empty search, as shadcn's command does.
      if (e.detail?.value !== true || typed(root)) return;
      e.target.query = "";
      // Pressed again while it was still closing, the popup opens without the browser
      // seeing a new one: nothing gives the focus to the field, which is inert until then.
      const field = fieldOf(root);
      const focus = (frames) => {
        if (!frames || !e.target.open || !field?.isConnected) return;
        if (!field.closest("[inert]")) {
          if (!field.closest("ui-combobox-content").contains(doc.activeElement))
            field.focus({ preventScroll: true });
          return;
        }
        win.requestAnimationFrame(() => focus(frames - 1));
      };
      win.requestAnimationFrame(() => focus(60));
    },
    true,
  );

  win.addEventListener(
    "openchangecomplete",
    (e) => {
      const root = rootOf(e.target);
      if (!root || e.target !== elementOf(root) || e.detail?.value) return;
      if (typed(root)) return;
      const active = doc.activeElement;
      const inside = active && root.contains(active);
      const lost = !active || active === doc.body;
      const button = buttonOf(root);
      if (button && (lost || (inside && active !== button))) button.focus();
    },
    true,
  );

  // The clear button goes with the choice it cleared: the focus stays.
  win.addEventListener("click", (e) => {
    const clear = e.target.closest?.("ui-combobox-clear");
    const root = rootOf(clear);
    if (root) win.setTimeout(() => controlOf(root)?.focus());
  });

  // Home and End in the search field move the highlight to the first and the
  // last option, as shadcn's command does (UI SDK leaves them to the caret).
  // UI SDK's own step to the ends is Cmd+ArrowUp / Cmd+ArrowDown.
  win.addEventListener(
    "keydown",
    (e) => {
      if (e.key !== "Home" && e.key !== "End") return;
      if (e.altKey || e.ctrlKey || e.metaKey || e.shiftKey) return;
      const input = e.target;
      const root = rootOf(input);
      const el = root && elementOf(root);
      // In a field on the page they move the caret, as in any text field.
      if (
        !el ||
        !el.open ||
        typed(root) ||
        !input.matches?.("ui-combobox-input input")
      )
        return;
      e.preventDefault();
      input.dispatchEvent(
        new win.KeyboardEvent("keydown", {
          key: e.key === "Home" ? "ArrowUp" : "ArrowDown",
          metaKey: true,
          bubbles: true,
          cancelable: true,
        }),
      );
    },
    true,
  );

  // A value set by the server (the runtime writes the property, which fires
  // no event), and the error state. This observer is created after the
  // runtime's, so it sees each batch after the runtime has applied it.
  new win.MutationObserver((records) => {
    const roots = new Set();
    for (const r of records) {
      if (r.type === "attributes") {
        if (r.target.matches(ROOT)) roots.add(r.target);
      } else {
        for (const n of r.addedNodes) {
          if (n.nodeType !== 1) continue;
          if (n.matches(ROOT)) roots.add(n);
          for (const root of n.querySelectorAll(ROOT)) roots.add(root);
        }
      }
    }
    for (const root of roots) {
      bindRoot(root);
      syncTriggerAria(root, controlOf(root));
      const el = elementOf(root);
      if (el)
        whenDefined(el, () => {
          bindLabels(root, el);
          showValue(root, el, el.value);
        });
    }
  }).observe(doc.documentElement, {
    subtree: true,
    childList: true,
    attributes: true,
    attributeFilter: WATCHED,
  });

  const bindAll = () =>
    doc.querySelectorAll(ROOT).forEach((root) => {
      bindRoot(root);
      const el = elementOf(root);
      if (el)
        whenDefined(el, () => {
          bindLabels(root, el);
          if (typed(root)) showValue(root, el, el.value);
        });
    });
  if (doc.readyState === "loading")
    doc.addEventListener("DOMContentLoaded", bindAll, { once: true });
  else bindAll();
}

if (typeof window !== "undefined") install(window);

register("combobox", () => import("@ui-sdk/web/combobox"), "ui-combobox");
