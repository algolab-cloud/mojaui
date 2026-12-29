// The module that gives focus to the day a key asked for, when drawing its month
// lost it.
import { test } from "node:test";
import assert from "node:assert/strict";
import { Window } from "happy-dom";

const win = new Window();
Object.assign(globalThis, { window: win, document: win.document });
await import("../src/shared/calendar_focus.js");

const settle = () => new Promise((r) => setTimeout(r, 5));

async function change(reason, focusOn) {
  win.document.body.innerHTML = `<button></button><ui-calendar></ui-calendar>`;
  const calendar = win.document.querySelector("ui-calendar");
  const asked = [];
  calendar.api = { focus: (day) => asked.push(day) };
  if (focusOn) win.document.querySelector(focusOn).focus();
  calendar.dispatchEvent(
    new win.CustomEvent("focusedchange", {
      detail: { value: "2027-01-04", reason },
    }),
  );
  await settle();
  return asked;
}

test("a key's day gets the focus that was lost", async () => {
  assert.deepEqual(await change("list-navigation"), ["2027-01-04"]);
});

test("focus that is somewhere stays there", async () => {
  assert.deepEqual(await change("list-navigation", "button"), []);
});

test("a change that is not a key's takes no focus", async () => {
  assert.deepEqual(await change("imperative"), []);
});

test("of two quick keys, the last one's day gets focus", async () => {
  win.document.body.innerHTML = `<ui-calendar></ui-calendar>`;
  const calendar = win.document.querySelector("ui-calendar");
  const asked = [];
  calendar.api = { focus: (day) => asked.push(day) };
  for (const value of ["2026-11-30", "2026-12-30"])
    calendar.dispatchEvent(
      new win.CustomEvent("focusedchange", {
        detail: { value, reason: "list-navigation" },
      }),
    );
  await settle();
  assert.deepEqual(asked, ["2026-12-30"]);
});
