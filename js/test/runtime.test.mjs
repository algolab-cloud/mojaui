// js/src/runtime.js (plan 6.2) in a simulated DOM (happy-dom). A fake
// <ui-fake> element stands in for a UI SDK element: it records every property
// write and fires nothing on a write, as UI SDK does.
import { test } from "node:test";
import assert from "node:assert/strict";
import { Window } from "happy-dom";
import { install } from "../src/runtime.js";

function page(body, { liveView = true } = {}) {
  const win = new Window({ url: "http://localhost/" });
  const doc = win.document;
  doc.body.innerHTML = liveView
    ? `<div id="main" data-phx-session="s" data-phx-main>${body}</div>`
    : body;

  class UiFake extends win.HTMLElement {
    constructor() {
      super();
      this.writes = [];
      this._value = null;
      this._open = false;
      this._items = [];
    }
    get value() {
      return this._value;
    }
    set value(v) {
      this.writes.push(["value", v]);
      this._value = v;
    }
    get open() {
      return this._open;
    }
    set open(v) {
      this.writes.push(["open", v]);
      this._open = v;
    }
    get items() {
      return this._items;
    }
    get name() {
      return this.getAttribute("name");
    }
    set items(v) {
      this.writes.push(["items", v]);
      this._items = v;
    }
  }

  // Every event the runtime might send, to prove a server write sends none.
  const heard = [];
  for (const type of [
    "moja:change",
    "moja:open-change",
    "input",
    "change",
    "valuechange",
    "openchange",
  ])
    win.addEventListener(type, (e) => heard.push(type), true);

  const pushes = [];
  win.liveSocket = {
    execJS: (el, encoded) => pushes.push({ el, ops: JSON.parse(encoded) }),
  };

  const loads = [];
  const api = install(win);
  api.register("fake", () => {
    loads.push("fake");
    if (!win.customElements.get("ui-fake"))
      win.customElements.define("ui-fake", UiFake);
    if (!win.customElements.get("ui-calendar"))
      win.customElements.define("ui-calendar", class extends UiFake {});
  });
  const $ = (sel) => doc.querySelector(sel);
  const connect = () =>
    win.dispatchEvent(
      new win.CustomEvent("phx:page-loading-stop", {
        detail: { kind: "initial" },
      }),
    );
  return { win, doc, api, $, heard, pushes, loads, connect };
}

// Let the MutationObserver, the microtasks and whenDefined callbacks run.
const settle = () => new Promise((r) => setTimeout(r, 5));

const ROOT = (attrs = "", inner = "") =>
  `<div id="r" data-moja-root="ignore" data-moja-value="" data-moja-open="false" data-moja-items="" ${attrs}><ui-fake data-moja-el>${inner}</ui-fake></div>`;

test("the elements are defined only after the LiveView joins, once", async () => {
  const p = page(ROOT());
  await settle();
  assert.deepEqual(p.loads, []);
  assert.equal(p.win.customElements.get("ui-fake"), undefined);
  p.connect();
  p.connect();
  await settle();
  assert.deepEqual(p.loads, ["fake"]);
  assert.ok(p.win.customElements.get("ui-fake"));
});

test("a widget is loaded only when the page holds one of its elements", async () => {
  const p = page(ROOT());
  const loads = [];
  p.api.register("later", () => void loads.push("later"), "ui-later");
  p.api.register("here", () => void loads.push("here"), "ui-fake");
  p.connect();
  await settle();
  assert.deepEqual(loads, ["here"]);
  const box = p.doc.createElement("div");
  box.innerHTML = "<p><ui-later></ui-later></p>";
  p.$("#main").append(box);
  await settle();
  p.$("#main").append(p.doc.createElement("ui-later"));
  await settle();
  assert.deepEqual(loads, ["here", "later"]);
});

test("a download that fails is tried again, then reported, and can start over", async () => {
  const p = page("");
  const timeout = p.win.setTimeout.bind(p.win);
  p.win.setTimeout = (fn) => timeout(fn, 0);
  p.win.console.error = () => {};
  const errors = [];
  p.win.addEventListener("moja:load-error", (e) => errors.push(e.detail.name));
  let tries = 0;
  let works = false;
  const load = () => {
    tries += 1;
    if (!works) throw new Error("offline");
  };
  p.api.register("flaky", load, "ui-flaky");
  p.connect();
  p.$("#main").append(p.doc.createElement("ui-flaky"));
  await new Promise((r) => setTimeout(r, 60));
  assert.equal(tries, 4);
  assert.deepEqual(errors, ["flaky"]);
  works = true;
  p.$("#main").append(p.doc.createElement("ui-flaky"));
  await settle();
  assert.equal(tries, 5);
  assert.deepEqual(errors, ["flaky"]);
});

test("with no LiveView on the page the elements are defined at once", async () => {
  const p = page(ROOT(), { liveView: false });
  await settle();
  assert.deepEqual(p.loads, ["fake"]);
});

test("a global guard keeps one runtime per window", () => {
  const p = page("");
  assert.equal(install(p.win), p.api);
  assert.equal(p.win.__mojaUI, p.api);
});

test("an attribute change becomes a property write, and fires no event", async () => {
  const p = page(ROOT());
  p.connect();
  await settle();
  const el = p.$("ui-fake");
  p.$("#r").setAttribute("data-moja-value", "apple");
  p.$("#r").setAttribute("data-moja-open", "true");
  await settle();
  assert.equal(el.value, "apple");
  assert.equal(el.open, true);
  assert.deepEqual(el.writes, [
    ["value", "apple"],
    ["open", true],
  ]);
  assert.deepEqual(p.heard, []);
  assert.deepEqual(p.pushes, []);
  // An empty value is no value.
  p.$("#r").setAttribute("data-moja-value", "");
  await settle();
  assert.equal(el.value, null);
});

test("no write when the property already holds the value", async () => {
  const p = page(ROOT());
  p.connect();
  await settle();
  const el = p.$("ui-fake");
  el._value = "pear"; // the user chose it; the server learns it and renders it
  p.$("#r").setAttribute("data-moja-value", "pear");
  p.$("#r").setAttribute("data-moja-open", "false");
  await settle();
  assert.deepEqual(el.writes, []);
});

test("the server state present at connect is written once the element is defined", async () => {
  const p = page(
    ROOT().replace('data-moja-value=""', 'data-moja-value="kiwi"'),
  );
  p.connect();
  await settle();
  assert.deepEqual(p.$("ui-fake").writes, [["value", "kiwi"]]);
});

test("an empty server value at first sight leaves the markup's default alone", async () => {
  const p = page(ROOT());
  p.connect();
  await settle();
  assert.deepEqual(p.$("ui-fake").writes, []);
});

test("a root added after connect is synced on arrival", async () => {
  const p = page("");
  p.connect();
  await settle();
  p.$("#main").insertAdjacentHTML(
    "beforeend",
    ROOT().replace('data-moja-open="false"', 'data-moja-open="true"'),
  );
  await settle();
  assert.equal(p.$("ui-fake").open, true);
});

test("a root added and changed in one batch is synced once, with no error", async () => {
  const p = page("");
  p.connect();
  await settle();
  const errors = [];
  p.win.addEventListener("error", (e) => errors.push(e));
  p.$("#main").insertAdjacentHTML("beforeend", ROOT());
  p.$("#r").setAttribute("data-moja-value", "later");
  p.$("#r").setAttribute("data-moja-open", "true");
  await settle();
  assert.deepEqual(errors, []);
  assert.equal(p.$("ui-fake").value, "later");
  assert.equal(p.$("ui-fake").open, true);
});

test("moja:open, moja:close, moja:toggle and moja:set-value act on the root's element", async () => {
  const p = page(ROOT());
  p.connect();
  await settle();
  const el = p.$("ui-fake");
  const send = (type, detail) =>
    p
      .$("#r")
      .dispatchEvent(new p.win.CustomEvent(type, { bubbles: true, detail }));
  send("moja:open");
  assert.equal(el.open, true);
  send("moja:close");
  assert.equal(el.open, false);
  send("moja:toggle");
  assert.equal(el.open, true);
  send("moja:set-value", { value: "mango" });
  assert.equal(el.value, "mango");
  // Dispatched on the element itself, it finds the same root.
  el.dispatchEvent(new p.win.CustomEvent("moja:close", { bubbles: true }));
  assert.equal(el.open, false);
  assert.deepEqual(p.pushes, []);
});

test("a command in the same task as a new root or a patch is not undone by the sync", async () => {
  const p = page("");
  const add = () => {
    p.$("#main").innerHTML = ROOT();
    const root = p.$("#r");
    root.dispatchEvent(new p.win.CustomEvent("moja:open", { bubbles: true }));
    return root;
  };
  // Also before the element is defined.
  add();
  p.connect();
  await settle();
  assert.equal(p.$("ui-fake").open, true);
  const root = add();
  await settle();
  assert.equal(p.$("ui-fake").open, true);
  root.setAttribute("data-moja-value", "b");
  root.dispatchEvent(
    new p.win.CustomEvent("moja:set-value", {
      bubbles: true,
      detail: { value: "c" },
    }),
  );
  await settle();
  assert.equal(p.$("ui-fake").value, "c");
});

test("a value change is re-sent as moja:change and pushed with id and value", async () => {
  const push = JSON.stringify([
    ["push", { event: "picked", target: "#panel" }],
  ]);
  const p = page(ROOT(`data-moja-on-change='${push}'`));
  p.connect();
  await settle();
  const seen = [];
  p.$("#r").addEventListener("moja:change", (e) => seen.push(e.detail));
  p.$("ui-fake").dispatchEvent(
    new p.win.CustomEvent("valuechange", {
      composed: true,
      cancelable: true,
      detail: { value: "apple" },
    }),
  );
  assert.deepEqual(seen, [{ id: "r", value: "apple" }]);
  assert.equal(p.pushes.length, 1);
  assert.equal(p.pushes[0].el, p.$("#r"));
  assert.deepEqual(p.pushes[0].ops, [
    [
      "push",
      { event: "picked", target: "#panel", value: { id: "r", value: "apple" } },
    ],
  ]);
});

test("a %JS{} keeps its other commands; only push gets the payload", async () => {
  const js = JSON.stringify([
    ["push", { event: "toggled", value: { extra: 1 } }],
    ["hide", { to: "#hint" }],
  ]);
  const p = page(ROOT(`data-moja-on-open-change='${js}'`));
  p.connect();
  await settle();
  p.$("ui-fake").dispatchEvent(
    new p.win.CustomEvent("openchange", {
      composed: true,
      cancelable: true,
      detail: { value: true },
    }),
  );
  assert.deepEqual(p.pushes[0].ops, [
    ["push", { event: "toggled", value: { extra: 1, id: "r", open: true } }],
    ["hide", { to: "#hint" }],
  ]);
});

test("a cancelled change is not relayed", async () => {
  const p = page(ROOT(`data-moja-on-change='[["push",{"event":"picked"}]]'`));
  p.connect();
  await settle();
  const el = p.$("ui-fake");
  el.addEventListener("valuechange", (e) => e.preventDefault());
  el.dispatchEvent(
    new p.win.CustomEvent("valuechange", {
      composed: true,
      cancelable: true,
      detail: { value: "x" },
    }),
  );
  assert.deepEqual(p.pushes, []);
});

test("without on_change nothing is pushed, but moja:change still fires", async () => {
  const p = page(ROOT());
  p.connect();
  await settle();
  p.$("ui-fake").dispatchEvent(
    new p.win.CustomEvent("checkedchange", { detail: { value: true } }),
  );
  assert.ok(p.heard.includes("moja:change"));
  assert.deepEqual(p.pushes, []);
});

test("server search: debounced query push with a sequence number", async () => {
  const p = page(
    ROOT(
      `data-moja-on-search='[["push",{"event":"search"}]]' data-moja-debounce="10"`,
    ),
  );
  p.connect();
  await settle();
  const el = p.$("ui-fake");
  const query = (value, extra = {}) =>
    el.dispatchEvent(
      new p.win.CustomEvent("querychange", {
        composed: true,
        detail: { value, reason: "input-change", ...extra },
      }),
    );
  query("a");
  query("am");
  query("ama", { composing: true }); // IME: ignored
  query("Amani", { reason: "item-press" }); // choosing an item: ignored
  assert.equal(el.getAttribute("status"), "loading");
  await new Promise((r) => setTimeout(r, 40));
  assert.equal(p.pushes.length, 1);
  assert.deepEqual(p.pushes[0].ops[0][1].value, { id: "r", q: "am", seq: 1 });
});

test("server search: a stale reply is dropped", async () => {
  const p = page(ROOT(`data-moja-on-search='[["push",{"event":"search"}]]'`));
  p.connect();
  await settle();
  const el = p.$("ui-fake");
  const st = p.api.state(el);
  st.sent = 2;
  const reply = (seq, label) =>
    p
      .$("#r")
      .setAttribute(
        "data-moja-items",
        JSON.stringify({ seq, items: [{ value: `v${seq}`, label }] }),
      );
  reply(2, "newest");
  await settle();
  assert.deepEqual(el.items, [{ value: "v2", label: "newest" }]);
  assert.equal(el.getAttribute("status"), "idle");
  reply(1, "older");
  await settle();
  assert.deepEqual(el.items, [{ value: "v2", label: "newest" }]);
  assert.equal(st.dropped, 1);
  // The labels of applied items are kept for a value that leaves the list.
  assert.equal(el.itemToLabel("v2"), "newest");
});

test("a plain list without seq is always applied", async () => {
  const p = page(ROOT());
  p.connect();
  await settle();
  const el = p.$("ui-fake");
  p.$("#r").setAttribute(
    "data-moja-items",
    JSON.stringify({ items: [{ value: "a", label: "A" }] }),
  );
  await settle();
  assert.deepEqual(el.items, [{ value: "a", label: "A" }]);
  assert.equal(el.itemToLabel, undefined);
});

test("a rejoin keeps the element's value and re-sends it to the form", async () => {
  const p = page(ROOT().replace("<ui-fake", '<ui-fake name="fruit"'));
  p.connect();
  await settle();
  const el = p.$("ui-fake");
  el._value = "apple";
  const inputs = [];
  p.$("#r").addEventListener("input", (e) => inputs.push(e.target));
  const loading = (type) =>
    p.win.dispatchEvent(
      new p.win.CustomEvent(type, { detail: { kind: "initial" } }),
    );
  loading("phx:page-loading-start");
  // The new process renders no value: the join patch must not clear it.
  p.$("#r").setAttribute("data-moja-value", "");
  loading("phx:page-loading-stop");
  await settle();
  assert.equal(el.value, "apple");
  // (Compare by identity: deepEqual would walk the whole DOM.)
  assert.equal(inputs.length, 1);
  assert.ok(inputs[0] === el);
  // Afterwards the server's value is followed again.
  p.$("#r").setAttribute("data-moja-value", "pear");
  await settle();
  assert.equal(el.value, "pear");
});

test("a rejoin gives a calendar the server's day", async () => {
  const p = page(ROOT().replaceAll("ui-fake", "ui-calendar"));
  p.connect();
  await settle();
  const el = p.$("ui-calendar");
  el._value = "2026-10-20";
  const rejoin = async (value) => {
    const send = (type) =>
      p.win.dispatchEvent(
        new p.win.CustomEvent(type, { detail: { kind: "initial" } }),
      );
    send("phx:page-loading-start");
    if (value !== undefined) p.$("#r").setAttribute("data-moja-value", value);
    send("phx:page-loading-stop");
    await settle();
  };
  // The server said nothing new: a choice only the browser knows stays.
  await rejoin();
  assert.equal(el.value, "2026-10-20");
  // The new process has another day, or none: nothing re-sends the old one.
  await rejoin("2026-10-16");
  assert.equal(el.value, "2026-10-16");
  await rejoin("");
  assert.equal(el.value, null);
  // A day pushed and never answered is lost, though the rendered one is the same.
  await rejoin("2026-10-16");
  el._value = "2026-10-20";
  p.$("#r").setAttribute("data-phx-ref-src", "phx-1");
  await rejoin();
  assert.equal(el.value, "2026-10-16");
});

test("a dropped socket (kind error) keeps the value through the rejoin", async () => {
  const p = page(ROOT().replace("<ui-fake", '<ui-fake name="fruit"'));
  p.connect();
  await settle();
  const el = p.$("ui-fake");
  el._value = "apple";
  const inputs = [];
  p.$("#r").addEventListener("input", (e) => inputs.push(e.target));
  // LiveView's displayError: a start of kind "error", no "initial" start.
  p.win.dispatchEvent(
    new p.win.CustomEvent("phx:page-loading-start", {
      detail: { kind: "error" },
    }),
  );
  assert.equal(p.api.state(el).stale, true);
  // The rejoin patch renders no value: it must not clear the user's choice.
  p.$("#r").setAttribute("data-moja-value", "");
  await settle();
  assert.equal(el.value, "apple");
  // The join's stop callback fires again, with kind "initial".
  p.connect();
  await settle();
  assert.equal(p.api.state(el).stale, false);
  assert.equal(el.value, "apple");
  assert.equal(inputs.length, 1);
  assert.ok(inputs[0] === el);
  p.$("#r").setAttribute("data-moja-value", "pear");
  await settle();
  assert.equal(el.value, "pear");
});

test("pushes carry the logical data-moja-id, not the hashed wrapper id", async () => {
  const push = JSON.stringify([["push", { event: "picked" }]]);
  const p = page(
    ROOT(`data-moja-on-change='${push}' data-moja-id="fruit"`).replace(
      'id="r"',
      'id="fruit-1a2b3c"',
    ),
  );
  p.connect();
  await settle();
  const seen = [];
  p.$("#fruit-1a2b3c").addEventListener("moja:change", (e) =>
    seen.push(e.detail),
  );
  p.$("ui-fake").dispatchEvent(
    new p.win.CustomEvent("valuechange", {
      composed: true,
      cancelable: true,
      detail: { value: "apple" },
    }),
  );
  assert.deepEqual(seen, [{ id: "fruit", value: "apple" }]);
  assert.deepEqual(p.pushes[0].ops[0][1].value, {
    id: "fruit",
    value: "apple",
  });
});

test("only the root's own element is relayed, not a part inside it", async () => {
  const push = JSON.stringify([["push", { event: "picked" }]]);
  const p = page(
    ROOT(`data-moja-on-change='${push}'`, `<span id="part"></span>`),
  );
  p.connect();
  await settle();
  const seen = [];
  p.$("#r").addEventListener("moja:change", (e) => seen.push(e.detail));
  // A ui-toggle inside a ui-toggle-group fires pressedchange before the
  // group's valuechange: only the group's is sent.
  p.$("#part").dispatchEvent(
    new p.win.CustomEvent("pressedchange", {
      composed: true,
      cancelable: true,
      detail: { value: true },
    }),
  );
  p.$("ui-fake").dispatchEvent(
    new p.win.CustomEvent("valuechange", {
      composed: true,
      cancelable: true,
      detail: { value: ["bold"] },
    }),
  );
  assert.deepEqual(seen, [{ id: "r", value: ["bold"] }]);
  assert.equal(p.pushes.length, 1);
});

test("a single group sends its one value as a string, or null", async () => {
  const push = JSON.stringify([["push", { event: "picked" }]]);
  const p = page(ROOT(`data-moja-on-change='${push}' data-moja-single`));
  p.connect();
  await settle();
  const fire = (value) =>
    p.$("ui-fake").dispatchEvent(
      new p.win.CustomEvent("valuechange", {
        composed: true,
        cancelable: true,
        detail: { value },
      }),
    );
  fire(["week"]);
  fire([]);
  assert.deepEqual(
    p.pushes.map((x) => x.ops[0][1].value),
    [
      { id: "r", value: "week" },
      { id: "r", value: null },
    ],
  );
});

test("a sub-menu's openchange is not the menu's: only the menu's is pushed", async () => {
  const js = '[["push",{"event":"toggled"}]]';
  const p = page(
    ROOT(
      `data-moja-on-open-change='${js}'`,
      "<ui-menu-sub-fake></ui-menu-sub-fake>",
    ),
  );
  p.connect();
  await settle();
  // happy-dom lets a plain element stand in for <ui-menu-sub>: only its
  // localName matters to the runtime.
  const sub = p.doc.createElement("ui-menu-sub");
  p.$("ui-fake").append(sub);
  const fire = (el, value) =>
    el.dispatchEvent(
      new p.win.CustomEvent("openchange", {
        composed: true,
        cancelable: true,
        detail: { value },
      }),
    );
  fire(sub, true);
  assert.deepEqual(p.pushes, []);
  fire(p.$("ui-fake"), true);
  assert.equal(p.pushes.length, 1);
  assert.deepEqual(p.pushes[0].ops, [
    ["push", { event: "toggled", value: { id: "r", open: true } }],
  ]);
});

test("a select keeps an empty server value only when it has an option for it", async () => {
  const read = async (item) => {
    const p = page(
      ROOT("", item).replaceAll("ui-fake", "ui-select") + "<ui-fake></ui-fake>",
    );
    p.connect();
    await settle();
    const Fake = p.win.customElements.get("ui-fake");
    p.win.customElements.define("ui-select", class extends Fake {});
    await settle();
    for (const value of ["paid", ""]) {
      p.$("#r").setAttribute("data-moja-value", value);
      await settle();
    }
    return p.$("ui-select").value;
  };
  assert.equal(await read('<ui-select-item value="">All</ui-select-item>'), "");
  assert.equal(
    await read('<ui-select-item value="a">A</ui-select-item>'),
    null,
  );
});

test("preload fetches a widget's code once, and a failure is silent", async () => {
  const p = page("<div id='slot'></div>");
  const errors = [];
  p.win.addEventListener("moja:load-error", (e) => errors.push(e));
  let tries = 0;
  let online = false;
  p.api.register(
    "late",
    async () => {
      tries += 1;
      if (!online) throw new Error("offline");
    },
    "ui-late",
  );
  assert.equal(await p.api.preload("late"), false, "not before the join");
  assert.equal(tries, 0);
  p.connect();
  await settle();
  assert.equal(tries, 0, "the page holds none");

  assert.equal(await p.api.preload("late"), false);
  assert.equal(tries, 1, "one try only");
  assert.equal(errors.length, 0);

  online = true;
  assert.equal(await p.api.preload("late"), true);
  assert.equal(tries, 2);
  p.$("#slot").innerHTML = "<ui-late></ui-late>";
  await settle();
  assert.equal(await p.api.preload("late"), true);
  assert.equal(tries, 2, "the first element needs no download");
  assert.equal(await p.api.preload("unknown"), false);
});

// LiveView marks a root from the push of a press until the answer to its newest
// one, and still writes the attributes of an ignored root meanwhile.
const LOCK = "data-phx-ref-lock";
const pressed = (p, value, ref) => {
  p.$("#r [data-moja-el]")._value = value;
  p.$("#r").setAttribute(LOCK, ref);
};
// An answer: the lock goes first if nothing newer was pushed, then the patch.
const answered = async (p, value, { last = false } = {}) => {
  if (last) p.$("#r").removeAttribute(LOCK);
  if (value !== undefined) p.$("#r").setAttribute("data-moja-value", value);
  await settle();
};

test("the answer to an older press never undoes a newer one", async () => {
  const p = page(ROOT());
  p.connect();
  await settle();
  const el = p.$("ui-fake");
  pressed(p, "a", 1);
  pressed(p, "b", 2);
  await answered(p, "a");
  assert.equal(el.value, "b");
  pressed(p, "c", 3);
  await answered(p, "b");
  assert.equal(el.value, "c");
  await answered(p, "c", { last: true });
  assert.equal(el.value, "c");
  assert.deepEqual(el.writes, []);
  assert.deepEqual(p.heard, []);
});

test("several values: the answer to an older press never undoes a newer one", async () => {
  const p = page(ROOT());
  p.connect();
  await settle();
  const el = p.$("ui-fake");
  pressed(p, ["a"], 1);
  pressed(p, ["a", "b"], 2);
  await answered(p, '["a"]');
  assert.deepEqual(el.value, ["a", "b"]);
  await answered(p, '["a","b"]', { last: true });
  assert.deepEqual(el.value, ["a", "b"]);
  assert.deepEqual(el.writes, []);
});

test("a press the server refused gives way once nothing is pending", async () => {
  const p = page(ROOT());
  p.connect();
  await settle();
  const el = p.$("ui-fake");
  pressed(p, "a", 1);
  pressed(p, "b", 2);
  await answered(p, "a");
  assert.equal(el.value, "b");
  // The server stays with "a", so the last answer brings no change at all.
  await answered(p, undefined, { last: true });
  assert.equal(el.value, "a");
});

test("a change of the server's own waits for the answer, then wins", async () => {
  const p = page(ROOT());
  p.connect();
  await settle();
  const el = p.$("ui-fake");
  pressed(p, "a", 1);
  await answered(p, "z");
  assert.equal(el.value, "a");
  await answered(p, "y", { last: true });
  assert.equal(el.value, "y");
  p.$("#r").setAttribute("data-moja-value", "x");
  await settle();
  assert.equal(el.value, "x");
});

test("an older answer does not open again what was closed since", async () => {
  const p = page(ROOT());
  p.connect();
  await settle();
  const el = p.$("ui-fake");
  el._open = false;
  p.$("#r").setAttribute(LOCK, 2);
  p.$("#r").setAttribute("data-moja-open", "true");
  await settle();
  assert.equal(el.open, false);
  p.$("#r").removeAttribute(LOCK);
  p.$("#r").setAttribute("data-moja-open", "false");
  await settle();
  assert.equal(el.open, false);
  assert.deepEqual(el.writes, []);
});

test("a command in the task of the last answer is not undone by what waited", async () => {
  const p = page(ROOT());
  p.connect();
  await settle();
  const el = p.$("ui-fake");
  pressed(p, "b", 2);
  await answered(p, "a");
  p.$("#r").removeAttribute(LOCK);
  p.$("#r").dispatchEvent(
    new p.win.CustomEvent("moja:set-value", {
      bubbles: true,
      detail: { value: "z" },
    }),
  );
  await settle();
  assert.equal(el.value, "z");
});

test("a reconnect with a press pending keeps the newest press, then follows the server", async () => {
  const p = page(ROOT());
  p.connect();
  await settle();
  const el = p.$("ui-fake");
  pressed(p, "a", 1);
  pressed(p, "b", 2);
  await answered(p, "a");
  const send = (type, kind) =>
    p.win.dispatchEvent(new p.win.CustomEvent(type, { detail: { kind } }));
  send("phx:page-loading-start", "error");
  // The join drops the locks, then patches with what a new process renders.
  p.$("#r").removeAttribute(LOCK);
  p.$("#r").setAttribute("data-moja-value", "first");
  send("phx:page-loading-stop", "initial");
  await settle();
  assert.equal(el.value, "b");
  p.$("#r").setAttribute("data-moja-value", "pear");
  await settle();
  assert.equal(el.value, "pear");
});

// A press as a person makes it: the element takes the value, its event is
// relayed, and LiveView marks the root as it pushes.
const chooses = (p, value, ref) => {
  const el = p.$("#r [data-moja-el]");
  p.win.liveSocket.execJS = (root) => root.setAttribute(LOCK, ref);
  el._value = value;
  el.dispatchEvent(
    new p.win.CustomEvent("valuechange", {
      composed: true,
      cancelable: true,
      detail: { value },
    }),
  );
};
const PUSHES = `data-moja-on-change='[["push",{"event":"changed"}]]'`;

test("a refused press goes back, in an app that has kept a press before", async () => {
  const p = page(ROOT(PUSHES));
  p.connect();
  await settle();
  const el = p.$("ui-fake");
  chooses(p, "a", 1);
  await answered(p, "a", { last: true });
  chooses(p, "b", 2);
  await answered(p, undefined, { last: true });
  assert.equal(el.value, "a");
  // Two at once, both refused: it goes back after the second answer.
  chooses(p, "b", 3);
  chooses(p, "c", 4);
  await settle();
  assert.equal(el.value, "c");
  await answered(p, undefined, { last: true });
  assert.equal(el.value, "a");
  // Away, back and away again, all refused.
  chooses(p, "b", 5);
  chooses(p, "a", 6);
  chooses(p, "c", 7);
  await answered(p, undefined, { last: true });
  assert.equal(el.value, "a");
  assert.ok(!p.heard.includes("input"));
});

test("several values: a refused press goes back, in whatever order the server keeps them", async () => {
  const p = page(ROOT(PUSHES));
  p.connect();
  await settle();
  const el = p.$("ui-fake");
  chooses(p, ["b", "a"], 1);
  await answered(p, '["a","b"]', { last: true });
  chooses(p, ["b", "a", "c"], 2);
  await answered(p, undefined, { last: true });
  assert.deepEqual(el.value, ["a", "b"]);
});

test("a single group, which renders a list and sends one item: refused presses go back", async () => {
  const p = page(ROOT(`data-moja-single ${PUSHES}`));
  p.connect();
  await settle();
  const el = p.$("ui-fake");
  chooses(p, ["a"], 1);
  await answered(p, '["a"]', { last: true });
  chooses(p, ["b"], 2);
  await answered(p, undefined, { last: true });
  assert.deepEqual(el.value, ["a"]);
  // Pressed off, and refused.
  chooses(p, [], 3);
  await answered(p, undefined, { last: true });
  assert.deepEqual(el.value, ["a"]);
});

test("an app that handles the event and keeps no value keeps the press", async () => {
  const p = page(ROOT(PUSHES));
  p.connect();
  await settle();
  const el = p.$("ui-fake");
  for (const [i, value] of ["a", "b", "a"].entries()) {
    chooses(p, value, i + 1);
    await answered(p, undefined, { last: true });
    assert.equal(el.value, value);
  }
  // Nor does a value the server sets for a reason of its own change that.
  p.$("#r").setAttribute("data-moja-value", "z");
  await settle();
  assert.equal(el.value, "z");
  chooses(p, "b", 4);
  await answered(p, undefined, { last: true });
  assert.equal(el.value, "b");
});

test("data-moja-controlled: the very first press can be refused", async () => {
  const p = page(ROOT(`data-moja-controlled ${PUSHES}`));
  p.connect();
  await settle();
  const el = p.$("ui-fake");
  chooses(p, "a", 1);
  assert.equal(el.value, "a");
  await answered(p, undefined, { last: true });
  assert.equal(el.value, null);
});

test("a press lost with the connection is not a refused one", async () => {
  const p = page(ROOT(`data-moja-controlled ${PUSHES}`));
  p.connect();
  await settle();
  const el = p.$("ui-fake");
  chooses(p, "a", 1);
  const send = (type, kind) =>
    p.win.dispatchEvent(new p.win.CustomEvent(type, { detail: { kind } }));
  send("phx:page-loading-start", "error");
  p.$("#r").removeAttribute(LOCK);
  await settle();
  send("phx:page-loading-stop", "initial");
  await settle();
  assert.equal(el.value, "a");
});
