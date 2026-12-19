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
// - copies the wrapper's data-moja-invalid and data-moja-describedby to the
//   button's aria-invalid and aria-describedby, so a validation updates the
//   button without mounting the combobox again (which would close the list).
import { register } from "./runtime.js";

const ROOT = "[data-moja-combobox]";
const WATCHED = [
  "data-moja-value",
  "data-moja-invalid",
  "data-moja-describedby",
];

function install(win) {
  if (win.__mojaCombobox) return;
  win.__mojaCombobox = true;
  const doc = win.document;

  const rootOf = (node) =>
    node && typeof node.closest === "function" ? node.closest(ROOT) : null;
  const elementOf = (root) => root.querySelector(":scope > [data-moja-el]");
  const buttonOf = (root) => root.querySelector("ui-combobox-trigger > button");

  const labelOf = (root, el, value) => {
    const item = [...root.querySelectorAll("ui-combobox-item[value]")].find(
      (i) => i.getAttribute("value") === value,
    );
    if (item) return item.getAttribute("label") || item.textContent.trim();
    if (typeof el.itemToLabel === "function") {
      const label = el.itemToLabel(value);
      if (label) return label;
    }
    return value;
  };

  const showValue = (root, el, value) => {
    const button = buttonOf(root);
    const slot = button && button.querySelector("[data-moja-combobox-value]");
    if (!slot) return;
    if (!button.hasAttribute("data-moja-placeholder"))
      button.setAttribute("data-moja-placeholder", slot.textContent.trim());
    const values = Array.isArray(value)
      ? value
      : value === null || value === undefined || value === ""
        ? []
        : [value];
    const text = values.map((v) => labelOf(root, el, String(v))).join(", ");
    slot.textContent = text || button.getAttribute("data-moja-placeholder");
    button.toggleAttribute("data-placeholder", !text);
  };

  const syncAria = (root) => {
    const button = buttonOf(root);
    if (!button) return;
    const invalid = root.getAttribute("data-moja-invalid") === "true";
    if (invalid) button.setAttribute("aria-invalid", "true");
    else button.removeAttribute("aria-invalid");
    const ids = root.getAttribute("data-moja-describedby");
    if (ids) button.setAttribute("aria-describedby", ids);
    else button.removeAttribute("aria-describedby");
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
      if (e.detail?.value === true) e.target.query = "";
    },
    true,
  );

  win.addEventListener(
    "openchangecomplete",
    (e) => {
      const root = rootOf(e.target);
      if (!root || e.target !== elementOf(root) || e.detail?.value) return;
      const active = doc.activeElement;
      const inside = active && root.contains(active);
      const lost = !active || active === doc.body;
      const button = buttonOf(root);
      if (button && (lost || (inside && active !== button))) button.focus();
    },
    true,
  );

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
      if (!el || !el.open || !input.matches?.("ui-combobox-input input"))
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
      syncAria(root);
      const el = elementOf(root);
      if (el) whenDefined(el, () => showValue(root, el, el.value));
    }
  }).observe(doc.documentElement, {
    subtree: true,
    childList: true,
    attributes: true,
    attributeFilter: WATCHED,
  });

  const bindAll = () => doc.querySelectorAll(ROOT).forEach(bindRoot);
  if (doc.readyState === "loading")
    doc.addEventListener("DOMContentLoaded", bindAll, { once: true });
  else bindAll();
}

if (typeof window !== "undefined") install(window);

register("combobox", () => import("@ui-sdk/web/combobox"));
