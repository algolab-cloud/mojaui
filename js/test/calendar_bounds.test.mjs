// The module that follows LiveView around a calendar: bounds, and the copy that
// replaces a calendar LiveView moved into a new wrapper.
import { test } from "node:test";
import assert from "node:assert/strict";
import { Window } from "happy-dom";

const win = new Window();
Object.assign(globalThis, { window: win, document: win.document });

// Refuses a date outside its bounds, as UI SDK's does.
win.customElements.define(
  "ui-calendar",
  class extends win.HTMLElement {
    #value = null;
    get value() {
      return this.#value;
    }
    set value(v) {
      if (v && v < (this.getAttribute("min") || "")) return;
      this.#value = v;
    }
  }
);
await import("../src/shared/calendar_bounds.js");
const settle = () => new Promise((r) => setTimeout(r, 5));
const wrapper = (id, attrs = "") =>
  `<div id="${id}" data-moja-root="ignore" ${attrs}></div>`;

test("bounds are written, changed and removed", async () => {
  win.document.body.innerHTML = wrapper("r");
  const root = win.document.getElementById("r");
  root.innerHTML = `<ui-calendar min="2026-01-01"></ui-calendar>`;
  await settle();
  const calendar = root.firstElementChild;
  root.setAttribute("data-moja-min", "2026-02-01");
  await settle();
  assert.equal(calendar.getAttribute("min"), "2026-02-01");
  root.removeAttribute("data-moja-min");
  await settle();
  assert.equal(calendar.hasAttribute("min"), false);
  assert.equal(root.firstElementChild, calendar, "the element is kept");
});

test("a value refused by the old bounds is written once the new ones are in force", async () => {
  win.document.body.innerHTML = wrapper("r", `data-moja-min="2026-05-01"`);
  const root = win.document.getElementById("r");
  root.innerHTML = `<ui-calendar min="2026-05-01"></ui-calendar>`;
  await settle();
  const calendar = root.firstElementChild;
  root.setAttribute("data-moja-value", "2026-03-10");
  root.setAttribute("data-moja-min", "2026-03-01");
  calendar.setAttribute("min", "2026-05-01");
  calendar.value = "2026-03-10"; // the runtime, first: refused
  assert.equal(calendar.value, null);
  await settle();
  assert.equal(calendar.value, "2026-03-10");
  assert.equal(calendar.month, "2026-03");
});

test("a calendar moved into a new wrapper is replaced by a fresh copy; a new one is kept", async () => {
  win.document.body.innerHTML = wrapper("a");
  const a = win.document.getElementById("a");
  a.innerHTML = `<ui-calendar id="c"></ui-calendar>`;
  await settle();
  const calendar = a.firstElementChild;
  assert.equal(win.document.getElementById("c"), calendar);
  const b = win.document.createElement("div");
  b.setAttribute("data-moja-root", "ignore");
  b.append(calendar);
  a.replaceWith(b);
  await settle();
  assert.notEqual(b.firstElementChild, calendar);
  assert.equal(b.firstElementChild.id, "c");
});

test("a calendar moved along with its wrapper is left alone", async () => {
  win.document.body.innerHTML = `<p></p>${wrapper("a")}`;
  const a = win.document.getElementById("a");
  a.innerHTML = `<ui-calendar id="c"></ui-calendar>`;
  await settle();
  const calendar = a.firstElementChild;
  win.document.body.prepend(a);
  await settle();
  assert.equal(a.firstElementChild, calendar);
});
