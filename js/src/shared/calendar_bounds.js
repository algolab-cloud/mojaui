// Calendar bounds, shared by the calendar and date picker entries. The wrapper
// is ignored by LiveView, so the server's new `min`, `max` and `unavailable`
// arrive as data-moja-* attributes on it; this module writes them to the
// <ui-calendar> inside, which reacts to them. Changing a bound therefore never
// remounts the widget, and an open calendar and its focus stay as they are.
// Not an entry: it imports nothing from UI SDK.

const KEY = "__mojaCalendarBounds";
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

function install(win) {
  if (win[KEY]) return;
  win[KEY] = true;
  new win.MutationObserver((records) => {
    for (const r of records) applyBounds(r.target);
  }).observe(win.document.documentElement, {
    subtree: true,
    attributes: true,
    attributeFilter: Object.keys(MAP),
  });
}

if (typeof window !== "undefined") install(window);
