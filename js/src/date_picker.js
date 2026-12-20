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
// - preset buttons choose their date through the calendar's API.
import "./shared/calendar_names.js";
import "./shared/calendar_bounds.js";
import { register } from "./runtime.js";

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
  return `${now.getFullYear()}-${pad(now.getMonth() + 1)}-${pad(
    now.getDate()
  )}`;
}

/** "16 Oktoba 2026" from "2026-10-16", the names and the pattern. */
export function formatDate(iso, months, pattern) {
  const m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(iso || "");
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
    input: root.querySelector("input[data-moja-date-input]"),
    trigger: root.querySelector("ui-popover-trigger > button"),
    label: root.querySelector("[data-moja-date-label]"),
    names: json(calendar && calendar.getAttribute("data-moja-names")),
  };
};

/** Shows `value` on the trigger and in the hidden input. True if it changed. */
export function show(root, value) {
  const { input, trigger, label, names } = partsOf(root);
  const v = value || "";
  const text =
    formatDate(
      v,
      names && names.months,
      root.getAttribute("data-moja-format") || ""
    ) || root.getAttribute("data-moja-placeholder");
  if (label && label.textContent !== text) label.textContent = text;
  if (trigger) trigger.toggleAttribute("data-placeholder", !v);
  if (input && input.value !== v) {
    input.value = v;
    return true;
  }
  return false;
}

function install(win) {
  if (win[KEY]) return;
  win[KEY] = true;
  const doc = win.document;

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
        const { input, popover, trigger } = partsOf(root);
        if (show(root, e.detail?.value ?? null) && input)
          input.dispatchEvent(new win.Event("input", { bubbles: true }));
        if (popover && popover.open) {
          popover.open = false;
          if (trigger) trigger.focus();
        }
      };
      calendar.addEventListener(e.type, after);
    },
    true
  );

  // The server set the value: the runtime writes it to the calendar (which
  // fires nothing); the trigger and the input follow here, with no event.
  new win.MutationObserver((records) => {
    for (const r of records) {
      if (r.target.matches(ROOT))
        show(r.target, r.target.getAttribute("data-moja-value"));
    }
  }).observe(doc.documentElement, {
    subtree: true,
    attributes: true,
    attributeFilter: ["data-moja-value"],
  });

  // Presets choose through the calendar's API, so the choice is a real
  // valuechange: relayed to the server and handled above.
  win.addEventListener("click", (e) => {
    const button = e.target.closest && e.target.closest("[data-moja-preset]");
    const root = button && button.closest(ROOT);
    if (!root) return;
    const { calendar } = partsOf(root);
    if (!calendar || !calendar.api) return;
    const raw = button.getAttribute("data-moja-preset");
    const value =
      raw === "today" ? calendar.getAttribute("today") || todayISO() : raw;
    calendar.api.setValue(value);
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
