// The commands that a component writes into an attribute, as LiveView's JS
// writes them: [["push", {"event": "/orders"}], ["focus", {"to": "#name"}]].
// The event of a push is the address of a POST. What moja.JS makes in Go.
import { ignoreAttributes, setAttribute, setClass, setDisplay } from "./keep.js";
import { catchUp } from "./patch.js";

const { htmx } = window;

// The name of an event alone is a push of it: phx-click="save".
const read = (text) =>
  text.startsWith("[") ? JSON.parse(text) : text ? [["push", { event: text }]] : [];

/** Runs the commands on `el`. `type` is the kind of event: click, change ... */
export function execJS(el, encoded, type = "hook", event = null, extra = {}) {
  const commands = typeof encoded === "string" ? read(encoded) : (encoded ?? []);
  for (const [name, args] of commands)
    for (const target of elementsOf(el, args.to)) {
      if (!COMMANDS[name]) throw new Error(`moja: no command "${name}"`);
      COMMANDS[name](target, args, { source: el, type, event, extra });
    }
}

function elementsOf(el, to) {
  if (!to) return [el];
  if (typeof to === "string") return document.querySelectorAll(to);
  if (to.closest) return [el.closest(to.closest)].filter(Boolean);
  return el.querySelectorAll(to.inner);
}

// phx-value-id="3" is sent as id=3, and so is the value of a button.
function valuesOf(el) {
  const values = {};
  for (const { name, value } of el.attributes)
    if (name.startsWith("phx-value-")) values[name.slice("phx-value-".length)] = value;
  if (el.value !== undefined && !(el instanceof HTMLFormElement) && !(el instanceof HTMLLIElement)) {
    values.value ??= el.value;
    if (el.matches("input[type=checkbox], input[type=radio]") && !el.checked) delete values.value;
  }
  return values;
}

const COMMANDS = {
  push: (_el, args, { source, type, event, extra }) => {
    // A form has its fields instead.
    const own = type === "change" || type === "submit" ? {} : valuesOf(source);
    const values = { ...extra.values, ...own };
    const sent = push(source, args, { type, event, ...extra, values });
    extra.sent?.(sent);
  },
  exec: (el, { attr }, { type }) => execJS(el, el.getAttribute(attr), type),
  dispatch(el, { event, detail, bubbles }, { source }) {
    el.dispatchEvent(
      new CustomEvent(event, {
        bubbles: bubbles ?? true,
        cancelable: true,
        detail: { ...detail, dispatcher: source },
      }),
    );
  },
  // An event of the server for the scripts of the page: moja.Event.
  event: (_el, { name, payload }) =>
    window.dispatchEvent(new CustomEvent(`phx:${name}`, { detail: payload })),
  focus: (el) => focusSoon(() => el.focus()),
  focus_first: (el) => focusSoon(() => focusFirst(el)),
  push_focus: (el) => focusStack.push(el),
  pop_focus() {
    const el = focusStack.pop();
    if (el) focusSoon(() => el.focus());
  },
  set_attr: (el, { attr: [name, value] }) => setAttribute(el, name, value),
  remove_attr: (el, { attr }) => setAttribute(el, attr, null),
  toggle_attr: (el, { attr }) => toggleAttribute(el, ...attr),
  ignore_attrs: (el, { attrs }) => ignoreAttributes(el, attrs),
  add_class: (el, args) => classes(el, args, () => true),
  remove_class: (el, args) => classes(el, args, () => false),
  toggle_class: (el, args) => classes(el, args, (name) => !el.classList.contains(name)),
  transition: (el, { transition, time }) => void play(el, transition, time),
  show: (el, args) => !visible(el) && show(el, args, args.transition),
  hide: (el, args) => visible(el) && hide(el, args, args.transition),
  toggle: (el, args) =>
    visible(el) ? hide(el, args, args.outs) : show(el, args, args.ins),
  navigate: (_el, { href, replace }) => visit(href, replace, document.body),
  patch: (el, { href, replace }) => visit(href, replace, el),
};

// --- Requests ---------------------------------------------------------------

// Requests for one part of the page go out one after the other, so that the
// answers come in the order of the presses, as they do over a socket.
const lines = new WeakMap();
let refs = 0;

/**
 * Posts to `event` with `value`, for `el`. The answer goes where hx-target and
 * hx-swap around `el` say, or the command's own target and swap. With neither,
 * nothing is replaced. Resolves to whether there was an answer. `piece` is sent
 * instead of the fields of the form: a part of a file (uploads.js).
 */
export function push(
  el,
  args,
  { type = "hook", event = null, form = null, values = {}, piece = null, release: done } = {},
) {
  const { event: path, target, swap, value } = args;
  const owner = target ? document.querySelector(target) : el.closest("[hx-target]");
  const line = owner ?? document.body;
  const waiting = piece ? [] : [el, form].filter(Boolean);
  const own = plain({ ...values, ...value });
  // What the form holds now: when its turn comes, it may hold something else, or
  // the field that asked may be gone.
  const fields = form && !piece ? new FormData(form) : null;
  const ref = String(++refs);
  for (const one of waiting) {
    one.setAttribute("data-phx-ref-src", "moja");
    one.setAttribute("data-phx-ref-lock", ref);
    one.classList.add(`phx-${type}-loading`);
  }

  const send = async () => {
    const source = el.isConnected && !piece ? el : line;
    // htmx hands this back with the answer: see answered().
    const carrier = new CustomEvent(event?.type ?? "moja:push", { detail: {} });
    carriers.set(carrier, {
      piece,
      form,
      fields,
      own,
      release() {
        done?.();
        done = null;
        release(waiting, ref, type);
      },
    });
    let answered = true;
    try {
      await htmx.ajax("POST", path, {
        source,
        event: carrier,
        target: owner && target ? owner : undefined,
        swap: swap ?? (owner ? undefined : "none"),
        values: own,
      });
    } catch {
      answered = false; // htmx has told of it: htmx:sendError, htmx:targetError.
    } finally {
      carriers.get(carrier).release();
      for (const one of waiting) catchUp(one, true);
    }
    return answered;
  };
  const before = lines.get(line) ?? Promise.resolve();
  const sent = before.then(send);
  lines.set(line, sent);
  return sent;
}

const carriers = new WeakMap();

// Files go their own way (uploads.js), not with the fields of a form.
document.addEventListener("htmx:configRequest", (e) => {
  const { formData, headers, triggeringEvent } = e.detail;
  const { piece, form, fields, own } = carriers.get(triggeringEvent) ?? {};
  if (piece) {
    for (const name of new Set(formData.keys())) formData.delete(name);
    for (const [name, value] of Object.entries(piece)) formData.append(name, value);
    delete headers["Content-Type"]; // the browser writes it, with the boundary
  }
  if (piece || !carriers.has(triggeringEvent)) return;
  if (fields) {
    for (const name of new Set([...new FormData(form).keys(), ...fields.keys()]))
      if (!(name in own)) formData.delete(name);
    for (const [name, value] of fields) if (!(name in own)) formData.append(name, value);
  }
  for (const name of new Set(formData.keys()))
    if (formData.getAll(name).some((value) => value instanceof File)) formData.delete(name);
});

// Before the answer is drawn, so that it reaches the element that asked.
document.addEventListener("htmx:beforeOnLoad", (e) =>
  carriers.get(e.detail.requestConfig.triggeringEvent)?.release(),
);

/** For htmx: the body of a request that holds a piece of a file. */
export function encode(data) {
  if (!(data.get("_piece") instanceof Blob)) return null;
  const body = new FormData(); // what htmx gives is only like one
  for (const [name, value] of data.entries()) body.append(name, value);
  return body;
}

function release(waiting, ref, type) {
  for (const el of waiting) {
    // A newer request of the same element holds it.
    if (el.getAttribute("data-phx-ref-lock") !== ref) continue;
    el.removeAttribute("data-phx-ref-src");
    el.removeAttribute("data-phx-ref-lock");
    el.classList.remove(`phx-${type}-loading`);
    catchUp(el, false);
  }
}

// A form carries text. A list of plain values is sent as several of one name,
// and anything deeper as JSON.
function plain(values) {
  const flat = {};
  for (const [name, value] of Object.entries(values)) {
    if (value === undefined) continue;
    const deep =
      value !== null &&
      typeof value === "object" &&
      !(Array.isArray(value) && value.every((v) => v === null || typeof v !== "object"));
    flat[name] = deep
      ? JSON.stringify(value)
      : Array.isArray(value)
        ? value.map((v) => String(v ?? ""))
        : String(value ?? "");
  }
  return flat;
}

const visit = (href, replace, source) =>
  void htmx.ajax("GET", href, {
    source,
    ...(source === document.body && { target: document.body, swap: "innerHTML" }),
    ...(replace ? { replace: href } : { push: href }),
  });

/** What the server wants done with its answer: the header of moja.Trigger. */
export function runAnswer(xhr) {
  const commands = xhr.getResponseHeader("Moja-Trigger");
  if (commands) execJS(document.body, commands);
}

// --- On the page ------------------------------------------------------------

const focusStack = [];

// Once more after two frames: what is focused may be shown by the same press.
function focusSoon(focus) {
  focus();
  const before = document.activeElement;
  requestAnimationFrame(() =>
    requestAnimationFrame(() => {
      if (document.activeElement === before) focus();
    }),
  );
}

const FOCUSABLE =
  "a[href], area[href], input:not([disabled], [type=hidden]), select:not([disabled]), textarea:not([disabled]), button:not([disabled]), iframe, [tabindex]:not([tabindex='-1'])";

const focusFirst = (el) =>
  [...el.querySelectorAll(FOCUSABLE)].find((one) => {
    one.focus();
    return document.activeElement === one;
  });

function toggleAttribute(el, name, on, off) {
  const has = el.hasAttribute(name);
  if (off === undefined) setAttribute(el, name, has ? null : on);
  else setAttribute(el, name, has && el.getAttribute(name) === on ? off : on);
}

const visible = (el) =>
  !!(el.offsetWidth || el.offsetHeight || el.getClientRects().length);

const TIME = 200;

// A transition is three lists of classes: while it runs, its start, its end.
function play(el, transition, time = TIME) {
  const [run = [], start = [], end = []] = transition ?? [];
  if (!run.length) return Promise.resolve();
  el.classList.remove(...run, ...end);
  el.classList.add(...start);
  requestAnimationFrame(() => {
    el.classList.add(...run);
    requestAnimationFrame(() => {
      el.classList.remove(...start);
      el.classList.add(...end);
    });
  });
  return new Promise((done) =>
    setTimeout(() => {
      el.classList.remove(...run, ...start, ...end);
      done();
    }, time),
  );
}

async function classes(el, { names, transition, time }, on) {
  const wanted = names.map((name) => [name, on(name)]);
  if (transition?.[0]?.length) await play(el, transition, time);
  else await new Promise(requestAnimationFrame);
  for (const [name, state] of wanted) setClass(el, name, state);
}

async function hide(el, { time }, transition) {
  await play(el, transition, time);
  setDisplay(el, "none");
}

function show(el, { display, time }, transition) {
  setDisplay(el, display ?? { TR: "table-row", TD: "table-cell" }[el.nodeName] ?? "block");
  void play(el, transition, time);
}

/** phx-remove: runs it and says how long the element stays for it. */
export function runRemoval(el) {
  const encoded = el.getAttribute("phx-remove");
  execJS(el, encoded, "remove");
  return Math.max(
    0,
    ...read(encoded).map(([, { transition, time }]) =>
      transition?.[0]?.length ? (time ?? TIME) : 0,
    ),
  );
}

// --- For the scripts of components ------------------------------------------

/** What `this.js()` of a hook gives. */
export const scripting = (el) => {
  const names = (list) => (Array.isArray(list) ? list : list.split(" "));
  return {
    exec: (encoded) => execJS(el, encoded),
    show: (one, options = {}) => COMMANDS.show(one, options),
    hide: (one, options = {}) => COMMANDS.hide(one, options),
    toggle: (one, options = {}) =>
      COMMANDS.toggle(one, { ...options, ins: options.in, outs: options.out }),
    addClass: (one, list, options) => COMMANDS.add_class(one, { ...options, names: names(list) }),
    removeClass: (one, list, options) =>
      COMMANDS.remove_class(one, { ...options, names: names(list) }),
    toggleClass: (one, list, options) =>
      COMMANDS.toggle_class(one, { ...options, names: names(list) }),
    setAttribute,
    removeAttribute: (one, name) => setAttribute(one, name, null),
    toggleAttribute,
    ignoreAttributes,
    push: (one, event, { value, target } = {}) => push(one, { event, value, target }),
    navigate: (href, { replace } = {}) => visit(href, replace, document.body),
    patch: (href, { replace } = {}) => visit(href, replace, el),
  };
};
