// The dates the calendar and the date picker work out in the browser.
import { test } from "node:test";
import assert from "node:assert/strict";
import { Window } from "happy-dom";

// The date picker's module registers its widget with the page's runtime.
const win = new Window();
Object.assign(globalThis, { window: win, document: win.document });
const { addMonths, isoWeek } = await import("../src/shared/calendar_names.js");
const { periodOf } = await import("../src/date_picker.js");

test("months are added over the end of a year, both ways", () => {
  assert.equal(addMonths("2026-12", 1), "2027-01");
  assert.equal(addMonths("2027-01", -1), "2026-12");
  assert.equal(addMonths("2026-10", 0), "2026-10");
  assert.equal(addMonths("2026-03", -15), "2024-12");
});

test("ISO weeks at the turn of the year", () => {
  for (const [day, week] of [
    ["2026-01-01", 1],
    ["2026-12-31", 53],
    ["2027-01-03", 53],
    ["2027-01-04", 1],
    ["2024-12-30", 1],
    ["2026-10-16", 42],
  ])
    assert.equal(isoWeek(day), week, day);
});

test("ready-made periods", () => {
  const today = "2027-01-05";
  assert.deepEqual(periodOf("today", today), ["2027-01-05", "2027-01-05"]);
  assert.deepEqual(periodOf("yesterday", "2027-01-01"), [
    "2026-12-31",
    "2026-12-31",
  ]);
  assert.deepEqual(periodOf("last_7_days", today), [
    "2026-12-30",
    "2027-01-05",
  ]);
  assert.deepEqual(periodOf("last_30_days", today), [
    "2026-12-07",
    "2027-01-05",
  ]);
  assert.deepEqual(periodOf("this_month", "2028-02-10"), [
    "2028-02-01",
    "2028-02-29",
  ]);
  assert.deepEqual(periodOf("last_month", today), ["2026-12-01", "2026-12-31"]);
  assert.deepEqual(periodOf("this_year", today), ["2027-01-01", "2027-12-31"]);
  assert.equal(periodOf("2027-01-02", today), null);
});
