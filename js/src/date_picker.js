// The date picker widget: UI SDK's popover around UI SDK's calendar, as
// shadcn/ui builds it, defined by the runtime once the LiveView has joined.
//
// The runtime keeps the calendar's value in step with the server
// (data-moja-value, no echo) and relays its valuechange and the popover's
// openchange to the server. This file does what is left:
//
// - the hidden input with the field's name follows the value, and a date the
//   person chooses sends an `input` event from it, so phx-change sees it;
// - the trigger shows the date in the page's language (the month names and
//   the "{month} {day}, {year}" pattern come from the server's dgettext), or
//   the placeholder;
// - choosing a date closes the popup and returns focus to the trigger;
// - preset buttons choose their date, or their range, through the calendar's API;
// - in a range, two hidden inputs hold its two ends;
// - with a time, the value is the calendar's day and the time field's time,
//   and this file sends the change, since neither of them knows it all.
import "./shared/calendar_names.js";
import "./shared/calendar_bounds.js";
import "./shared/calendar_focus.js";
import { addMonths } from "./shared/calendar_names.js";
import { install as runtime, register } from "./runtime.js";

register(
  "date_picker",
  () =>
    Promise.all([
      import("@ui-sdk/web/popover"),
      import("@ui-sdk/web/calendar"),
    ]),
  "[data-moja-date-picker]",
);

const KEY = "__mojaDatePicker";
const ROOT = "[data-moja-date-picker]";
const LOCK = "data-phx-ref-lock";

function json(raw) {
  try {
    return raw ? JSON.parse(raw) : null;
  } catch (_e) {
    return null;
  }
}

const pad = (n) => String(n).padStart(2, "0");

/** Today in the browser, as an ISO date. */
export function todayISO(now = new Date()) {
  return iso(now);
}

const iso = (date) =>
  `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;

function addDays(day, count) {
  const [y, m, d] = day.split("-").map(Number);
  return iso(new Date(y, m - 1, d + count));
}

/** The first and last day of a ready-made period, counted from `today`. */
export function periodOf(name, today) {
  const month = today.slice(0, 7);
  const monthOf = (m) => [`${m}-01`, addDays(`${addMonths(m, 1)}-01`, -1)];
  switch (name) {
    case "today":
      return [today, today];
    case "yesterday":
      return [addDays(today, -1), addDays(today, -1)];
    case "last_7_days":
      return [addDays(today, -6), today];
    case "last_30_days":
      return [addDays(today, -29), today];
    case "this_month":
      return monthOf(month);
    case "last_month":
      return monthOf(addMonths(month, -1));
    case "this_year":
      return [`${today.slice(0, 4)}-01-01`, `${today.slice(0, 4)}-12-31`];
    default:
      return null;
  }
}

/** "16 Oktoba 2026" from "2026-10-16", the names and the pattern. */
export function formatDate(day, months, pattern) {
  const m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(day || "");
  if (!m || !months) return null;
  return pattern
    .replace("{month}", months[Number(m[2]) - 1])
    .replace("{day}", String(Number(m[3])))
    .replace("{year}", m[1]);
}

const partsOf = (root) => {
  const calendar = root.querySelector("ui-calendar");
  return {
    calendar,
    popover: root.querySelector("ui-popover"),
    inputs: [...root.querySelectorAll("input[data-moja-date-input]")],
    trigger: root.querySelector("ui-popover-trigger > button"),
    label: root.querySelector("[data-moja-date-label]"),
    names: json(calendar && calendar.getAttribute("data-moja-names")),
  };
};

const isRange = (calendar) => calendar?.getAttribute("mode") === "range";

// The server's value: a day, or a JSON list of a range's two ends.
function serverValue(root) {
  const raw = root.getAttribute("data-moja-value") || null;
  return raw?.startsWith("[") ? json(raw) : raw;
}

const timeField = (root) => root.querySelector("[data-moja-time-input]");
const timeOf = (root) =>
  timeField(root)?.value || root.getAttribute("data-moja-time");

/** What the form and the server get: "2026-10-16T14:30" when there is a time. */
const whole = (root, value) =>
  value && root.hasAttribute("data-moja-time")
    ? `${value}T${timeOf(root)}`
    : value;

function textOf(root, value, names) {
  if (!value || !names) return null;
  const pattern = root.getAttribute("data-moja-format") || "";
  if (Array.isArray(value)) {
    const [from, to] = value.map((v) => formatDate(v, names.short, pattern));
    return (root.getAttribute("data-moja-range-format") || "")
      .replace("{from}", from)
      .replace("{to}", to);
  }
  const date = formatDate(value, names.months, pattern);
  const withTime = root.getAttribute("data-moja-time-format");
  return withTime
    ? withTime.replace("{date}", date).replace("{time}", timeOf(root))
    : date;
}

// What a preset button chooses.
function presetValue(button, calendar) {
  const raw = button.getAttribute("data-moja-preset");
  const range = periodOf(raw, calendar.getAttribute("today") || todayISO());
  if (range) return isRange(calendar) ? range : range[0];
  return isRange(calendar) ? raw.split(",") : raw;
}

function paintPresets(root, value) {
  const { calendar } = partsOf(root);
  for (const button of root.querySelectorAll("[data-moja-preset]"))
    button.setAttribute(
      "aria-pressed",
      String(String(presetValue(button, calendar)) === String(value ?? "")),
    );
}

/** Shows `value` on the trigger and in the hidden inputs. True if one changed. */
export function show(root, value) {
  const { inputs, trigger, label, names } = partsOf(root);
  const text =
    textOf(root, value, names) || root.getAttribute("data-moja-placeholder");
  if (label && label.textContent !== text) label.textContent = text;
  if (trigger) trigger.toggleAttribute("data-placeholder", !value);
  paintPresets(root, value);
  const parts = Array.isArray(value) ? value : [whole(root, value)];
  let changed = false;
  inputs.forEach((input, i) => {
    const v = parts[i] || "";
    if (input.value === v) return;
    input.value = v;
    changed = true;
  });
  return changed;
}

function install(win) {
  if (win[KEY]) return;
  win[KEY] = true;
  const doc = win.document;

  const close = (root) => {
    const { popover, trigger } = partsOf(root);
    if (!popover || !popover.open) return;
    popover.open = false;
    if (trigger) trigger.focus();
  };

  // The person's choice, for the form and for the server.
  const chosen = (root, value) => {
    if (show(root, value))
      partsOf(root).inputs[0]?.dispatchEvent(
        new win.Event("input", { bubbles: true }),
      );
    if (root.hasAttribute("data-moja-own-change"))
      runtime(win).emit(root, "change", whole(root, value));
  };

  // The person chose a date (a day, Enter or Space, or a preset). The event is
  // a request a listener may cancel, so this runs after it, at the target.
  win.addEventListener(
    "valuechange",
    (e) => {
      const calendar = e.target;
      if (!calendar || calendar.localName !== "ui-calendar") return;
      const root = calendar.closest(ROOT);
      if (!root) return;
      const after = (ev) => {
        calendar.removeEventListener(e.type, after);
        if (ev !== e || e.defaultPrevented) return;
        chosen(root, e.detail?.value ?? null);
        // With a time there is more to choose: the Close button closes.
        if (!root.hasAttribute("data-moja-time")) close(root);
      };
      calendar.addEventListener(e.type, after);
    },
    true,
  );

  // The server set the value: the runtime writes it to the calendar (which
  // fires nothing); the trigger and the input follow here, with no event. As in
  // the runtime, what arrives while a press waits for its answer is kept back.
  const held = new WeakSet();
  new win.MutationObserver((records) => {
    for (const r of records) {
      const root = r.target;
      if (!root.matches(ROOT)) continue;
      if (r.attributeName !== LOCK) held.add(root);
      if (root.hasAttribute(LOCK) || !held.delete(root)) continue;
      const field = timeField(root);
      const time = root.getAttribute("data-moja-time");
      if (field && field.value !== time) field.value = time;
      show(root, serverValue(root));
    }
  }).observe(doc.documentElement, {
    subtree: true,
    attributes: true,
    attributeFilter: ["data-moja-value", "data-moja-time", LOCK],
  });

  // Presets choose through the calendar's API, so the choice is a real
  // valuechange: relayed to the server and handled above.
  win.addEventListener("click", (e) => {
    const button = e.target.closest && e.target.closest("[data-moja-preset]");
    const root = button && button.closest(ROOT);
    if (!root) return;
    const { calendar } = partsOf(root);
    if (!calendar || !calendar.api) return;
    const value = presetValue(button, calendar);
    const same = String(calendar.value ?? "") === String(value);
    if (same) return close(root);
    if (calendar.api.setValue(value))
      calendar.api.setMonth(String(value).slice(0, 7));
  });

  // Which preset is chosen depends on today, so it is looked up at each opening.
  win.addEventListener(
    "openchange",
    (e) => {
      const root =
        e.target.localName === "ui-popover" && e.target.closest(ROOT);
      if (root) paintPresets(root, partsOf(root).calendar?.value);
    },
    true,
  );

  // The time field is not a field of the form around the picker: its events stop
  // here, before a phx-change hears them, and Enter does not send the form.
  for (const type of ["input", "change"])
    win.addEventListener(
      type,
      (e) => {
        const root =
          e.target.matches?.("[data-moja-time-input]") &&
          e.target.closest(ROOT);
        if (!root) return;
        e.stopImmediatePropagation();
        const { calendar } = partsOf(root);
        if (type === "input" && e.target.value && calendar?.value)
          chosen(root, calendar.value);
      },
      true,
    );
  win.addEventListener("keydown", (e) => {
    if (e.key !== "Enter" || !e.target.matches?.("[data-moja-time-input]"))
      return;
    e.preventDefault();
    close(e.target.closest(ROOT));
  });
  win.addEventListener("click", (e) => {
    const done = e.target.closest?.("[data-moja-done]");
    if (done) close(done.closest(ROOT));
  });

  // MojaUI.JS.open / close / toggle act on the popover.
  const commands = {
    "moja:open": (p) => (p.open = true),
    "moja:close": (p) => (p.open = false),
    "moja:toggle": (p) => (p.open = !p.open),
  };
  for (const [name, run] of Object.entries(commands)) {
    win.addEventListener(name, (e) => {
      const root = e.target.closest && e.target.closest(ROOT);
      const popover = root && root.querySelector("ui-popover");
      if (!popover) return;
      win.customElements.whenDefined("ui-popover").then(() => run(popover));
    });
  }
}

if (typeof window !== "undefined") install(window);
