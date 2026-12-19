// The glue for checkbox items, radio items and sub-menus of UI SDK's menu: two
// small pieces that the menu_extras, context_menu and menubar entries share
// (this file is not an entry: each entry loads the `menu` module itself).
//
// 1. A choice reaches the server. UI SDK's checkedchange (a checkbox item)
//    and valuechange (a radio group) are not the menu's own change, so the
//    runtime's wrapper-level on_change cannot tell which item changed. Each
//    item or group carries its own `data-moja-on-change` (the encoded
//    JS.push); this file runs it with the menu's id and the choice.
// 2. The server sets a choice. The wrapper is phx-update="ignore", so a state
//    the server changes later travels as two wrapper attributes,
//    data-moja-menu-checked ({"item": true}) and data-moja-menu-values
//    ({"group": "value"}). The items' own `checked` and `value` attributes
//    are written only when they differ, and such a write fires no UI SDK
//    event, so the server never gets its own change back
//    (docs/decisions/M1-02-push.md). The server's state then controls the
//    items: a person's choice is a request that the server answers with the
//    new state.
const CHECKED = "data-moja-menu-checked";
const VALUES = "data-moja-menu-values";
const ROOT = "[data-moja-root]";

const json = (raw) => {
  try {
    return raw ? JSON.parse(raw) : null;
  } catch (_e) {
    return null;
  }
};

// --- 1. A choice reaches the server -----------------------------------------

function push(el, payload) {
  const ops = json(el.getAttribute("data-moja-on-change"));
  const ls = window.liveSocket;
  if (!Array.isArray(ops) || !ls || typeof ls.execJS !== "function") return;
  const root = el.closest(ROOT);
  const id = root?.getAttribute("data-moja-id") ?? root?.id;
  const merged = ops.map(([op, args]) =>
    op === "push"
      ? [op, { ...args, value: { ...(args.value || {}), id, ...payload } }]
      : [op, args],
  );
  ls.execJS(el, JSON.stringify(merged));
}

// UI SDK's events do not bubble, so one capture listener on window sees them
// all. A request a listener cancelled is not a change: relay it only when
// nothing cancelled it by the time the target's own listeners have run.
const relay = (type, payload) => (e) => {
  const target = e.target;
  if (!target.hasAttribute?.("data-moja-on-change")) return;
  const after = (ev) => {
    target.removeEventListener(type, after);
    if (ev === e && !e.defaultPrevented) push(target, payload(target, e));
  };
  target.addEventListener(type, after);
};

window.addEventListener(
  "checkedchange",
  relay("checkedchange", (el, e) => ({
    item: el.getAttribute("value"),
    checked: Boolean(e.detail?.value),
  })),
  true,
);
window.addEventListener(
  "valuechange",
  relay("valuechange", (el, e) => ({
    group: el.getAttribute("data-moja-group"),
    value: e.detail?.value ?? null,
  })),
  true,
);

// --- 2. The server sets a choice --------------------------------------------

const TAGS = ["ui-menu-checkbox-item", "ui-menu-radio-group"];

// UI SDK reads a state the page controls from the `checked` attribute of a
// checkbox item and the `value` attribute of a radio group. Writing the
// property `false` (or `null`) would only remove the attribute, which hands
// the state back to the item's own memory, so the attribute is written
// instead: "false" is false, and an empty `value` chooses nothing, as UI SDK's
// own data menus do. An attribute write fires no UI SDK event.
function apply(root) {
  const checked = json(root.getAttribute(CHECKED));
  const values = json(root.getAttribute(VALUES));
  if (checked) {
    for (const item of root.querySelectorAll("ui-menu-checkbox-item")) {
      const key = item.getAttribute("value");
      if (!(key in checked)) continue;
      const next = String(Boolean(checked[key]));
      if (item.getAttribute("checked") !== next)
        item.setAttribute("checked", next);
    }
  }
  if (values) {
    for (const group of root.querySelectorAll("ui-menu-radio-group")) {
      const key = group.getAttribute("data-moja-group");
      if (!(key in values)) continue;
      const next = values[key] ?? "";
      if (group.getAttribute("value") !== next)
        group.setAttribute("value", next);
    }
  }
}

// Properties written before UI SDK upgrades an element would shadow its own
// accessors: wait until both elements are defined.
const defined = () =>
  Promise.all(TAGS.map((tag) => window.customElements.whenDefined(tag)));

const run = (root) => defined().then(() => apply(root));

const watch = () => {
  const doc = document;
  for (const root of doc.querySelectorAll(`[${CHECKED}],[${VALUES}]`))
    run(root);
  new MutationObserver((records) => {
    const roots = new Set();
    for (const r of records) {
      if (r.type === "attributes") roots.add(r.target);
      else
        for (const n of r.addedNodes) {
          if (n.nodeType !== 1) continue;
          if (n.matches(`[${CHECKED}],[${VALUES}]`)) roots.add(n);
          for (const el of n.querySelectorAll(`[${CHECKED}],[${VALUES}]`))
            roots.add(el);
        }
    }
    for (const root of roots) run(root);
  }).observe(doc.documentElement, {
    subtree: true,
    childList: true,
    attributes: true,
    attributeFilter: [CHECKED, VALUES],
  });
};

if (document.readyState === "loading")
  document.addEventListener("DOMContentLoaded", watch, { once: true });
else watch();
