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

const CAPTION = "[data-moja-caption]";
const inBounds = (month, min, max) =>
  !(min && month < min.slice(0, 7)) && !(max && month > max.slice(0, 7));
const monthOf = (year, month) => `${year}-${String(month).padStart(2, "0")}`;

/** The years a caption list offers: the bounds, or a century back. */
export function yearsOf(shown, min, max, now = new Date().getFullYear()) {
  const from = Math.min(shown, min ? Number(min.slice(0, 4)) : now - 100);
  const to = Math.max(shown, max ? Number(max.slice(0, 4)) : now + 10);
  return Array.from({ length: to - from + 1 }, (_, i) => from + i);
}

// `caption="dropdown"`: the two lists follow the month on show, and offer only
// what the bounds allow.
function paintCaption(calendar, month, names, offset) {
  const at = `[data-moja-offset="${offset}"]`;
  const lists = {};
  for (const list of calendar.querySelectorAll(CAPTION + at))
    lists[list.getAttribute("data-moja-caption")] = list;
  if (!lists.month || !lists.year) return;
  const [year, m] = month.split("-").map(Number);
  const min = calendar.getAttribute("min");
  const max = calendar.getAttribute("max");
  const years = yearsOf(year, min, max);
  const key = `${years[0]}-${years.at(-1)}`;
  if (lists.year.dataset.range !== key) {
    lists.year.dataset.range = key;
    lists.year.replaceChildren(
      ...years.map((y) => {
        const option = calendar.ownerDocument.createElement("option");
        option.value = option.textContent = String(y);
        return option;
      }),
    );
  }
  for (const option of lists.month.options)
    option.disabled = !inBounds(monthOf(year, option.value), min, max);
  lists.year.value = String(year);
  lists.month.value = String(m);
  const text = (name, value) =>
    write(
      calendar.querySelector(`[data-moja-caption-text=${name}]${at}`),
      value,
    );
  text("month", names.months[m - 1]);
  text("year", String(year));
}

function chooseCaption(calendar, offset) {
  const value = (name) =>
    calendar.querySelector(
      `[data-moja-caption=${name}][data-moja-offset="${offset}"]`,
    )?.value;
  let month = monthOf(value("year"), value("month"));
  const min = calendar.getAttribute("min");
  const max = calendar.getAttribute("max");
  // December, then the last year, which ends in June: June.
  if (min && month < min.slice(0, 7)) month = min.slice(0, 7);
  if (max && month > max.slice(0, 7)) month = max.slice(0, 7);
  // The second list belongs to the second month: the first is one before it.
  calendar.api?.setMonth(addMonths(month, -offset));
}

/** "2027-01" from "2026-12" and 1. */
export function addMonths(month, count) {
  const [y, m] = month.split("-").map(Number);
  const n = y * 12 + (m - 1) + count;
  return monthOf(Math.floor(n / 12), (((n % 12) + 12) % 12) + 1);
}

/** The ISO 8601 week of a date: the week of its nearest Thursday. */
export function isoWeek(iso) {
  const date = new Date(`${iso}T00:00:00Z`);
  date.setUTCDate(date.getUTCDate() + 4 - (date.getUTCDay() || 7));
  const start = Date.UTC(date.getUTCFullYear(), 0, 1);
  return Math.ceil(((date - start) / 86400000 + 1) / 7);
}

// The number of a row is the week of its Thursday, whatever day it starts on.
function paintWeeks(calendar, names) {
  if (!calendar.hasAttribute("data-moja-week-numbers")) return;
  for (const grid of calendar.querySelectorAll("ui-calendar-grid")) {
    const start = Number(calendar.getAttribute("week-starts-on") || 0);
    for (const row of grid.querySelectorAll("ui-calendar-week")) {
      const cells = [...row.children];
      const known = cells.findIndex((c) => c.getAttribute("value"));
      if (known < 0) continue;
      const day = new Date(`${cells[known].getAttribute("value")}T00:00:00Z`);
      day.setUTCDate(day.getUTCDate() - known + ((4 - start + 7) % 7));
      const week = String(isoWeek(day.toISOString().slice(0, 10)));
      if (row.getAttribute("data-moja-week") === week) continue;
      row.setAttribute("data-moja-week", week);
      row.setAttribute("aria-label", names.week.replace("{number}", week));
    }
  }
}

/** Writes the translated month and weekday names into one calendar. */
export function paint(calendar) {
  const names = json(calendar.getAttribute("data-moja-names"));
  if (!names) return;
  const month = typeof calendar.month === "string" ? calendar.month : null;
  if (month && /^\d{4}-\d{2}$/.test(month)) {
    const label = (value) => {
      const [year, m] = value.split("-");
      return `${names.months[Number(m) - 1]} ${year}`;
    };
    const shown = Array.from(
      { length: Math.max(1, Number(calendar.months) || 1) },
      (_, i) => addMonths(month, i),
    );
    write(
      calendar.querySelector("ui-calendar-heading [data-moja-heading]"),
      shown.map(label).join(", "),
    );
    shown.forEach((value, i) => {
      write(calendar.querySelector(`[data-moja-month="${i}"]`), label(value));
      paintCaption(calendar, value, names, i);
    });
  }
  paintWeeks(calendar, names);
  const start = Number(calendar.getAttribute("week-starts-on") || 0);
  for (const weekday of calendar.querySelectorAll("ui-calendar-weekday")) {
    const index = Number(weekday.getAttribute("index"));
    if (Number.isNaN(index)) continue;
    write(
      weekday.querySelector("[data-moja-weekday]"),
      names.weekdays[(start + index) % 7],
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
    true,
  );
  // The lists are not fields of the form around the calendar: their events stop
  // here, before a phx-change hears them.
  for (const type of ["input", "change"])
    win.addEventListener(
      type,
      (e) => {
        const list = e.target.matches?.(CAPTION) && e.target;
        const calendar = list && list.closest(CALENDAR);
        if (!calendar) return;
        e.stopImmediatePropagation();
        if (type === "change")
          chooseCaption(calendar, Number(list.dataset.mojaOffset) || 0);
      },
      true,
    );
  win.customElements.whenDefined("ui-calendar").then(() => {
    for (const c of win.document.querySelectorAll(CALENDAR)) schedule(c);
  });
}

if (typeof window !== "undefined") install(window);
