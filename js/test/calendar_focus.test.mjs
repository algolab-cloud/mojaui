// The report of a lost focus that UI SDK must not hear while a key moves the focus
// to a day of another month, and those that it must.
import { test } from "node:test";
import assert from "node:assert/strict";
import { Window } from "happy-dom";

const win = new Window();
Object.assign(globalThis, { window: win, document: win.document });
await import("../src/shared/calendar_focus.js");

const { document } = win;
document.body.innerHTML = `<ui-calendar-day id="a"></ui-calendar-day><button id="b"></button>`;
const [day, button] = ["a", "b"].map((id) => document.getElementById(id));
let heard = 0;
document.addEventListener("focusout", () => heard++, true);
const key = (key, to = day) =>
  to.dispatchEvent(new win.KeyboardEvent("keydown", { key, bubbles: true }));
const lost = (relatedTarget = null, from = day) => {
  heard = 0;
  from.dispatchEvent(
    new win.FocusEvent("focusout", { bubbles: true, relatedTarget }),
  );
  return heard;
};

test("a focus lost while a key moves it to another day is not told", () => {
  for (const name of ["ArrowDown", "ArrowLeft", "PageUp", "Home"]) {
    key(name);
    assert.equal(lost(), 0, name);
  }
});

test("every other loss is", () => {
  assert.equal(lost(button), 1, "to another element");
  key("Tab");
  assert.equal(lost(), 1, "after Tab");
  key("ArrowDown");
  document.dispatchEvent(new win.Event("pointerdown", { bubbles: true }));
  assert.equal(lost(), 1, "after a press");
  key("ArrowDown");
  button.dispatchEvent(new win.FocusEvent("focusin", { bubbles: true }));
  assert.equal(lost(), 1, "after the focus has landed");
  key("ArrowDown", button);
  assert.equal(lost(null, button), 1, "of something that is no day");
});
