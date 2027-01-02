// hx-swap="patch": the answer changes the page in place, by LiveView's rules.
//
// - An element with an id is the same element before and after, also when it
//   moved. One without is matched by its place and kind.
// - The text field in use keeps its text and caret.
// - phx-update="ignore": what is inside belongs to the browser; only data-*
//   attributes of the element itself change.
// - phx-update="stream": children are added or changed by id, and stay when the
//   answer does not name them. data-stream-at="0" puts one first,
//   data-stream-delete takes one away, and data-stream-reset on the container
//   takes away all that the answer does not name. data-stream-limit="-50" keeps
//   the last 50, "50" the first.
// - An element whose own request is still on its way is left for that answer.
import { runRemoval } from "./commands.js";
import { keep } from "./keep.js";
import { destroy, hookOf, mount } from "./hooks.js";
import { sync } from "./uploads.js";

const LOCK = "data-phx-ref-lock";
// What an element missed while it waited: the last of it, and all with a stream,
// which names only what is new.
const missed = new WeakMap();

/** Patches `target` and gives back the elements that are new. */
export function patch(target, fragment, { outer = false } = {}) {
  const run = begin(target, outer ? target.parentElement : target);
  const focused = document.activeElement;
  const { selectionStart, selectionEnd } = caretOf(focused);

  if (outer) {
    const to = fragment.firstElementChild;
    if (!to || to.nodeName !== target.nodeName) {
      destroy(target);
      const fresh = [...fragment.children].map((el) => document.adoptNode(el));
      target.replaceWith(...fresh);
      run.added.push(...fresh);
    } else update(target, to, run);
  } else children(target, fragment, run);
  finish(run);

  if (focused?.isConnected && focused !== document.activeElement && textual(focused)) {
    focused.focus({ preventScroll: true });
    if (selectionStart != null) focused.setSelectionRange(selectionStart, selectionEnd);
  }
  // Before the scripts hear of it: one may send the files that are left.
  sync(target);
  for (const el of run.added) mount(el);
  for (const hook of run.updated) hook.updated?.();
  const posting = [...target.querySelectorAll("form[phx-trigger-action]")][0];
  if (posting) HTMLFormElement.prototype.submit.call(posting);
  return run.added;
}

/**
 * An element is free again: it gets what it missed. Before its own answer is
 * drawn that is only what came for streams in it, since the answer has all the
 * rest, and newer. `drawn`: the answer is in the page.
 */
export function catchUp(el, drawn) {
  const late = missed.get(el) ?? [];
  if (el.hasAttribute(LOCK) || (!drawn && !late.some(streams))) return;
  missed.delete(el);
  if (el.isConnected) for (const to of late) patchElement(el, to);
}

const streams = (el) => el.querySelector("[phx-update=stream]") !== null;

function begin(target, root) {
  const run = { root, live: new Map(), kept: new Set(), gone: [], added: [], updated: new Set() };
  for (const el of target.querySelectorAll("[id]")) if (!run.live.has(el.id)) run.live.set(el.id, el);
  return run;
}

// What its parent no longer holds leaves at the end: until then another part of
// the answer may take it, or something in it, to its new place.
function finish(run) {
  for (const el of run.gone) if (!run.kept.has(el)) discard(el);
}

function patchElement(el, to) {
  const run = begin(el, el.parentElement);
  update(el, to, run);
  finish(run);
  sync(el);
  for (const child of run.added) {
    mount(child);
    window.htmx.process(child);
  }
  for (const hook of run.updated) hook.updated?.();
}

function update(from, to, run) {
  // The lock is of an element with everything in it.
  if (from.hasAttribute(LOCK)) {
    const before = (missed.get(from) ?? []).filter(streams);
    missed.set(from, [...before, to.cloneNode(true)]);
    return;
  }
  missed.delete(from);
  keep(from, to);
  const ignored = from.matches("[phx-update=ignore], [data-phx-update=ignore]");
  const hook = hookOf(from);
  if (hook && (ignored ? !sameData(from, to) : !from.isEqualNode(to))) {
    hook.beforeUpdate?.(to);
    run.updated.add(hook);
  }
  if (ignored) return data(from, to);
  if (from.type === "number" && from.validity?.badInput) return;
  if (from === document.activeElement && editable(from)) {
    if (from.localName !== "select") attributes(from, to, ["value"]);
    if (from.checked !== to.checked) from.checked = to.checked; // a box is not being typed in
    if (from.value === to.value && to.hasAttribute("value"))
      from.setAttribute("value", to.getAttribute("value"));
    return;
  }
  const links = htmxOf(from);
  attributes(from, to);
  if (from.localName === "textarea") {
    if (from.value !== to.value) from.value = to.value;
    if (from.textContent !== to.textContent) from.textContent = to.textContent;
    return;
  }
  children(from, to, run);
  properties(from, to);
  // htmx reads its attributes once, so an element with new ones is read again.
  if (links !== htmxOf(from)) window.htmx.process(from);
}

function children(from, to, run) {
  if (to.getAttribute?.("phx-update") === "stream") return stream(from, to, run);
  const placed = new Set();
  let at = from.firstChild;
  const next = () => {
    while (at && placed.has(at)) at = at.nextSibling;
  };
  for (const want of [...to.childNodes]) {
    next();
    const match = matchOf(want, at, from, placed, run);
    if (match) {
      if (match !== at) from.insertBefore(match, at);
      placed.add(match);
      if (match.nodeType === Node.ELEMENT_NODE) update(match, want, run);
      else if (match.nodeValue !== want.nodeValue) match.nodeValue = want.nodeValue;
    } else placed.add(add(from, want, at, run));
  }
  for (const child of [...from.childNodes]) {
    if (placed.has(child)) continue;
    if (child.nodeType === Node.ELEMENT_NODE) run.gone.push(child);
    else child.remove();
  }
}

function matchOf(want, at, parent, placed, run) {
  if (want.id) {
    const el = run.live.get(want.id);
    const fits =
      el &&
      el.nodeName === want.nodeName &&
      el.namespaceURI === want.namespaceURI &&
      run.root.contains(el) &&
      !el.contains(parent);
    if (fits) {
      run.live.delete(want.id);
      run.kept.add(el);
    }
    return fits ? el : null;
  }
  if (want.nodeType !== Node.ELEMENT_NODE)
    return at?.nodeType === want.nodeType ? at : null;
  for (let el = at; el; el = el.nextSibling)
    if (!placed.has(el) && el.nodeName === want.nodeName && !el.id) return el;
  return null;
}

function add(parent, want, before, run) {
  const node = document.importNode(want, true);
  // A script written by an answer does not run, and it is none of the page's.
  parent.insertBefore(node, before);
  if (node.nodeType !== Node.ELEMENT_NODE) return node;
  // What is known already and now stands inside something new comes along.
  for (const inner of [...node.querySelectorAll("[id]")]) {
    const el = run.live.get(inner.id);
    if (!inner.isConnected || !el || el.nodeName !== inner.nodeName || el.contains(node))
      continue;
    run.live.delete(inner.id);
    run.kept.add(el);
    const copy = inner.cloneNode(true);
    inner.replaceWith(el);
    update(el, copy, run);
  }
  run.added.push(node);
  return node;
}

function discard(node) {
  if (node.hasAttribute("phx-remove")) {
    if (node.dataset.leaving !== undefined) return;
    node.dataset.leaving = "";
    const wait = runRemoval(node);
    if (wait)
      return void setTimeout(() => {
        destroy(node);
        node.remove();
      }, wait);
  }
  destroy(node);
  node.remove();
}

function stream(from, to, run) {
  attributes(from, to, [], ["data-stream-reset"]);
  const named = new Set();
  for (const want of [...to.children]) {
    named.add(want.id);
    const el = [...from.children].find((child) => child.id === want.id);
    if (want.hasAttribute("data-stream-delete")) {
      if (el) discard(el);
      continue;
    }
    const at = want.getAttribute("data-stream-at");
    want.removeAttribute("data-stream-at");
    if (el) update(el, want, run);
    else add(from, want, at === null ? null : (from.children[Number(at)] ?? null), run);
  }
  if (to.hasAttribute("data-stream-reset")) {
    for (const el of [...from.children]) if (!named.has(el.id)) discard(el);
    // In the answer's order.
    for (const want of to.children) {
      const el = document.getElementById(want.id);
      if (el) from.append(el);
    }
  }
  const limit = Number(to.getAttribute("data-stream-limit") ?? 0);
  const extra = Math.abs(limit) ? from.children.length - Math.abs(limit) : 0;
  for (let n = 0; n < extra; n++)
    discard(limit < 0 ? from.firstElementChild : from.lastElementChild);
}

// What is the browser's own, and no part of an answer.
const OWN = /^data-phx-ref-/;

function attributes(from, to, without = [], drop = []) {
  for (const { name, value } of to.attributes)
    if (!without.includes(name) && !drop.includes(name) && from.getAttribute(name) !== value)
      from.setAttribute(name, value);
  for (const { name } of [...from.attributes])
    if (!to.hasAttribute(name) && !OWN.test(name)) from.removeAttribute(name);
}

// A property that the person changed is no longer the attribute's.
function properties(from, to) {
  if (from.localName === "input") {
    if (from.checked !== to.checked) from.checked = to.checked;
    if (from.type !== "file" && from.value !== to.value) from.value = to.value;
  } else if (from.localName === "option") {
    if (from.selected !== to.selected) from.selected = to.selected;
  } else if (from.localName === "select" && !from.multiple) {
    const chosen = [...from.options].findIndex((option) => option.hasAttribute("selected"));
    from.selectedIndex = Math.max(chosen, from.options.length ? 0 : -1);
  }
}

function data(from, to) {
  for (const { name, value } of to.attributes)
    if (name.startsWith("data-") && from.getAttribute(name) !== value)
      from.setAttribute(name, value);
  for (const { name } of [...from.attributes])
    if (name.startsWith("data-") && !to.hasAttribute(name) && !OWN.test(name))
      from.removeAttribute(name);
}

const sameData = (a, b) =>
  JSON.stringify(Object.entries(a.dataset).sort()) ===
  JSON.stringify(Object.entries(b.dataset).sort());

const htmxOf = (el) =>
  [...el.attributes]
    .filter(({ name }) => name.startsWith("hx-"))
    .map(({ name, value }) => `${name}=${value}`)
    .join("\n");

const editable = (el) =>
  el.matches("input:not([type=button], [type=hidden]), select, textarea") ||
  customElements.get(el.localName)?.formAssociated === true;

const textual = (el) =>
  el.matches?.(
    "textarea, input:not([type=button], [type=submit], [type=reset], [type=checkbox], [type=radio], [type=range], [type=color], [type=file], [type=image])",
  );

function caretOf(el) {
  return el && textual(el) && ["textarea", "text", "search", "url", "tel", "password"].includes(el.type)
    ? el
    : {};
}
