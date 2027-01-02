// The scripts of the components (phx-hook=".Slider"), taken from the LiveView
// edition by `go generate ./moja` and loaded when a page first needs one. They
// get what LiveView gives them: el, liveSocket, js(), pushEvent, handleEvent,
// upload, and mounted, beforeUpdate, updated, destroyed, disconnected and
// reconnected at the same moments.
import { execJS, push, scripting } from "./commands.js";
import { dropPreviews, showPreviews, upload } from "./uploads.js";

const hooks = new Map(); // element -> hook
const definitions = new Map(); // name -> what the file exports, or its promise
const started = new WeakSet(); // elements whose phx-mounted has run
const loading = new Set();
let connected = true;

// The little of LiveView's client that runtime.js and the scripts ask for.
window.liveSocket = {
  execJS: (el, encoded, type) => execJS(el, encoded, type ?? "hook"),
  binding: (name) => `phx-${name}`,
  isConnected: () => connected,
  js: () => scripting(document.body),
};

// A message that the page came with, and that was shown. The server has
// forgotten it already, when it drew the page.
function clearFlash(key) {
  for (const el of document.querySelectorAll(`[data-flash="${key}"]`)) {
    const holder = el.closest("[data-flash-sig]");
    el.remove();
    if (!holder?.querySelector("[data-flash]")) holder?.removeAttribute("data-flash-sig");
  }
}

class Hook {
  constructor(el, definition) {
    this.el = el;
    this.listeners = [];
    Object.assign(this, definition);
  }
  get liveSocket() {
    return window.liveSocket;
  }
  js() {
    return scripting(this.el);
  }
  pushEvent(event, value = {}) {
    if (event === "lv:clear-flash") return clearFlash(value.key);
    return push(this.el, { event, value });
  }
  // The answer is for the part of the page that `target` is in.
  pushEventTo(target, event, value = {}) {
    const el = typeof target === "string" ? document.querySelector(target) : target;
    return push(el ?? this.el, { event, value });
  }
  handleEvent(name, run) {
    const listener = [`phx:${name}`, (e) => run(e.detail)];
    this.listeners.push(listener);
    window.addEventListener(...listener);
    return listener;
  }
  removeHandleEvent(listener) {
    window.removeEventListener(...listener);
  }
  upload(name, files) {
    return upload(document, name, files);
  }
  uploadTo(target, name, files) {
    return upload(target.closest?.("form") ?? document, name, files);
  }
}

export const hookOf = (el) => hooks.get(el);

const within = (root, selector) => [
  ...(root.matches?.(selector) ? [root] : []),
  ...root.querySelectorAll(selector),
];

/** Sets up the scripts in `root`, and runs phx-mounted. */
export function mount(root) {
  showPreviews(root);
  for (const el of within(root, "[phx-hook], [phx-mounted]")) {
    const name = el.getAttribute("phx-hook");
    if (name) start(el, name.replace(/^\./, ""));
    if (el.hasAttribute("phx-mounted") && !started.has(el)) {
      started.add(el);
      execJS(el, el.getAttribute("phx-mounted"), "mounted");
    }
  }
}

function start(el, name) {
  if (hooks.has(el)) return;
  const definition = definitions.get(name);
  if (definition && !(definition instanceof Promise)) {
    const hook = new Hook(el, definition);
    hooks.set(el, hook);
    hook.mounted?.();
    return;
  }
  if (!definition) definitions.set(name, load(name));
  definitions.get(name).then(() => {
    // It may have gone, or changed its script, before the file came.
    const now = el.isConnected && el.getAttribute("phx-hook")?.replace(/^\./, "");
    if (now === name && !(definitions.get(name) instanceof Promise)) start(el, name);
  });
}

async function load(name) {
  loading.add(name);
  try {
    const module = await import(`./hooks/${name}.js`);
    definitions.set(name, module.default);
  } catch (error) {
    definitions.delete(name); // the next element tries again
    console.error(`moja: the script ${name} did not load`, error);
  } finally {
    loading.delete(name);
  }
}

/** Takes down the scripts in `root`, which leaves the page. */
export function destroy(root) {
  dropPreviews(root);
  for (const el of within(root, "[phx-hook]")) {
    const hook = hooks.get(el);
    if (!hook) continue;
    hooks.delete(el);
    hook.destroyed?.();
    for (const listener of hook.listeners) window.removeEventListener(...listener);
  }
}

/** A request that did not reach the server, and the first that does again. */
export function connection(now) {
  if (now === connected) return;
  connected = now;
  for (const hook of hooks.values())
    if (now) hook.reconnected?.();
    else hook.disconnected?.();
}

/** Whether every script on the page is set up. For tests. */
export const settled = () =>
  loading.size === 0 &&
  within(document.body, "[phx-hook]").every((el) => hooks.has(el));
