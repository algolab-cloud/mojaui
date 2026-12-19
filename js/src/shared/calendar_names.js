// Calendar names (plan 5.5), shared by the calendar and date picker entries:
// the heading's month name and the weekday headers come from the server's
// dgettext, never from UI SDK's English. The component renders them as JSON
// in data-moja-names on <ui-calendar>, puts an element inside the heading and
// inside each weekday header (so UI SDK leaves their text alone) and this
// module writes the names into them whenever the grid changes. UI SDK still
// names each day and the grid for screen readers with Intl, in the locale the
// component passes. Not an entry: it imports nothing from UI SDK.

const KEY = "__mojaCalendarNames";
const CALENDAR = "ui-calendar[data-moja-names]";

function json(raw) {
  try {
    return raw ? JSON.parse(raw) : null;
  } catch (_e) {
    return null;
  }
}

const write = (el, text) => {
  if (el && text != null && el.textContent !== text) el.textContent = text;
};

/** Writes the translated month and weekday names into one calendar. */
export function paint(calendar) {
  const names = json(calendar.getAttribute("data-moja-names"));
  if (!names) return;
  const month = typeof calendar.month === "string" ? calendar.month : null;
  if (month && /^\d{4}-\d{2}$/.test(month)) {
    const [year, m] = month.split("-");
    const heading = calendar.querySelector(
      "ui-calendar-heading [data-moja-heading]"
    );
    write(heading, `${names.months[Number(m) - 1]} ${year}`);
  }
  const start = Number(calendar.getAttribute("week-starts-on") || 0);
  for (const weekday of calendar.querySelectorAll("ui-calendar-weekday")) {
    const index = Number(weekday.getAttribute("index"));
    if (Number.isNaN(index)) continue;
    write(
      weekday.querySelector("[data-moja-weekday]"),
      names.weekdays[(start + index) % 7]
    );
  }
}

function install(win) {
  if (win[KEY]) return;
  win[KEY] = true;
  const pending = new Set();
  const schedule = (calendar) => {
    if (pending.has(calendar)) return;
    pending.add(calendar);
    queueMicrotask(() => {
      pending.delete(calendar);
      if (calendar.isConnected) paint(calendar);
    });
  };
  // Any change inside a calendar (a new month's grid, the weekday headers
  // appearing, the element upgrading) repaints it. Writes that change nothing
  // are skipped, so the observer settles.
  new win.MutationObserver((records) => {
    for (const r of records) {
      const node = r.target.nodeType === 1 ? r.target : r.target.parentElement;
      const calendar = node && node.closest(CALENDAR);
      if (calendar) schedule(calendar);
      else if (r.type === "childList")
        for (const n of r.addedNodes)
          if (n.nodeType === 1)
            for (const c of n.matches(CALENDAR)
              ? [n]
              : n.querySelectorAll(CALENDAR))
              schedule(c);
    }
  }).observe(win.document.documentElement, { subtree: true, childList: true });
  // A month change by a key or a button: the new grid follows, but the
  // heading may be repainted before UI SDK writes its month.
  win.addEventListener(
    "monthchange",
    (e) => {
      const calendar = e.target.closest && e.target.closest(CALENDAR);
      if (calendar) setTimeout(() => schedule(calendar));
    },
    true
  );
  win.customElements.whenDefined("ui-calendar").then(() => {
    for (const c of win.document.querySelectorAll(CALENDAR)) schedule(c);
  });
}

if (typeof window !== "undefined") install(window);
