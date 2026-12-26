// What LiveView changes around a calendar, shared by the calendar and date
// picker entries. Not an entry: it imports nothing from UI SDK.
//
// Bounds. The wrapper is ignored by LiveView, so the server's new `min`, `max`
// and `unavailable` arrive as data-moja-* attributes on it; this module writes
// them to the <ui-calendar> inside, which reacts to them. Changing a bound
// therefore never remounts the widget, and an open calendar and its focus stay
// as they are.
//
// Remounts. When anything else inside changes (the month, an error on the
// field), the wrapper gets a new id and LiveView builds it again, but reuses the
// old <ui-calendar>, found by its id, without the days and the weekday names
// UI SDK had put in it. UI SDK believes they are still there. A copy of the
// element, as the server rendered it, starts afresh.

const KEY = "__mojaCalendarBounds";
const CALENDAR = "[data-moja-root] ui-calendar";
// What UI SDK puts inside, in case it has begun to.
const RENDERED = "ui-calendar-week, ui-calendar-weekday";
const VALUE = "data-moja-value";
const MAP = {
  "data-moja-min": "min",
  "data-moja-max": "max",
  "data-moja-unavailable": "unavailable",
};

/** Copies the bounds on `root` to the calendar inside it. */
export function applyBounds(root) {
  const calendar = root.querySelector("ui-calendar");
  if (!calendar) return;
  for (const [from, to] of Object.entries(MAP)) {
    const value = root.getAttribute(from);
    if (value) {
      if (calendar.getAttribute(to) !== value) calendar.setAttribute(to, value);
    } else if (calendar.hasAttribute(to)) {
      calendar.removeAttribute(to);
    }
  }
}

// The runtime may have written a new value before the new bounds were in force,
// and a calendar refuses a date outside its bounds: write it once more. The month
// follows, or the calendar would open on one whose days are all out of bounds.
function applyValue(root) {
  const calendar = root.querySelector("ui-calendar");
  const raw = root.getAttribute(VALUE) || null;
  if (!calendar || !("value" in calendar)) return;
  // A press waits for its answer: the runtime writes the value after it.
  if (root.hasAttribute("data-phx-ref-lock")) return;
  // Several days and ranges are a JSON list.
  const value = raw?.startsWith("[") ? JSON.parse(raw) : raw;
  if (String(calendar.value ?? "") !== String(value ?? ""))
    calendar.value = value;
  const first = Array.isArray(value) ? value[0] : value;
  if (first && !calendar.hasAttribute("default-month"))
    calendar.month = first.slice(0, 7);
}

// A picker's popup has no room for two months on a phone (data-moja-months):
// the others are hidden there, and the calendar must not move focus into them.
const PHONE = "(max-width: 639.98px)";
function fitMonths(win, calendar) {
  const months = Number(calendar.getAttribute("data-moja-months"));
  if (!months) return;
  win.customElements.whenDefined("ui-calendar").then(() => {
    calendar.months = win.matchMedia(PHONE).matches ? 1 : months;
  });
}

function install(win) {
  if (win[KEY]) return;
  win[KEY] = true;
  const doc = win.document;

  // Each calendar and its wrapper. In another wrapper, it was reused; moved
  // along with its own (a sibling came or went), it is whole and stays.
  const wrappers = new WeakMap();
  const meet = (calendar) => {
    if (!calendar.isConnected) return;
    const root = calendar.closest("[data-moja-root]");
    const known = wrappers.get(calendar);
    if (known && known !== root) {
      const fresh = calendar.cloneNode(true);
      for (const part of fresh.querySelectorAll(RENDERED)) part.remove();
      calendar.replaceWith(fresh);
      calendar = fresh;
    }
    wrappers.set(calendar, root);
    fitMonths(win, calendar);
  };
  for (const calendar of doc.querySelectorAll(CALENDAR)) meet(calendar);

  win.matchMedia?.(PHONE).addEventListener("change", () => {
    for (const calendar of doc.querySelectorAll(CALENDAR))
      fitMonths(win, calendar);
  });

  new win.MutationObserver((records) => {
    const changed = new Map();
    for (const r of records) {
      if (r.type === "attributes") {
        if (!changed.has(r.target)) changed.set(r.target, new Set());
        changed.get(r.target).add(r.attributeName);
        continue;
      }
      for (const node of r.addedNodes) {
        if (node.nodeType !== 1 || !node.isConnected) continue;
        for (const calendar of node.querySelectorAll(CALENDAR)) meet(calendar);
      }
    }
    for (const [root, names] of changed) {
      const bounds = Object.keys(MAP).some((name) => names.has(name));
      if (!bounds) continue;
      applyBounds(root);
      if (names.has(VALUE)) applyValue(root);
    }
  }).observe(doc.documentElement, {
    subtree: true,
    childList: true,
    attributes: true,
    attributeFilter: [VALUE, ...Object.keys(MAP)],
  });
}

if (typeof window !== "undefined") install(window);
