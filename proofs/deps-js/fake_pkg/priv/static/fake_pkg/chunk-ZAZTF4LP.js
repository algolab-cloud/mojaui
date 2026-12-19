import {
  announce
} from "./chunk-HTNMJGBC.js";
import {
  cssSupports,
  isAndroid,
  isBrowser,
  isIOS,
  isRTL,
  opposite,
  physicalSide,
  swallowNextClick
} from "./chunk-JH4M22HA.js";
import {
  AsleepPart,
  afterBind,
  animateEntering,
  animateIn,
  animateOutTogether,
  attrs,
  authorOwned,
  awake,
  bind,
  checkControlled,
  checkEvent,
  checkPrevented,
  checkRoles,
  conditional,
  connect,
  createDetails,
  createStore,
  dev,
  emit,
  enlist,
  exitAttrs,
  expectControlled,
  exposeShortcuts,
  firstAsleep,
  forgetControlled,
  heardControlled,
  heldState,
  isAsleep,
  isDismissal,
  isMeasuring,
  liveAttrs,
  madeLabel,
  onProps,
  ordered,
  present,
  propsRendered,
  provisional,
  references,
  renders,
  resolveSource,
  sameSlotState,
  sameValue,
  selectedKeys,
  selects,
  standFor,
  subscribe,
  trusted,
  warn,
  warnMissing,
  withSource,
  writeOpen,
  yieldToAuthor
} from "./chunk-4AEZHEMY.js";
import {
  isComposing,
  on,
  onDocument,
  selectEvent
} from "./chunk-HATBNPJ6.js";
import {
  afterPaint,
  ahead,
  entering,
  registerUninherited,
  setStyle,
  visuallyHiddenStyle,
  writeStyle
} from "./chunk-67NUGLQ6.js";

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/keep.js
var lifecycles = /* @__PURE__ */ new WeakMap();
var making;
var deferring = false;
var destroying = 0;
function whileDestroying(run) {
  destroying++;
  try {
    run();
  } finally {
    destroying--;
  }
}
function withLifecycle(make) {
  const outer = making;
  const lifecycle = { starts: [] };
  making = lifecycle;
  let instance;
  try {
    instance = make();
  } finally {
    making = outer;
  }
  lifecycles.set(instance, lifecycle);
  if (outer) {
    outer.starts.push(() => {
      keep(instance);
      return () => release(instance);
    });
  } else if (!deferring && typeof document !== "undefined") {
    keep(instance);
  }
  return instance;
}
function whenKept(start) {
  if (making) {
    making.starts.push(start);
  } else if (dev) {
    warn(
      "`whenKept` runs only while an instance is made, so this work never starts."
    );
  }
}
function extendLifecycle(instance, run) {
  const outer = making;
  const added = { starts: [] };
  making = added;
  try {
    run();
  } finally {
    making = outer;
  }
  const lifecycle = lifecycles.get(instance);
  if (!lifecycle) {
    return;
  }
  lifecycle.starts.push(...added.starts);
  for (const start of lifecycle.stops ? added.starts : []) {
    const stop = start();
    if (stop) {
      lifecycle.stops.push(stop);
    }
  }
}
function keep(instance) {
  const lifecycle = lifecycles.get(instance);
  if (!lifecycle || lifecycle.stops) {
    return;
  }
  const stops2 = lifecycle.stops = [];
  for (const start of lifecycle.starts) {
    const stop = start();
    if (stop) {
      stops2.push(stop);
    }
  }
}
function release(instance) {
  const lifecycle = lifecycles.get(instance);
  const stops2 = lifecycle?.stops;
  if (!stops2) {
    return;
  }
  lifecycle.stops = void 0;
  stops2.forEach((stop) => stop());
}
function discard(instance) {
  release(instance);
  lifecycles.delete(instance);
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/controller.js
var attach = /* @__PURE__ */ Symbol.for("ui-sdk.controller.attach");
var detach = /* @__PURE__ */ Symbol.for("ui-sdk.controller.detach");
var attached = /* @__PURE__ */ Symbol.for("ui-sdk.controller.attached");
function attachController(controller, api) {
  ;
  controller?.[attach]?.(api);
}
function detachController(controller, api) {
  ;
  controller?.[detach]?.(api);
}
var methodName = (key) => typeof key === "string" && /^[a-z]/.test(key) && !/^(internal|then|toJSON)$/.test(key) && !(key in {});
var isRead = (key) => typeof key === "string" && /^(is|get|has|can)[A-Z]/.test(key);
function createController() {
  let current;
  let hasAttached = false;
  const methods = /* @__PURE__ */ new Map();
  const read = (key) => key === "internal" ? void 0 : current?.[key];
  const forward = (key) => {
    let method = methods.get(key);
    if (method) {
      return method;
    }
    let warned = false;
    method = (...args) => {
      const value = read(key);
      if (typeof value === "function") {
        return value.apply(current, args);
      }
      if (dev && !hasAttached && !warned && !isRead(key)) {
        warned = true;
        warn(
          `${String(key)}() was called before its component attached and did nothing.`
        );
      }
    };
    methods.set(key, method);
    return method;
  };
  const valueOf = (key) => {
    if (!current) {
      return methodName(key) ? forward(key) : void 0;
    }
    const value = read(key);
    return typeof value === "function" ? forward(key) : value;
  };
  const isMember = (key) => key !== "internal" && !!current && Object.hasOwn(current, key);
  const listeners = /* @__PURE__ */ new Map();
  const listen3 = (listener) => current?.subscribe?.(listener);
  const relisten = () => listeners.forEach((stop, listener) => {
    stop?.();
    listeners.set(listener, listen3(listener));
    listener();
  });
  function subscribe2(listener) {
    if (!listeners.has(listener)) {
      listeners.set(listener, listen3(listener));
    }
    return () => {
      listeners.get(listener)?.();
      listeners.delete(listener);
    };
  }
  return new Proxy(/* @__PURE__ */ Object.create(null), {
    get(_, key) {
      if (key === attach) {
        return (api) => {
          current = api;
          if (dev) {
            hasAttached = true;
          }
          relisten();
        };
      }
      if (key === attached) {
        return current !== void 0;
      }
      if (key === detach) {
        return (api) => {
          if (current === api) {
            current = void 0;
            relisten();
          }
        };
      }
      if (key === "subscribe") {
        return subscribe2;
      }
      return valueOf(key);
    },
    has: (_, key) => isMember(key),
    ownKeys: () => current ? Reflect.ownKeys(current).filter(isMember) : [],
    getOwnPropertyDescriptor: (_, key) => isMember(key) ? { value: valueOf(key), enumerable: true, configurable: true } : void 0
  });
}
function connectController(context, api) {
  let current = context.options().controller;
  let kept = false;
  whenKept(() => {
    kept = true;
    attachController(current, api);
    return () => {
      kept = false;
      detachController(current, api);
    };
  });
  context.onOptions(({ controller }) => {
    if (controller === current) {
      return;
    }
    detachController(current, api);
    current = controller;
    if (kept) {
      attachController(controller, api);
    }
  });
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/platform/platform.js
function supportsTopLayer() {
  return isBrowser && typeof HTMLElement.prototype.showPopover === "function";
}
var portalWatchers = /* @__PURE__ */ new Set();
function watchPortals(watch) {
  const ref2 = new WeakRef(watch);
  portalWatchers.add(ref2);
  return () => {
    portalWatchers.delete(ref2);
  };
}
function portalTarget(container) {
  if (container) {
    for (const ref2 of portalWatchers) {
      const watch = ref2.deref();
      if (watch) {
        watch(container);
      } else {
        portalWatchers.delete(ref2);
      }
    }
    return container;
  }
  if (isBrowser && !supportsTopLayer()) {
    return document.body;
  }
  return null;
}
var places = /* @__PURE__ */ new WeakMap();
function renderedAt(node, place2) {
  places.set(node, place2);
}
function rendersInside(outer, node) {
  let at = node;
  while (at && !outer.contains(at)) {
    const place2 = places.get(at)?.();
    at = place2?.isConnected ? place2 : at.parentNode ?? at.host;
  }
  return !!at;
}
function activeElement(doc = document) {
  let active2 = doc.activeElement;
  while (active2?.shadowRoot?.activeElement) {
    active2 = active2.shadowRoot.activeElement;
  }
  return active2;
}
function composedHops(node) {
  const hops = [node];
  let at = node;
  while (at) {
    const next = at.assignedSlot ?? at.parentNode ?? at.host;
    if (next && next !== at.parentNode) {
      hops.push(next);
    }
    at = next;
  }
  return hops;
}
function composedContains(container, node) {
  return composedHops(node).some((hop) => container.contains(hop));
}
function composedClosest(node, selector) {
  for (const hop of composedHops(node)) {
    const found2 = hop.closest?.(selector);
    if (found2) {
      return found2;
    }
  }
  return null;
}
var platformOverride;
var apple;
function isApple() {
  if (platformOverride) {
    return platformOverride === "apple";
  }
  return apple ??= isBrowser && /Mac|iPhone|iPad|iPod/.test(navigator.platform || navigator.userAgent);
}
function initialApple() {
  return platformOverride === "apple";
}
var keyNames = {
  alt: "Alt",
  option: "Alt",
  opt: "Alt",
  shift: "Shift",
  ctrl: "Control",
  control: "Control",
  cmd: "Meta",
  command: "Meta",
  meta: "Meta",
  backspace: "Backspace",
  delete: "Delete",
  del: "Delete",
  enter: "Enter",
  return: "Enter",
  escape: "Escape",
  esc: "Escape",
  tab: "Tab",
  space: "Space",
  up: "ArrowUp",
  down: "ArrowDown",
  left: "ArrowLeft",
  right: "ArrowRight",
  arrowup: "ArrowUp",
  arrowdown: "ArrowDown",
  arrowleft: "ArrowLeft",
  arrowright: "ArrowRight",
  home: "Home",
  end: "End",
  pageup: "PageUp",
  pagedown: "PageDown"
};
function ariaKeys(shortcut, apple2) {
  return shortcut.split("+").map((key) => {
    const lower = key.toLowerCase();
    if (lower === "mod") {
      return apple2 ? "Meta" : "Control";
    }
    if (keyNames[lower]) {
      return keyNames[lower];
    }
    return key.length > 1 ? key[0].toUpperCase() + key.slice(1) : key.toUpperCase();
  }).join("+");
}
function ariaKeyshortcuts(shortcut, apple2 = isApple()) {
  return eachShortcut(shortcut).map((one) => ariaKeys(one, apple2)).join(" ");
}
var appleGlyphs = {
  Meta: "\u2318",
  Control: "\u2303",
  Alt: "\u2325",
  Shift: "\u21E7",
  Backspace: "\u232B",
  Delete: "\u2326",
  Enter: "\u21A9",
  Escape: "\u238B",
  Tab: "\u21E5",
  Space: "\u2423",
  ArrowUp: "\u2191",
  ArrowDown: "\u2193",
  ArrowLeft: "\u2190",
  ArrowRight: "\u2192",
  PageUp: "\u21DE",
  PageDown: "\u21DF",
  Home: "\u2196",
  End: "\u2198"
};
var appleModifiers = ["Control", "Alt", "Shift", "Meta"];
var appleRank = (key) => {
  const rank = appleModifiers.indexOf(key);
  return rank === -1 ? appleModifiers.length : rank;
};
var names = {
  Control: "Ctrl",
  Delete: "Del",
  Escape: "Esc",
  ArrowUp: "Up",
  ArrowDown: "Down",
  ArrowLeft: "Left",
  ArrowRight: "Right"
};
function formatShortcut(shortcut, apple2 = isApple()) {
  const aria = ariaKeys(eachShortcut(shortcut)[0] ?? "", apple2);
  if (!aria) {
    return "";
  }
  const keys = aria.split("+");
  const text = apple2 ? keys.sort((a, b) => appleRank(a) - appleRank(b)).map((key) => appleGlyphs[key] ?? key).join("") : keys.map((key) => names[key] ?? key).join("+");
  return `\u2066${text}\u2069`;
}
function matchesKey(event, key) {
  const typed = event.key.length === 1 ? event.key.toLowerCase() : event.key;
  if (key === "Space") {
    return typed === " ";
  }
  if (!/^[A-Z0-9]$/.test(key)) {
    return typed.toLowerCase() === key.toLowerCase();
  }
  if (typed === key.toLowerCase()) {
    return true;
  }
  if (/^[a-z0-9]$/.test(typed)) {
    return false;
  }
  return event.code === (/\d/.test(key) ? `Digit${key}` : `Key${key}`);
}
var punctuation = {
  ",": ["Comma", "<"],
  ".": ["Period", ">"],
  "/": ["Slash", "?"],
  ";": ["Semicolon", ":"],
  "'": ["Quote", '"'],
  "[": ["BracketLeft", "{"],
  "]": ["BracketRight", "}"],
  "-": ["Minus", "_"],
  "=": ["Equal", "+"],
  "`": ["Backquote", "~"],
  "\\": ["Backslash", "|"]
};
function matchesPunctuation(event, key) {
  const physical = punctuation[key];
  if (!physical || event.code !== physical[0]) {
    return false;
  }
  return event.key === physical[1] || !/^[!-~]$/.test(event.key);
}
var parsed = [/* @__PURE__ */ new Map(), /* @__PURE__ */ new Map()];
var alternatives = /* @__PURE__ */ new Map();
function eachShortcut(shortcut) {
  return shortcut.split(/\s+/).filter(Boolean);
}
function matchesKeys(event, shortcut, apple2) {
  const cache = parsed[+apple2];
  let keys = cache.get(shortcut);
  if (!keys) {
    cache.set(shortcut, keys = ariaKeys(shortcut, apple2).split("+"));
  }
  const key = keys.at(-1);
  const shift = keys.includes("Shift");
  const alt = keys.includes("Alt");
  const symbol = !shift && key.length === 1 && !/\d/.test(key) && key.toLowerCase() === key.toUpperCase();
  const typed = matchesKey(event, key);
  return (typed || (shift || alt) && matchesPunctuation(event, key)) && event.metaKey === keys.includes("Meta") && event.ctrlKey === keys.includes("Control") && event.altKey === alt && (typed && symbol || event.shiftKey === shift);
}
function matchedShortcut(event, shortcut, apple2 = isApple()) {
  if (typeof event.key !== "string") {
    return void 0;
  }
  let all = alternatives.get(shortcut);
  if (!all) {
    alternatives.set(shortcut, all = eachShortcut(shortcut));
  }
  return all.find((one) => matchesKeys(event, one, apple2));
}
function hasCommandModifier(keys) {
  return /(^|\+)(Meta|Control|Alt)(\+|$)/.test(ariaKeys(keys, true));
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/item-key.js
function itemKey(value, itemToValue) {
  if (value === null || value === void 0) {
    return "";
  }
  if (itemToValue) {
    return itemToValue(value);
  }
  if (typeof value === "string") {
    return value;
  }
  if (typeof value === "object") {
    const own = value.value ?? value.id;
    if (own !== void 0 && own !== null && typeof own !== "object") {
      return String(own);
    }
  }
  return String(value);
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/derive.js
var derivations = /* @__PURE__ */ new WeakMap();
function register(store, derivation) {
  let list = derivations.get(store);
  if (!list) {
    derivations.set(store, list = []);
  }
  list.push(derivation);
}
function deriveFromOptions(context, keys, derive) {
  register(context.store, {
    from: "options",
    keys,
    derive
  });
}
function deriveState(context, keys, derive, { live: live2 = true } = {}) {
  const { store } = context;
  register(store, {
    from: "state",
    keys,
    derive
  });
  store.subscribe((liveOnly) => {
    if (liveOnly && !live2) {
      return;
    }
    const patch = derive(store.get());
    if (patch) {
      store.set(patch);
    }
  });
}
function withDerived(store, options, synced, state) {
  const list = derivations.get(store);
  if (!list) {
    return synced;
  }
  let result = synced ?? {};
  let copied = !synced;
  let hasKeys = !!synced;
  for (let index = 0; index < list.length; index++) {
    const derivation = list[index];
    if (!synced && derivation.from === "state") {
      continue;
    }
    const next = hasKeys ? { ...state, ...result } : state;
    const derived = derivation.from === "state" ? store.view(next, () => derivation.derive(next)) : derivation.derive(result, state, options);
    if (!derived && derivation.from === "options") {
      continue;
    }
    if (!copied) {
      result = { ...result };
      copied = true;
    }
    for (let keyIndex = 0; keyIndex < derivation.keys.length; keyIndex++) {
      const key = derivation.keys[keyIndex];
      if (derived && key in derived) {
        result[key] = derived[key];
        hasKeys = true;
      } else if (derivation.from === "state") {
        result[key] = next[key];
        hasKeys = true;
      }
    }
  }
  return hasKeys ? result : void 0;
}
var derives = (store) => derivations.has(store);

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/watchers.js
var watchers = {};
var earlier = /* @__PURE__ */ new Set();
var watchLater = /* @__PURE__ */ new WeakMap();
function watchWhileKept(instance, parts, definition, options) {
  whenKept(() => {
    let unwatch;
    let waiting;
    let entry;
    if (watchers.add) {
      unwatch = watchers.add(instance, parts, definition, options);
    } else if (typeof document !== "undefined") {
      earlier.add(waiting = new WeakRef(instance));
      entry = { parts, definition, options };
      watchLater.set(instance, entry);
      if (earlier.size % 1e3 === 0) {
        for (const old of earlier) {
          if (!old.deref()) {
            earlier.delete(old);
          }
        }
      }
    }
    return () => {
      ;
      (unwatch ?? entry?.unwatch)?.();
      unwatch = void 0;
      if (entry) {
        entry.unwatch = void 0;
      }
      if (waiting) {
        earlier.delete(waiting);
        waiting = void 0;
      }
    };
  });
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/primitive.js
function definePrimitive(definition) {
  const slots = definition.slots((slot) => slot);
  const keyed = Object.values(slots).some(
    (slot) => Object.values(
      slot.props ?? {}
    ).some((spec) => (typeof spec === "object" ? spec.kind : spec) === "key")
  );
  const name = definition.name;
  const label = definition.label ?? name;
  const slotNames = {};
  for (const slot in slots) {
    slotNames[slot] = slot === "root" ? name : `${name}-${slot}`;
  }
  if (dev) {
    checkRoles(slots, { component: label });
  }
  const make = (initialOptions) => {
    let options = initialOptions;
    const id = initialOptions.id;
    const base = definition.state(options);
    const initialSynced = definition.sync?.(options);
    const initial = initialSynced ? { ...base, ...initialSynced } : base;
    const live2 = definition.live ?? noLive;
    const store = createStore(initial, live2);
    let destroys;
    let optionsListeners;
    const from = dev ? { component: label, id } : void 0;
    const controlled = dev ? (definition.controlled ?? ["open", "value", "checked"]).filter(
      (key) => key in store.get()
    ) : noControlled;
    const paired = dev && (definition.formField || definition.options && "form" in definition.options) ? controlled.filter((key) => key === "value" || key === "checked") : noControlled;
    if (dev) {
      checkControlled(from, controlled, options, paired);
    }
    const baseSlots = dev ? warnMissing(slots, from) : slots;
    let used;
    function use(feature) {
      if (used?.has(feature)) {
        return;
      }
      if (!used) {
        used = /* @__PURE__ */ new Set();
        owner.slots = Object.create(baseSlots);
      }
      used.add(feature);
      Object.assign(owner.slots, feature.slots);
      if (feature.extend || Object.values(feature.slots).some((slot) => !slot.asleep)) {
        wake();
        feature.extend?.(api);
      }
    }
    const owner = {
      name,
      label,
      slots: baseSlots,
      slotNames,
      parts: /* @__PURE__ */ new Map(),
      keyed: /* @__PURE__ */ new Map(),
      rank: 0
    };
    const { parts } = owner;
    function keyOf(props = {}) {
      return props.id ?? (props.value == null ? "" : String(props.value));
    }
    let viewedParts;
    function part(slot, props = {}, rendering = false) {
      const key = keyOf(props);
      const entry = owner.keyed.get(slot);
      let found2 = entry instanceof Map ? entry.get(key) : entry?.key === key ? entry : void 0;
      if (!found2) {
        const mapKey = `${slot}:${key}`;
        found2 = owner.sleeping ? new AsleepPart(slot, key, mapKey, id, store, props, owner) : {
          slot,
          key,
          mapKey,
          id,
          api,
          store,
          props,
          el: void 0,
          owner,
          leases: 0
        };
        enlist(found2);
        if (rendering) {
          provisional(found2);
        }
      } else if (rendering) {
        return found2;
      }
      found2.props = props;
      propsRendered(found2);
      return found2;
    }
    function element2(slot, key) {
      if (key === void 0) {
        for (const part2 of ordered(owner).values()) {
          if (part2.slot === slot && part2.el?.isConnected) {
            return part2.el;
          }
        }
        return;
      }
      const el = parts.get(`${slot}:${key}`)?.el;
      return el?.isConnected ? el : void 0;
    }
    const context = {
      id,
      label,
      store,
      options: () => options,
      onOptions: (listener) => {
        ;
        (optionsListeners ??= []).push(listener);
      },
      onDestroy: (cleanup) => {
        ;
        (destroys ??= []).push(cleanup);
      },
      parts: () => ordered(owner).values(),
      element: element2,
      props: (slot, key = "") => {
        const shown = viewedParts?.[slot];
        return shown && keyOf(shown) === key ? shown : parts.get(`${slot}:${key}`)?.props;
      }
    };
    let api = void 0;
    function build() {
      api = definition.api(context);
      if (keyed) {
        const internal = api.internal ??= {};
        internal.keyOf ??= (value) => itemKey(value);
      }
      owner.api = api;
      connectController(context, api);
      if (dev) {
        for (const action of definition.agent?.actions ?? []) {
          if (typeof api[action] !== "function") {
            warn(
              `lists \`${action}\` in \`agent.actions\`, but its api has no such method.`,
              from
            );
          }
        }
      }
    }
    let waking = false;
    function wake() {
      const { sleeping } = owner;
      if (!sleeping || waking) {
        return;
      }
      waking = true;
      extendLifecycle(instance, build);
      owner.sleeping = void 0;
      for (const bind2 of [...sleeping.binds]) {
        bind2();
      }
    }
    if (definition.asleep?.(options)) {
      owner.sleeping = { wake, binds: /* @__PURE__ */ new Set() };
    } else {
      build();
    }
    let handing = false;
    let following2 = false;
    let destroyed = false;
    const syncFrom = (options2, state) => withDerived(store, options2, definition.sync?.(options2), state);
    const instance = {
      // Type-only. Lets adapters read slot props, state and api types.
      types: void 0,
      name,
      id,
      get: store.get,
      subscribe: store.subscribe,
      get api() {
        wake();
        return api;
      },
      part,
      use,
      // The state `next` would make, or undefined when it makes none new, so
      // a framework can render a controlled value before it commits it. For a
      // render, live keys alone make none: parts hear them once it commits.
      preview(next, rendering = false) {
        const synced = syncFrom({ ...next, id }, store.get());
        const current = store.get();
        for (const key in synced) {
          if (rendering && live2.includes(key)) {
            continue;
          }
          if (!sameValue(current[key], synced[key])) {
            return { ...current, ...synced };
          }
        }
      },
      get derives() {
        return derives(store);
      },
      // Runs `read` with `get()` returning `state`, and the api reading the
      // parts in `around` with the props given there, so a framework that
      // renders a preview reads the api, like a list's items or a radio
      // group's value, from it too.
      view(state, read, around) {
        const outer = viewedParts;
        viewedParts = around;
        try {
          return store.view(state, read);
        } finally {
          viewedParts = outer;
        }
      },
      setOptions(next) {
        const held2 = heldState(store);
        const arriving = next.id === id ? next : { ...next, id };
        const shown = dev && following2 ? syncFrom(arriving, held2) : void 0;
        options = arriving;
        if (dev) {
          checkControlled(from, controlled, options, paired);
        }
        if (owner.sleeping && !definition.asleep(options)) {
          wake();
        }
        const synced = syncFrom(options, held2);
        if (dev && shown) {
          const torn = tornKeys(shown, synced, held2);
          if (torn.length) {
            emit({ type: "relay", ...from, keys: torn });
          }
        }
        let source;
        handing = true;
        handingOver++;
        try {
          if (optionsListeners) {
            for (const listener of optionsListeners) {
              source = listener(options, synced) ?? source;
            }
          }
          const landing = heldState(store) === held2 ? synced : syncFrom(options, heldState(store));
          if (landing) {
            withSource(source, () => store.set(landing, true));
          }
        } finally {
          handing = false;
          handingOver--;
        }
      },
      // The state a new instance with `next` would start at. The web adapter
      // reads a form reset's defaults from it when properties set before
      // connecting started an element elsewhere.
      startState: (next) => definition.state({ ...next, id }),
      // Reads the keys `sync` makes from `current`, a framework's props, from
      // now on: state has them the moment the props change, before
      // `setOptions` hands them over from an effect, and parts the framework
      // renders read them through it rather than hear the store. Pass the same
      // object while the props stay the same. Returns a read of what `sync`
      // makes of them. Given the options an earlier read had as `before`, it
      // reads what those make of the same state, so a framework tells what
      // the props changed from what state did.
      follow(current) {
        following2 = true;
        let last;
        let synced;
        const read = (state = heldState(store), before) => {
          if (before) {
            return syncFrom({ ...before, id }, state);
          }
          if (destroyed) {
            return synced;
          }
          const options2 = current();
          if (last?.options !== options2 || last.state !== state) {
            const next = syncFrom({ ...options2, id }, state);
            synced = last?.options === options2 ? keepLanded(state, synced, next) : next;
            last = { options: options2, state };
          }
          return synced;
        };
        store.follow(read);
        if (dev) {
          store.subscribe((_, delivered, keys) => {
            if (handing && !delivered && !isMeasuring()) {
              emit({ type: "relay", ...from, keys: [...keys] });
            }
          });
        }
        return read;
      },
      // The instance left the page. Stops what it started outside itself for
      // good, then runs its `onDestroy` callbacks, which settle what waits on
      // it, like a popup's pending `open()`. Adapters call it once the
      // component unmounts, and a second call does nothing.
      destroy() {
        if (destroyed) {
          return;
        }
        destroyed = true;
        discard(instance);
        if (destroys) {
          whileDestroying(() => {
            for (let index = 0; index < destroys.length; index++) {
              destroys[index]();
            }
          });
        }
        if (dev) {
          emit({ type: "instance", action: "destroy", ...from, controlled });
        }
      }
    };
    standFor(instance, store);
    watchWhileKept(instance, parts, definition, context.options);
    if (dev) {
      emit({ type: "instance", action: "create", ...from, controlled });
    }
    return instance;
  };
  const create = (initialOptions) => withLifecycle(() => make(initialOptions));
  Object.defineProperty(create, "name", { value: name });
  return Object.assign(create, {
    options: definition.options,
    slots
  });
}
function tornKeys(shown, landed, held2) {
  const before = shown;
  const after = landed ?? {};
  const base = held2;
  const keys = /* @__PURE__ */ new Set([...Object.keys(before), ...Object.keys(after)]);
  return [...keys].filter(
    (key) => !sameValue(
      key in before ? before[key] : base[key],
      key in after ? after[key] : base[key]
    )
  );
}
var noLive = [];
var noControlled = [];
var schemas = /* @__PURE__ */ new WeakMap();
function schemaOf(primitive) {
  let schema = schemas.get(primitive);
  if (!schema) {
    const { options, slots = {} } = primitive;
    schema = {
      options: { debug: "boolean", ...options },
      slots: Object.fromEntries(
        Object.entries(slots).map(([slot, def]) => [
          slot,
          def.props ?? {}
        ])
      )
    };
    schemas.set(primitive, schema);
  }
  return schema;
}
var handingOver = 0;
var isHandingOver = () => handingOver > 0;
var renderVersion = (instance) => renders(instance);
function keepLanded(state, delivered, next) {
  if (!delivered || !next) {
    return next;
  }
  let result = next;
  for (const key in next) {
    if (state[key] !== next[key] && state[key] === delivered[key] && sameSlotState(state[key], next[key])) {
      if (result === next) {
        result = { ...next };
      }
      result[key] = state[key];
    }
  }
  return result;
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/attrs.js
function openAttrs(open) {
  return {
    "data-open": open ? "" : void 0,
    "data-closed": open ? void 0 : ""
  };
}
function checkedAttrs(checked) {
  return {
    "data-checked": checked === true ? "" : void 0,
    "data-unchecked": checked === false ? "" : void 0,
    "data-indeterminate": checked === "indeterminate" ? "" : void 0
  };
}
var unsafeIdPart = /[\s%]/;
function idPart(value) {
  return unsafeIdPart.test(value) ? value.replace(/[\s%]/g, encodeURIComponent) : value;
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/platform/scrollbar.js
function onScrollbar(point, box) {
  const { x, y } = point;
  const { borders } = box;
  const inBorders = x >= borders.left && x < box.width - borders.right && y >= borders.top && y < box.height - borders.bottom;
  const inPadding = x >= box.clientLeft && x < box.clientLeft + box.clientWidth && y >= box.clientTop && y < box.clientTop + box.clientHeight;
  return inBorders && !inPadding;
}
function pressedScrollbar(event, target) {
  if (!(target instanceof Element)) {
    return false;
  }
  const doc = target.ownerDocument;
  if (target === doc.documentElement) {
    return event.clientX >= target.clientWidth || event.clientY >= target.clientHeight;
  }
  if (target.clientWidth === 0 && target.clientHeight === 0) {
    return false;
  }
  const rect = target.getBoundingClientRect();
  const style = getComputedStyle(target);
  return onScrollbar(
    { x: event.clientX - rect.left, y: event.clientY - rect.top },
    {
      width: rect.width,
      height: rect.height,
      clientLeft: target.clientLeft,
      clientTop: target.clientTop,
      clientWidth: target.clientWidth,
      clientHeight: target.clientHeight,
      borders: {
        top: parseFloat(style.borderTopWidth) || 0,
        right: parseFloat(style.borderRightWidth) || 0,
        bottom: parseFloat(style.borderBottomWidth) || 0,
        left: parseFloat(style.borderLeftWidth) || 0
      }
    }
  );
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/platform/layers.js
var realm = globalThis[/* @__PURE__ */ Symbol.for("ui-sdk.layers@2")] ??= {
  stack: [],
  listening: /* @__PURE__ */ new Map()
};
function persistent() {
  return realm.persistent ??= /* @__PURE__ */ new Set();
}
function inPersistentLayer(target) {
  for (const el of persistent()) {
    if (composedContains(el, target)) {
      return true;
    }
  }
  return false;
}
function persistentLayers() {
  return [...persistent()].filter((el) => el.isConnected);
}
function layerCount() {
  return realm.pushed ?? 0;
}
function openedSince(order) {
  return active().some((layer) => (layer.order ?? 0) > order);
}
function active() {
  return realm.stack.filter((layer) => layer.active());
}
function activeLayers() {
  return active();
}
function lastEscape() {
  return realm.escapeAt ?? -Infinity;
}
function insideTree(layer, target, event) {
  return insideTreeAt(layer, composedHops(target), event);
}
function insideTreeAt(layer, hops, event) {
  if (hops.some((hop) => layer.contains(hop, event))) {
    return true;
  }
  return active().some(
    (other) => other.parent === layer && (hops.some((hop) => other.covers?.(hop)) || insideTreeAt(other, hops, event))
  );
}
function listen(doc, win) {
  let swallowClick = false;
  let touch;
  let pending;
  function plan(event, target, point) {
    const dismissed = [];
    let consume = false;
    if (inPersistentLayer(target)) {
      return { dismissed, consume };
    }
    for (const layer of [...realm.stack].reverse()) {
      if (layer.active()) {
        if (insideTree(layer, target, event)) {
          break;
        }
        if (layer.shield && consume) {
          break;
        }
        if (layer.modal !== false) {
          consume = true;
        }
        dismissed.push(layer);
        if (layer.shield) {
          break;
        }
      } else if (layer.exiting?.()) {
        if (insideTree(layer, target, event)) {
          break;
        }
        if (layer.modal === false) {
          continue;
        }
        if (layer.overBackdrop?.(point.x, point.y)) {
          consume = true;
        }
        break;
      }
    }
    return { dismissed, consume };
  }
  function dismiss(event, target, point) {
    const { dismissed, consume } = plan(event, target, point);
    for (const layer of dismissed) {
      layer.onOutsidePress?.(event);
    }
    return consume;
  }
  const offPointerDown = on(
    win,
    "pointerdown",
    (event) => {
      swallowClick = false;
      const target = event.composedPath()[0];
      if (event.pointerType === "touch") {
        touch = { x: event.clientX, y: event.clientY, target };
        return;
      }
      touch = void 0;
      pending = void 0;
      if (pressedScrollbar(event, target)) {
        return;
      }
      const point = { x: event.clientX, y: event.clientY };
      const { dismissed, consume } = plan(event, target, point);
      if (dismissed[0]?.outsidePress === "click") {
        if (event.button !== 0) {
          return;
        }
        pending = { layer: dismissed[0], target, point };
        if (consume) {
          event.preventDefault();
          swallowClick = true;
        }
        return;
      }
      if (consume) {
        event.preventDefault();
        swallowClick = true;
      }
      for (const layer of dismissed) {
        layer.onOutsidePress?.(event);
      }
    },
    { capture: true }
  );
  const offPointerUp = on(
    win,
    "pointerup",
    (event) => {
      const press2 = pending;
      pending = void 0;
      if (!press2 || !press2.layer.active()) {
        return;
      }
      if (insideTree(press2.layer, event.composedPath()[0], event)) {
        return;
      }
      dismiss(event, press2.target, press2.point);
    },
    { capture: true }
  );
  const offClick = on(
    win,
    "click",
    (event) => {
      if (swallowClick && event.detail) {
        swallowClick = false;
        event.preventDefault();
        event.stopPropagation();
        return;
      }
      swallowClick = false;
      if (!touch) {
        return;
      }
      const press2 = touch;
      touch = void 0;
      if (Math.hypot(event.clientX - press2.x, event.clientY - press2.y) > 10) {
        return;
      }
      if (dismiss(event, press2.target, { x: press2.x, y: press2.y })) {
        event.preventDefault();
        event.stopPropagation();
      }
    },
    { capture: true }
  );
  const offKey = on(doc, "keydown", (event) => escapeTop(doc, event));
  const offBlur = on(win, "blur", (event) => {
    for (const layer of active().reverse()) {
      layer.onBlur?.(event);
    }
  });
  return () => {
    offPointerDown();
    offPointerUp();
    offKey();
    offBlur();
    if (!swallowClick) {
      return offClick();
    }
    const off = () => (offClick(), offNext(), offSwallowed());
    const offNext = on(win, "pointerdown", off, { capture: true });
    const offSwallowed = on(win, "click", off, { capture: true });
  };
}
function layerContains(layer, target) {
  return insideTree(layer, target);
}
function findLayer(target) {
  const hops = composedHops(target);
  return active().reverse().find((layer) => hops.some((hop) => layer.contains(hop)));
}
function markClosed(target) {
  realm.closed = target;
  setTimeout(() => {
    if (realm.closed === target) {
      realm.closed = void 0;
    }
  });
}
function lastClosed() {
  return realm.closed;
}
function report() {
  if (!dev) {
    return;
  }
  emit({
    type: "layers",
    stack: realm.stack.map((layer) => ({
      component: layer.component ?? "popup",
      id: layer.id ?? "",
      modal: layer.modal,
      blocking: !!layer.blocking,
      el: layer.el
    }))
  });
}
function listenIn(doc) {
  const win = doc.defaultView;
  if (!win) {
    return () => {
    };
  }
  let entry = realm.listening.get(doc);
  if (!entry) {
    realm.listening.set(doc, entry = { layers: 0, stop: listen(doc, win) });
  }
  const current = entry;
  current.layers++;
  return () => {
    if (--current.layers > 0) {
      return;
    }
    realm.listening.delete(doc);
    current.stop();
  };
}
function documentOf(layer) {
  return layer.el?.ownerDocument ?? document;
}
function escapeTarget(doc) {
  return active().reverse().find(
    (layer) => documentOf(layer) === doc && layer.takesEscape?.() !== false
  );
}
function escapeTop(doc, event, from) {
  if (event.key !== "Escape" || event.defaultPrevented || isComposing(event)) {
    return;
  }
  const target = escapeTarget(doc);
  if (!target?.onEscape || from && target !== from) {
    return;
  }
  realm.escapeAt = performance.now();
  target.onEscape(event);
}
function escapesLayerAbove(order, doc = document) {
  const target = escapeTarget(doc);
  return !!target?.onEscape && (target.order ?? 0) > order;
}
function escapeLayer(layer, event) {
  escapeTop(documentOf(layer), event, layer);
}
function pushLayer(layer) {
  realm.pushed = (realm.pushed ?? 0) + 1;
  layer.order = realm.pushed;
  realm.stack.push(layer);
  const stopListening = listenIn(documentOf(layer));
  report();
  let popped = false;
  return () => {
    if (popped) {
      return;
    }
    popped = true;
    const index = realm.stack.indexOf(layer);
    if (index !== -1) {
      realm.stack.splice(index, 1);
    }
    stopListening();
    report();
  };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/popups/modal.js
var shared = globalThis[/* @__PURE__ */ Symbol.for("ui-sdk.modal@2")] ??= {
  holders: /* @__PURE__ */ new WeakMap(),
  thaw: /* @__PURE__ */ new WeakMap(),
  inert: /* @__PURE__ */ new WeakMap()
};
var watches = shared.watches ??= /* @__PURE__ */ new WeakMap();
function lockScroll(doc = document, modal) {
  const token = {};
  let tokens = shared.holders.get(doc);
  if (!tokens) {
    shared.holders.set(doc, tokens = /* @__PURE__ */ new Set());
  }
  if (!tokens.size) {
    shared.thaw.set(doc, freezeScroller(doc));
  }
  tokens.add(token);
  const unguard = modal && isIOS() ? guardTouch(modal) : void 0;
  return () => {
    if (!tokens.delete(token)) {
      return;
    }
    unguard?.();
    if (tokens.size) {
      return;
    }
    shared.thaw.get(doc)?.();
    shared.thaw.delete(doc);
  };
}
function scrollLockStyles({
  scrollbar,
  gutter,
  padding
}) {
  const styles = {
    overflow: "hidden",
    // Smooth scrolling would animate when the lock lifts.
    "scroll-behavior": "auto"
  };
  if (scrollbar > 0) {
    if (gutter) {
      styles["scrollbar-gutter"] = "stable";
    } else {
      styles["padding-right"] = `${padding + scrollbar}px`;
    }
  }
  return styles;
}
function freezeScroller(doc) {
  const { scroller, gutter, padding } = early.get(doc) ?? measureScroller(doc);
  const styles = scrollLockStyles({
    scrollbar: gutter,
    gutter: cssSupports("scrollbar-gutter", "stable"),
    padding
  });
  const restores = Object.entries(styles).map(
    ([name, value]) => setStyle(scroller, name, value)
  );
  if (gutter > 0) {
    restores.push(
      setStyle(doc.documentElement, "--scrollbar-width", `${gutter}px`)
    );
  }
  return () => restores.forEach((restore) => restore());
}
var early = /* @__PURE__ */ new WeakMap();
function measureScroller(doc) {
  const view = doc.defaultView ?? window;
  const scroller = documentScroller(doc, view);
  const computed = view.getComputedStyle(scroller);
  return {
    scroller,
    gutter: gutterWidth(scroller, doc, view, computed),
    padding: parseFloat(computed.paddingRight) || 0
  };
}
function documentScroller(doc, view) {
  const { body, documentElement: root } = doc;
  if (!body || view.getComputedStyle(root).overflowY === "visible") {
    return root;
  }
  return /auto|scroll/.test(view.getComputedStyle(body).overflowY) ? body : root;
}
function gutterWidth(scroller, doc, view, computed) {
  if (scroller === doc.documentElement) {
    return view.innerWidth - scroller.clientWidth;
  }
  const borders = (parseFloat(computed.borderLeftWidth) || 0) + (parseFloat(computed.borderRightWidth) || 0);
  return scroller.offsetWidth - scroller.clientWidth - borders;
}
function canScroll(el, view) {
  const style = view.getComputedStyle(el);
  const vertical = /auto|scroll/.test(style.overflowY) && el.scrollHeight > el.clientHeight;
  const horizontal = /auto|scroll/.test(style.overflowX) && el.scrollWidth > el.clientWidth;
  return vertical || horizontal;
}
function insideScroller(el, view) {
  const { body, documentElement } = el.ownerDocument;
  for (let node = el; node && node !== body && node !== documentElement; node = node.parentElement ?? (node.parentNode instanceof ShadowRoot ? node.parentNode.host : null)) {
    if (canScroll(node, view)) {
      return true;
    }
  }
  return false;
}
function touchOwner(start) {
  if (start.fingers > 1 || start.zoomed) {
    return "browser";
  }
  if (start.scroller || start.slider || start.selecting) {
    return "element";
  }
  return "page";
}
var guardRule = "@layer ui-sdk { [data-scroll-guard], [data-scroll-guard] * { overscroll-behavior: contain } }";
var tapSlop = 8;
function guardTouch(modal) {
  const doc = modal.ownerDocument;
  const view = doc.defaultView ?? window;
  writeStyle(doc, "ui-sdk-scroll-guard", guardRule);
  const marked = !modal.hasAttribute("data-scroll-guard");
  if (marked) {
    modal.setAttribute("data-scroll-guard", "");
  }
  let owner = "browser";
  let start = { x: 0, y: 0 };
  let stopped = false;
  let tap = true;
  const offStart = on(
    doc,
    "touchstart",
    (event) => {
      const [first] = event.composedPath();
      const target = first instanceof Element ? first : null;
      const touch = event.touches[0];
      start = { x: touch?.clientX ?? 0, y: touch?.clientY ?? 0 };
      stopped = false;
      tap = true;
      owner = touchOwner({
        fingers: event.touches.length,
        zoomed: (view.visualViewport?.scale ?? 1) !== 1,
        scroller: !!target && insideScroller(target, view),
        slider: !!target?.closest('input[type="range"]'),
        selecting: doc.getSelection()?.type === "Range"
      });
    },
    { capture: true, passive: true }
  );
  const offMove = on(
    doc,
    "touchmove",
    (event) => {
      const touch = event.touches[0];
      if (!touch || Math.hypot(touch.clientX - start.x, touch.clientY - start.y) > tapSlop) {
        tap = false;
      }
      if (owner === "page" && event.cancelable) {
        event.preventDefault();
        stopped = true;
      }
    },
    { passive: false }
  );
  const offEnd = on(
    doc,
    "touchend",
    (event) => {
      const [target] = event.composedPath();
      if (event.defaultPrevented || !stopped || !tap || !event.cancelable || !(target instanceof view.Element)) {
        return;
      }
      event.preventDefault();
      target.closest("input, textarea, select, [contenteditable]")?.focus();
      if (target instanceof view.HTMLElement) {
        target.click();
      } else {
        target.dispatchEvent(
          new view.MouseEvent("click", {
            bubbles: true,
            cancelable: true,
            composed: true
          })
        );
      }
    },
    { passive: false }
  );
  return () => {
    offStart();
    offMove();
    offEnd();
    if (marked) {
      modal.removeAttribute("data-scroll-guard");
    }
  };
}
var liveRegions = [
  '[aria-live]:not([data-slot="carousel-content"]):not([data-slot="calendar-heading"])',
  '[role="status"]',
  '[role="alert"]',
  '[role="log"]',
  "output"
].map((selector) => `${selector}:not([aria-live="off"])`).join(",");
function parentOf(node) {
  const parent = node.parentNode;
  return parent instanceof ShadowRoot ? parent.host : parent;
}
function applyInert(keep2) {
  const doc = keep2[0]?.ownerDocument ?? document;
  const all = [
    ...keep2,
    ...Array.from(doc.querySelectorAll(liveRegions)),
    ...persistentLayers()
  ];
  const targets = all.filter(
    (el) => !all.some((other) => other !== el && other.contains(el))
  );
  const keepSet = /* @__PURE__ */ new Set();
  for (const el of targets) {
    for (let node = el; node; node = parentOf(node)) {
      keepSet.add(node);
    }
  }
  const changed2 = [];
  for (const el of targets) {
    for (let node = el; node && node !== doc.body; node = parentOf(node)) {
      for (const sibling of Array.from(
        node.parentNode?.children ?? []
      )) {
        if (keepSet.has(sibling) || !(sibling instanceof HTMLElement)) {
          continue;
        }
        const count2 = shared.inert.get(sibling) ?? (sibling.inert ? Infinity : 0);
        if (count2 === Infinity) {
          continue;
        }
        if (count2 === 0) {
          watches.get(sibling)?.();
          watches.delete(sibling);
          sibling.inert = true;
        }
        if (!watches.has(sibling)) {
          watchInert(sibling);
        }
        shared.inert.set(sibling, count2 + 1);
        changed2.push(sibling);
      }
    }
  }
  const release2 = () => {
    for (const el of changed2) {
      const count2 = shared.inert.get(el);
      if (count2 === void 0) {
        continue;
      }
      if (count2 <= 1) {
        const wrote = watches.get(el)?.();
        watches.delete(el);
        el.inert = !!wrote;
        shared.inert.delete(el);
      } else {
        shared.inert.set(el, count2 - 1);
      }
    }
  };
  return Object.assign(release2, { changed: changed2 });
}
function watchInert(el) {
  const Observer = el.ownerDocument.defaultView?.MutationObserver;
  if (!Observer) {
    return;
  }
  let wrote = false;
  let removed = false;
  const note = (records) => {
    wrote ||= records.length > 0;
    removed ||= records.some((record) => record.oldValue === null);
  };
  const observer = new Observer(note);
  observer.observe(el, { attributeFilter: ["inert"], attributeOldValue: true });
  watches.set(el, () => {
    note(observer.takeRecords());
    observer.disconnect();
    return wrote && !removed && el.hasAttribute("inert");
  });
}
function inertOutside(keep2) {
  let current = keep2;
  let release2 = applyInert(current);
  let done = false;
  const Observer = keep2[0]?.ownerDocument.defaultView?.MutationObserver;
  const outside = (node) => node.isConnected && !current.some((kept) => kept.contains(node));
  const moves2 = Observer && new Observer((records) => {
    const movedIn = records.some((record) => record.addedNodes.length) && release2.changed.some((el) => current.some((kept) => kept.contains(el)));
    const movedOut = records.some(
      (record) => [...record.removedNodes].some(outside)
    );
    if (movedIn || movedOut) {
      swap(current);
    }
  });
  const observeKept = () => {
    moves2?.disconnect();
    for (const el of current) {
      moves2?.observe(el, { childList: true, subtree: true });
    }
  };
  const swap = (next) => {
    const previous = release2;
    current = next;
    release2 = applyInert(next);
    previous();
    observeKept();
  };
  observeKept();
  return Object.assign(
    () => {
      if (done) {
        return;
      }
      done = true;
      moves2?.disconnect();
      release2();
    },
    {
      keep(el) {
        if (done) {
          return () => {
          };
        }
        swap([...current, el]);
        return () => {
          if (!done) {
            swap(current.filter((node) => node !== el));
          }
        };
      }
    }
  );
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/modality.js
var modality = "pointer";
var installed = false;
var scheduled = false;
var restoring = false;
var moving = false;
var windowLeft = false;
var lastPointer = "mouse";
var pointerPressed = false;
var forgetPointerPress = () => pointerPressed = false;
var cameFrom = /* @__PURE__ */ new WeakMap();
var keyTarget = null;
var forgetKeyTarget = () => keyTarget = null;
function noteKey(event) {
  if (event.key !== "Enter" && event.key !== " ") {
    return;
  }
  keyTarget = event.target;
  setTimeout(forgetKeyTarget);
}
function noteKeydown(event) {
  noteKey(event);
  windowLeft = false;
  const modifierOnly = event.metaKey || event.ctrlKey || event.altKey || /^(Meta|Control|Alt|Shift)$/.test(event.key);
  if (event.key === "Tab" || !modifierOnly) {
    modality = "keyboard";
  }
}
function notePress(event) {
  modality = "pointer";
  windowLeft = false;
  if (!("pointerType" in event)) {
    if (!pointerPressed) {
      lastPointer = "touch";
    }
    return;
  }
  pointerPressed = true;
  setTimeout(forgetPointerPress);
  const type = event.pointerType;
  lastPointer = isSyntheticPointer(event) ? "virtual" : type === "touch" || type === "pen" ? type : "mouse";
}
function noteFocus(event) {
  const from = event.relatedTarget;
  if (from) {
    cameFrom.set(event.composedPath()[0], new WeakRef(from));
  }
}
function focusedBefore(el, inside) {
  const seen = /* @__PURE__ */ new Set();
  let from = el;
  while (from && inside(from) && !seen.has(from)) {
    seen.add(from);
    from = cameFrom.get(from)?.deref();
  }
  return from && !inside(from) ? from : void 0;
}
function install() {
  if (installed || typeof document === "undefined") {
    return;
  }
  installed = true;
  document.addEventListener("keydown", noteKeydown, true);
  document.addEventListener("keyup", noteKey, true);
  document.addEventListener("pointerdown", notePress, true);
  document.addEventListener("focusin", noteFocus, true);
  document.addEventListener("touchstart", notePress, {
    capture: true,
    passive: true
  });
  window.addEventListener("blur", (event) => {
    if (event.target === window) {
      windowLeft = true;
    }
  });
}
function trackInput() {
  if (installed || scheduled) {
    return;
  }
  scheduled = true;
  queueMicrotask(install);
}
function isSyntheticPointer(event) {
  if (event.type === "pointermove") {
    return false;
  }
  if (event.width === 0 && event.height === 0 && event.pressure === 0) {
    return true;
  }
  return event.pointerType === "mouse" && event.width === 1 && event.height === 1 && event.pressure === 0 && event.detail === 0;
}
function clickSource(event) {
  if (event.detail > 0) {
    return lastPointer;
  }
  const fromKey = !!keyTarget && keyTarget.contains(event.target);
  return fromKey ? "keyboard" : "virtual";
}
function isKeyboardContextMenu(event) {
  const { pointerType } = event;
  return event.type === "contextmenu" && event.button !== 2 && !event.ctrlKey && pointerType !== "touch" && pointerType !== "pen";
}
var currentSource = () => modality === "keyboard" ? "keyboard" : lastPointer;
function sourceOf(event) {
  install();
  if (!event) {
    return currentSource();
  }
  if (!trusted(event)) {
    return "programmatic";
  }
  if (event.type.startsWith("key") || isKeyboardContextMenu(event)) {
    return "keyboard";
  }
  if (event.type.startsWith("touch")) {
    return "touch";
  }
  if (event.type === "click") {
    return clickSource(event);
  }
  const pointerType = event.pointerType;
  if (pointerType === "mouse" || pointerType === "touch" || pointerType === "pen") {
    return isSyntheticPointer(event) ? "virtual" : pointerType;
  }
  if ("button" in event) {
    return lastPointer;
  }
  return currentSource();
}
function restoreFocus(el) {
  install();
  restoring = true;
  try {
    el.focus({ preventScroll: true });
  } finally {
    restoring = false;
  }
}
function moveFocus(el) {
  install();
  moving = true;
  try {
    el.focus({ preventScroll: true });
  } finally {
    moving = false;
  }
}
var modalityOf = (opener) => /^(pointer|touch|hover|mouse|pen)$/.test(opener) ? "pointer" : "keyboard";
function trackModality(el, initial, keys) {
  let current = initial;
  let last;
  const write = (next) => {
    current = next;
    if (el.getAttribute("data-modality") !== next) {
      el.setAttribute("data-modality", next);
    }
  };
  write(initial);
  const onKey = (event) => {
    const { metaKey, ctrlKey, key } = event;
    if (metaKey || ctrlKey || /^(Meta|Control|Alt|Shift)$/.test(key)) {
      return;
    }
    const path = event.composedPath();
    if (path.includes(el) || keys?.().some((own) => own && path.includes(own))) {
      write("keyboard");
    }
  };
  const onDown = (event) => {
    if (sourceOf(event) !== "virtual") {
      write("pointer");
    }
  };
  const onMove = (event) => {
    const point = { x: event.clientX, y: event.clientY };
    const moved = last && Math.hypot(point.x - last.x, point.y - last.y) > 2;
    last = point;
    if (moved && current !== "pointer") {
      write("pointer");
    }
  };
  const roots2 = keys ? /* @__PURE__ */ new Set([el.getRootNode(), el.ownerDocument]) : [el];
  roots2.forEach((root) => root.addEventListener("keydown", onKey, true));
  el.addEventListener("pointerdown", onDown, true);
  el.addEventListener("pointermove", onMove, true);
  return () => {
    roots2.forEach((root) => root.removeEventListener("keydown", onKey, true));
    el.removeEventListener("pointerdown", onDown, true);
    el.removeEventListener("pointermove", onMove, true);
    el.removeAttribute("data-modality");
  };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/order.js
var following = 4;
var isAfter = (node, later2) => !!(node.compareDocumentPosition(later2) & following);
var documentOrder = (a, b) => isAfter(a, b) ? -1 : 1;
var walkFrom = 16;
var walkPerEntry = 32;
function inDocumentOrder(entries) {
  const count2 = entries.length;
  if (count2 <= 1) {
    return entries;
  }
  const firstParent = entries[0].el.parentNode;
  if (firstParent) {
    let sameParent = true;
    let contiguous = true;
    for (let index = 1; index < count2; index++) {
      const el = entries[index].el;
      if (el.parentNode !== firstParent) {
        sameParent = false;
        break;
      }
      if (contiguous && entries[index - 1].el.nextElementSibling !== el) {
        contiguous = false;
      }
    }
    if (sameParent) {
      if (contiguous) {
        return entries;
      }
      if ("firstElementChild" in firstParent) {
        const byElement = /* @__PURE__ */ new Map();
        for (let index = 0; index < count2; index++) {
          byElement.set(entries[index].el, entries[index]);
        }
        const sorted = [];
        let budget = count2 * walkPerEntry;
        for (let child = firstParent.firstElementChild; child && budget--; child = child.nextElementSibling) {
          const entry = byElement.get(child);
          if (entry && sorted.push(entry) === count2) {
            return sorted;
          }
        }
      }
    }
  }
  let container = count2 < walkFrom ? null : firstParent;
  while (container) {
    let containsAll = true;
    for (let index = 0; index < count2; index++) {
      if (!container.contains(entries[index].el)) {
        containsAll = false;
        break;
      }
    }
    if (containsAll) {
      break;
    }
    container = container.parentNode;
  }
  if (container) {
    const byElement = /* @__PURE__ */ new Map();
    for (let index = 0; index < count2; index++) {
      byElement.set(entries[index].el, entries[index]);
    }
    const sorted = [];
    const walker = entries[0].el.ownerDocument.createTreeWalker(container, 1);
    let budget = count2 * walkPerEntry;
    for (let node = container; node && budget--; node = walker.nextNode()) {
      const entry = byElement.get(node);
      if (entry && sorted.push(entry) === count2) {
        return sorted;
      }
    }
  }
  return entries.sort((a, b) => documentOrder(a.el, b.el));
}
function createOrder() {
  const entries = /* @__PURE__ */ new Map();
  let order;
  let joined = [];
  let left = false;
  let moves2;
  const watched = /* @__PURE__ */ new Set();
  const current = (entry) => entries.get(entry.key) === entry;
  function watch(added, list) {
    moves2 ??= new MutationObserver(() => order = void 0);
    const last = list[list.length - 1]?.el;
    for (const { el } of added) {
      for (let node = el.parentNode; node && !watched.has(node); node = node.parentNode) {
        watched.add(node);
        moves2.observe(node, { childList: true });
        if (node.contains(last)) {
          break;
        }
      }
    }
  }
  function sorted() {
    const connected = [];
    for (const entry of entries.values()) {
      if (entry.el.isConnected) {
        connected.push(entry);
      }
    }
    const list = inDocumentOrder(connected);
    if (list.length < entries.size) {
      return list;
    }
    if (typeof MutationObserver !== "undefined") {
      moves2?.disconnect();
      watched.clear();
      watch(list, list);
    }
    return order = list;
  }
  function updated(kept) {
    const added = joined.filter(current);
    if (added.some((entry) => !entry.el.isConnected)) {
      return;
    }
    const list = kept.filter(current);
    if (added.length * Math.log2(list.length + 2) > list.length) {
      return;
    }
    for (const entry of added) {
      let low = 0;
      let high = list.length;
      while (low < high) {
        const middle = low + high >> 1;
        if (isAfter(list[middle].el, entry.el)) {
          low = middle + 1;
        } else {
          high = middle;
        }
      }
      list.splice(low, 0, entry);
    }
    if (moves2) {
      watch(added, list);
    }
    return list;
  }
  return {
    /** The entries in the page, in document order. Shared until one is added, removed or moved. */
    list() {
      if (moves2?.takeRecords().length) {
        order = void 0;
      }
      if (order && (joined.length || left)) {
        order = updated(order);
      }
      joined = [];
      left = false;
      return order ?? sorted();
    },
    /** Adds an entry, or replaces the one with its key. Returns its removal. */
    add(entry) {
      if (order && entries.has(entry.key)) {
        left = true;
      }
      entries.set(entry.key, entry);
      if (order) {
        joined.push(entry);
      }
      return () => {
        if (!current(entry)) {
          return;
        }
        entries.delete(entry.key);
        left = true;
        if (!entries.size) {
          moves2?.disconnect();
          watched.clear();
          order = void 0;
        }
      };
    },
    get: (key) => entries.get(key),
    size: () => entries.size
  };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/popups/popup-behavior.js
var plain = {
  tab: "close",
  blur: "always",
  outsidePress: "pointerdown",
  shield: false,
  keepTrigger: true,
  focusOnMount: false,
  dismissOnFocusLoss: true,
  closeWatcher: false,
  blocking: false,
  movesFocus: true
};
var trapOrFlow = (modal) => modal.trapFocus ? "trap" : "flow";
var popupPresets = {
  // Tab closes it, like a native menu, and so does the window losing focus.
  menu: { ...plain, closeWatcher: true },
  // Like a native select: Tab closes it and focus moves on from the trigger.
  select: { ...plain, closeWatcher: true },
  // Focus stays in the input while the list is open, so Tab is the browser's.
  // The combobox closes the list itself when focus leaves its input.
  combobox: { ...plain, tab: "native", closeWatcher: true },
  // Part of the page's Tab order unless modal, and it stays open while you
  // switch windows, so work in it can continue.
  popover: { ...plain, tab: trapOrFlow, blur: "iframe", closeWatcher: true },
  // Waits for the user whatever has focus. A modal one shields the layers
  // beneath, holds focus from the start, keeps its trigger inert, pauses the
  // page's shortcuts and closes on Android's back. Outside presses count once
  // released, so a text selection dragged out of a field doesn't close it.
  dialog: {
    ...plain,
    tab: trapOrFlow,
    blur: "never",
    outsidePress: "click",
    shield: true,
    keepTrigger: false,
    focusOnMount: true,
    dismissOnFocusLoss: false,
    closeWatcher: true,
    blocking: (modal) => modal.inertAndLock
  },
  // Never takes focus and has nothing to Tab to, so the browser moves focus
  // past it. Escape and an outside press close it, and so does leaving the window.
  tooltip: { ...plain, tab: "native", movesFocus: false },
  // Part of the page's Tab order after its trigger, like a non-modal popover,
  // and focus leaving closes it. It's a passing preview, so leaving the window does too.
  hoverCard: { ...plain, tab: "flow" },
  // Site navigation: Tab flows from a trigger into its panel and on to the
  // next item, focus leaving the navigation closes it, and switching windows
  // leaves it as it was.
  navigationMenu: { ...plain, tab: "flow", blur: "never" }
};
function resolveBehavior(preset, overrides) {
  const behavior = { ...popupPresets[preset] };
  for (const key of Object.keys(plain)) {
    const value = overrides[key];
    if (value !== void 0) {
      Object.assign(behavior, { [key]: value });
    }
  }
  return behavior;
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/popups/popup-elements.js
var registry = () => globalThis[/* @__PURE__ */ Symbol.for("ui-sdk.popup-elements@1")] ??= /* @__PURE__ */ new WeakMap();
function registerPopupElement(el) {
  const elements2 = registry();
  elements2.set(el, (elements2.get(el) ?? 0) + 1);
  let done = false;
  return () => {
    if (done) {
      return;
    }
    done = true;
    const count2 = (elements2.get(el) ?? 1) - 1;
    if (count2 > 0) {
      elements2.set(el, count2);
    } else {
      elements2.delete(el);
    }
  };
}
function inPopupElement(target) {
  const elements2 = registry();
  for (let node = target; node; node = node.parentNode ?? node.host ?? null) {
    if (elements2.has(node)) {
      return true;
    }
  }
  return false;
}
function ownsEvent(el, event, same = `[data-slot="${el.getAttribute("data-slot")}"]`) {
  return event.target.closest(same) === el;
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/focus/tabbable.js
var candidates = [
  "a[href]",
  "area[href]",
  "button",
  "input:not([type='hidden'])",
  "select",
  "textarea",
  "iframe",
  "summary",
  "audio[controls]",
  "video[controls]",
  "[contenteditable]:not([contenteditable='false'])",
  "[tabindex]"
].join(",");
function isTabbable(el) {
  if (!(el instanceof HTMLElement) || el.tabIndex < 0) {
    return false;
  }
  if (el.matches(":disabled") || el.closest("[inert]")) {
    return false;
  }
  const group = el.checked ? [] : radioGroup(el);
  if (group.some((radio) => radio.checked && isTabbable(radio))) {
    return false;
  }
  if (typeof el.checkVisibility === "function") {
    return el.checkVisibility({ visibilityProperty: true });
  }
  return el.getClientRects().length > 0 && getComputedStyle(el).visibility !== "hidden";
}
function radioGroup(el) {
  if (!(el instanceof HTMLInputElement) || el.type !== "radio" || !el.name) {
    return [];
  }
  const scope = el.form ? Array.from(el.form.elements) : Array.from(
    el.getRootNode().querySelectorAll(
      `input[name="${CSS.escape(el.name)}"]`
    )
  );
  return scope.filter(
    (radio) => radio instanceof HTMLInputElement && radio.type === "radio" && radio.name === el.name && radio.form === el.form
  );
}
function tabbables(root) {
  return Array.from(root.querySelectorAll(candidates)).filter(isTabbable);
}
function composedTabbables(root) {
  const ordered2 = (scope) => [
    ...scope.filter((entry) => entry.index > 0).sort((a, b) => a.index - b.index),
    ...scope.filter((entry) => entry.index <= 0)
  ].flatMap((entry) => entry.stops);
  const walk = (nodes, scope) => {
    for (const el of nodes) {
      const index = el.hasAttribute("tabindex") ? el.tabIndex : 0;
      if (el.hasAttribute("inert") || el.shadowRoot && index < 0) {
        continue;
      }
      const stops2 = el.matches(candidates) && !el.shadowRoot?.delegatesFocus && isTabbable(el) ? [el] : [];
      const slotted = el instanceof HTMLSlotElement ? el.assignedElements() : [];
      if (el.shadowRoot || slotted.length) {
        const inner = [];
        walk(el.shadowRoot?.children ?? slotted, inner);
        scope.push({ index, stops: [...stops2, ...ordered2(inner)] });
      } else {
        scope.push({ index, stops: stops2 });
        walk(el.children, scope);
      }
    }
  };
  const top = [];
  walk(root.children, top);
  return top.flatMap((entry) => entry.stops);
}
function positiveTabStops(stops2, root) {
  const slotted = (el) => {
    for (let node = el; node && node !== root; node = node.parentElement) {
      if (node.assignedSlot) {
        return true;
      }
    }
    return false;
  };
  return stops2.filter((el) => el.tabIndex > 0 && !slotted(el)).sort((a, b) => a.tabIndex - b.tabIndex);
}
function nextTabbable(node, skip) {
  const doc = node.ownerDocument ?? document;
  return tabbables(doc.body).find(
    (el) => !el.contains(node) && !skip?.contains(el) && isAfter(node, el)
  );
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/popups/frame-guards.js
var hidden = "position:fixed;width:1px;height:1px;opacity:0;pointer-events:none;outline:none";
function guardFrames(popup, trapping) {
  const doc = popup.ownerDocument;
  let frame;
  let guards = [];
  const remove = () => {
    guards.forEach((guard2) => guard2.remove());
    guards = [];
    frame = void 0;
  };
  const guard = () => {
    const el = doc.createElement("span");
    el.tabIndex = 0;
    el.setAttribute("aria-hidden", "true");
    el.style.cssText = hidden;
    return el;
  };
  const watch = () => {
    const active2 = doc.activeElement;
    if (guards.length || !trapping() || !(active2 instanceof HTMLIFrameElement) || !popup.contains(active2)) {
      return;
    }
    frame = active2;
    guards = [guard(), guard()];
    active2.before(guards[0]);
    active2.after(guards[1]);
  };
  const later2 = () => {
    watch();
    setTimeout(watch);
  };
  const offBlur = on(doc.defaultView ?? window, "blur", later2);
  const offFocusOut = on(doc, "focusout", later2);
  const offFocus = on(doc, "focusin", (event) => {
    const side = guards.indexOf(event.target);
    const from = frame;
    remove();
    if (side < 0 || !from) {
      return;
    }
    const stops2 = tabbables(popup);
    const step = side === 0 ? -1 : 1;
    const next = stops2.at((stops2.indexOf(from) + step) % stops2.length);
    (next ?? popup).focus({ preventScroll: true });
  });
  return () => {
    offBlur();
    offFocusOut();
    offFocus();
    remove();
  };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/focus/keep-focus.js
var focusLost = (active2) => active2 === active2.ownerDocument.body || !active2.isConnected || active2.matches(":disabled") || composedClosest(active2, "[inert]") !== null || active2.checkVisibility?.({ visibilityProperty: true }) === false;

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/popups/popup.js
function modalTriple(modal) {
  return {
    consumeOutsidePress: modal === true || modal === "pointer",
    trapFocus: modal === true || modal === "trap-focus",
    inertAndLock: modal === true
  };
}
var openerBySource = {
  mouse: "pointer",
  pen: "pointer",
  touch: "touch",
  keyboard: "keyboard",
  virtual: "keyboard",
  programmatic: "imperative",
  agent: "imperative"
};
var openerOf = (event) => event ? openerBySource[sourceOf(event)] : "imperative";
var looking = /* @__PURE__ */ new Set();
function initialFocusPlan(opener) {
  if (opener === "initial" || opener === "hover") {
    return "none";
  }
  if (opener === "touch") {
    return "popup";
  }
  return "auto";
}
function outsidePressFocus(press2) {
  if (press2.focusable && !press2.consumed) {
    return false;
  }
  return press2.type === "pointerdown" ? "later" : true;
}
var selectableTypes = /* @__PURE__ */ new Set([
  "text",
  "search",
  "url",
  "tel",
  "email",
  "password"
]);
function selectFilled(el) {
  if (el.localName === "input" && selectableTypes.has(el.type) && el.value && el.getAttribute("aria-expanded") !== "true") {
    ;
    el.select();
  }
}
function firstUsable(candidates2, usable2) {
  for (const candidate of candidates2) {
    const value = candidate();
    if (value && usable2(value)) {
      return value;
    }
  }
}
function createPopupController() {
  return createController();
}
function deriveOpen(context, keys, derive) {
  deriveFromOptions(
    context,
    keys,
    (synced, state) => "open" in synced && synced.open !== state.open ? derive(!!synced.open, state) : void 0
  );
}
function popupTriggerAttrs(state, id, haspopup, key = "", first) {
  const active2 = state.trigger == null || state.trigger === key;
  const open = state.open && active2;
  const named2 = (state.trigger ?? first ?? key) === key;
  return {
    id: named2 ? `${id}-trigger` : void 0,
    "aria-haspopup": haspopup,
    "aria-expanded": String(open),
    "aria-controls": active2 && state.mounted ? `${id}-content` : void 0,
    ...openAttrs(open)
  };
}
function popupShownAttrs(state) {
  return {
    hidden: state.mounted ? void 0 : "",
    ...openAttrs(state.open),
    ...exitAttrs(!state.open && state.mounted)
  };
}
function popupContentAttrs(state, id) {
  return {
    id: `${id}-content`,
    tabindex: "-1",
    ...popupShownAttrs(state)
  };
}
var focusableSelector = "a[href],button,input,select,textarea,summary,[tabindex],[contenteditable]";
function resolveTarget(target, root) {
  if (typeof target === "function") {
    return target() ?? void 0;
  }
  if (typeof target === "string") {
    return root.querySelector(target) ?? void 0;
  }
  return target;
}
function usable(el) {
  return el.isConnected && !composedClosest(el, "[inert]");
}
function readCaret(selection) {
  const range = selection.getRangeAt(0).cloneRange();
  const backward = !range.collapsed && selection.anchorNode === range.endContainer && selection.anchorOffset === range.endOffset;
  return { range, backward };
}
function focusIsLost() {
  const active2 = activeElement();
  return !active2 || focusLost(active2);
}
function outsideBox(point, rect) {
  return point.x < rect.left || point.x > rect.right || point.y < rect.top || point.y > rect.bottom;
}
function focusedFrom(el) {
  return el.getRootNode().activeElement;
}
var answering;
function watchClose(close) {
  const Watcher = globalThis.CloseWatcher;
  if (!Watcher || !/Android/.test(navigator.userAgent)) {
    return;
  }
  let watcher;
  let stopped = false;
  const watch = () => {
    if (stopped) {
      return;
    }
    try {
      watcher = new Watcher();
    } catch {
      return;
    }
    let answered = false;
    watcher.addEventListener("cancel", (event) => {
      const first = !answering;
      if (first) {
        const rewatch = answering = [];
        setTimeout(() => {
          answering = void 0;
          for (const watch2 of rewatch.reverse()) {
            watch2();
          }
        });
      }
      if (first && performance.now() - lastEscape() >= 100) {
        answered = true;
        if (close(event)) {
          event.preventDefault();
        }
      } else {
        event.preventDefault();
      }
    });
    watcher.addEventListener("close", () => {
      if (!answered) {
        answering?.push(watch);
      }
    });
  };
  watch();
  return () => {
    stopped = true;
    watcher?.destroy();
  };
}
var claimedFocus = /* @__PURE__ */ new WeakSet();
var layerParts = /* @__PURE__ */ new WeakMap();
var layerHosts = /* @__PURE__ */ new WeakMap();
var freezing = /* @__PURE__ */ new WeakSet();
var showsAgain = /* @__PURE__ */ new WeakMap();
function above(layer, modal) {
  for (let up = layer; up; up = up.parent) {
    if (up === modal || freezing.has(up) && (up.order ?? 0) > (modal.order ?? 0)) {
      return true;
    }
  }
  return false;
}
function createPopupLayer(options) {
  const behavior = resolveBehavior(options.preset, options);
  const tabMode = () => typeof behavior.tab === "function" ? behavior.tab(options.modal()) : behavior.tab;
  const { store } = options;
  let bound;
  let shown;
  let layer;
  let closedByPress = false;
  let stopExit;
  let releaseInert;
  let releaseWatcher;
  let opener = store.get().open ? "initial" : "imperative";
  let focusPending = behavior.focusOnMount && store.get().open;
  let enterPending = false;
  let openedOnPress = false;
  let openedByKey = false;
  let returnMode = true;
  let quiet2 = false;
  let before;
  let scrolled;
  let watching2;
  let tabbing = false;
  let caret;
  let openedWithoutTrigger = store.get().open;
  let upstream = () => void 0;
  let path = [];
  const returnTrigger = options.returnTrigger ?? options.trigger;
  let place2;
  let checkPlacement;
  let remodal;
  let observer;
  const complete = (open, closed) => options.onOpenChangeComplete?.(open, closed);
  const mountedAs = (open) => open || !!shown?.el && isBrowser;
  deriveOpen(
    { store },
    ["mounted"],
    (open) => mountedAs(open) === open ? { mounted: open } : void 0
  );
  function focusOutside(el) {
    const active2 = activeElement();
    if (!active2 || active2 === active2.ownerDocument.body) {
      return;
    }
    return el ? focusedBefore(active2, (node) => composedContains(el, node)) : active2;
  }
  function openedFrom(focused) {
    before = focused;
    const selection = focused?.isContentEditable ? focused.ownerDocument.getSelection() : null;
    caret = selection?.rangeCount && focused.contains(selection.anchorNode) ? readCaret(selection) : void 0;
    const openerLayer = before && findLayer(before);
    const openerTarget = openerLayer ? void 0 : lastClosed();
    upstream = openerLayer?.returnTarget ?? (() => openerTarget);
  }
  function recordScroll() {
    stopWatching();
    scrolled = void 0;
    if (!isBrowser || bound || !behavior.movesFocus) {
      return;
    }
    const positions = /* @__PURE__ */ new Map();
    const record = (from) => {
      let at = from;
      while (at && !positions.has(at)) {
        positions.set(at, [at.scrollTop, at.scrollLeft]);
        at = at.parentElement ?? at.getRootNode().host;
      }
    };
    record(options.trigger() ?? document.scrollingElement);
    const watch = (container) => record(
      container instanceof Element ? container : container.host
    );
    watching2 = { watch, stop: watchPortals(watch) };
    scrolled = positions;
  }
  function stopWatching() {
    watching2?.stop();
    watching2 = void 0;
  }
  let wasOpen = store.get().open;
  store.subscribe(() => {
    const { open } = store.get();
    if (open === wasOpen) {
      return;
    }
    wasOpen = open;
    if (open) {
      observer?.(true);
      options.onOpenChange?.(true);
      stopExit?.();
      stopExit = void 0;
      if (shown) {
        for (const part of [shown.el, shown.backdrop]) {
          if (part) {
            writeOpen(part, true);
          }
        }
      }
      const from2 = options.trigger();
      quiet2 = opener === "imperative" && !!from2 && looking.has(from2);
      focusPending = !quiet2;
      enterPending = true;
      returnMode = true;
      openedFrom(isBrowser ? focusOutside(bound?.el) : void 0);
      recordScroll();
      const trigger2 = returnTrigger();
      openedWithoutTrigger = opener === "imperative" || openedByKey && !!before && !findLayer(before) && !lastClosed() && !(trigger2 && composedContains(trigger2, before));
      const exiting2 = !!shown;
      store.set({ mounted: true });
      if (bound) {
        if (exiting2) {
          hide();
        }
        show();
      } else if (!isBrowser) {
        enterPending = false;
        complete(true);
      }
      return;
    }
    stopWatching();
    const mode = behavior.movesFocus && !quiet2 && returnMode;
    returnMode = true;
    focusPending = false;
    enterPending = false;
    opener = "imperative";
    openedByKey = false;
    const closed = observer?.(false);
    closedByPress = closed?.reason === "outside-press";
    const el = shown?.el;
    if (layer) {
      markClosed(returnTarget());
    }
    const from = upstream;
    const range = caret;
    caret = void 0;
    if (!el || !isBrowser) {
      options.onOpenChange?.(false, closed);
      store.set({ mounted: false });
      complete(false, closed);
      return;
    }
    const active2 = activeElement();
    const trigger = options.trigger();
    const hadFocus = !active2 || active2 === el.ownerDocument.body || composedContains(el, active2) || !!layer && layerContains(layer, active2) && !(trigger && composedContains(trigger, active2));
    options.onOpenChange?.(false, closed);
    bound?.config.onClose?.();
    const order = layerCount();
    const setting = options.finalFocus?.() ?? "trigger";
    const exiting = [el, ...shown?.backdrop ? [shown.backdrop] : []];
    exiting.forEach((target) => writeOpen(target, false));
    let ended = false;
    const stop = animateOutTogether(exiting, () => {
      ended = true;
      stopExit = void 0;
      store.set({ mounted: false });
      hide();
      complete(false, closed);
    });
    if (!ended) {
      stopExit = stop;
    }
    releaseInert?.();
    releaseInert = void 0;
    releaseWatcher?.();
    releaseWatcher = void 0;
    if (!mode || !hadFocus) {
      return;
    }
    if (mode === true) {
      const back = (setting2) => {
        returnFocus(el, from, false, range, setting2);
        const target = activeElement();
        setTimeout(() => {
          if (target && !target.isConnected && focusIsLost() && !openedSince(order)) {
            returnFocus(el, from, false, void 0, setting2);
          }
        });
      };
      if (isHandingOver()) {
        queueMicrotask(() => {
          if (!openedSince(order)) {
            back(options.finalFocus?.() ?? setting);
          }
        });
      } else {
        back(setting);
      }
      return;
    }
    if (mode === "unless-moved") {
      queueMicrotask(() => {
        const now = activeElement();
        const moved = !!now && now !== el.ownerDocument.body && !composedContains(el, now);
        if (!moved && !openedSince(order)) {
          returnFocus(el, from, false, range, setting);
        }
      });
      return;
    }
    const settle = () => {
      off();
      clearTimeout(fallback);
      setTimeout(() => {
        const active22 = activeElement();
        if (!active22 || active22 === el.ownerDocument.body) {
          returnFocus(el, from, false, range, setting);
        }
      });
    };
    const off = on(window, "pointerup", settle, { capture: true });
    const fallback = setTimeout(settle, 1e3);
  });
  function returnChain(el, take, from = upstream, strict = false) {
    const inherited = () => from(take, strict);
    const nearby = () => neighbour(el, strict);
    return openedWithoutTrigger ? [() => before, inherited, returnTrigger, nearby, options.trigger] : [returnTrigger, () => before, inherited, nearby, options.trigger];
  }
  let resolving = false;
  function returnTarget(take = usable, strict = false) {
    if (resolving) {
      return;
    }
    resolving = true;
    try {
      return firstUsable(returnChain(shown?.el, take, upstream, strict), take);
    } finally {
      resolving = false;
    }
  }
  function neighbour(el, strict = false) {
    const trigger = path[0]?.node;
    if (trigger?.isConnected && !el?.contains(trigger)) {
      for (const node of [
        ...path.slice(1).map((step2) => step2.node),
        trigger.ownerDocument.body
      ]) {
        const list = tabbables(node).filter(
          (candidate) => !el?.contains(candidate)
        );
        const found2 = list.find(
          (candidate) => isAfter(trigger, candidate) && !trigger.contains(candidate)
        ) ?? list.filter((candidate) => isAfter(candidate, trigger)).pop();
        if (found2) {
          return found2;
        }
      }
      return;
    }
    const index = path.findIndex(
      (step2, i) => !step2.node.isConnected && path[i + 1]?.node.isConnected
    );
    if (index === -1) {
      return;
    }
    const step = path[index];
    const next = step.next?.deref();
    const previous = step.previous?.deref();
    const parent = path[index + 1].node;
    const inPlace = (sibling) => !!sibling?.isConnected && sibling.parentNode === parent;
    const closed = inPlace(next) ? next.previousElementSibling === (step.previous ? previous : null) : !step.next && (step.previous ? inPlace(previous) && !previous.nextElementSibling : !parent.firstElementChild);
    if (strict && !closed) {
      return;
    }
    const from = (node, candidate) => node.contains(candidate) || isAfter(node, candidate);
    const after = inPlace(next) ? (candidate) => from(next, candidate) : inPlace(previous) ? (candidate) => isAfter(previous, candidate) && !previous.contains(candidate) : (candidate) => from(parent, candidate);
    for (const { node } of path.slice(index + 1)) {
      const list = tabbables(node).filter(
        (candidate) => !el?.contains(candidate)
      );
      const prior = inPlace(previous) ? list.filter(
        (candidate) => !from(previous, candidate) || previous.contains(candidate)
      ).pop() : void 0;
      const found2 = list.find(after) ?? prior ?? list[0];
      if (found2) {
        return found2;
      }
    }
  }
  function returnFocus(el, from, strict = false, range, setting = options.finalFocus?.() ?? "trigger") {
    if (setting === "none") {
      return;
    }
    const take = (target) => {
      if (!usable(target) || el.contains(target)) {
        return false;
      }
      const selection = target.ownerDocument.getSelection();
      const kept = range && target === before ? selection?.rangeCount && target.contains(selection.anchorNode) ? readCaret(selection) : range : void 0;
      restoreFocus(target);
      if (activeElement() !== target) {
        return false;
      }
      if (kept && target.contains(kept.range.startContainer)) {
        const { startContainer, startOffset, endContainer, endOffset } = kept.range;
        if (kept.backward) {
          selection?.setBaseAndExtent(
            endContainer,
            endOffset,
            startContainer,
            startOffset
          );
        } else {
          selection?.setBaseAndExtent(
            startContainer,
            startOffset,
            endContainer,
            endOffset
          );
        }
      }
      return true;
    };
    const chain = returnChain(el, take, from, strict);
    if (setting !== "trigger") {
      chain.unshift(() => resolveTarget(setting, el.ownerDocument));
    }
    firstUsable(chain, take);
  }
  function initialFocus(resolve, chosen) {
    if (!focusPending || !shown || !store.get().open || !behavior.movesFocus) {
      return;
    }
    focusPending = false;
    const planned = initialFocusPlan(opener);
    const plan = opener === "initial" && behavior.focusOnMount || planned === "popup" && chosen?.() ? "auto" : planned;
    if (plan === "none") {
      return;
    }
    const run = () => {
      if (!shown || !store.get().open) {
        return;
      }
      const target = plan === "popup" ? shown.el : resolve?.();
      if (!target) {
        return;
      }
      moveFocus(target);
      if (!shown || !store.get().open) {
        return;
      }
      const active2 = activeElement();
      if (!active2 || !composedContains(target, active2) && !composedContains(shown.el, active2)) {
        moveFocus(shown.el);
        return;
      }
      selectFilled(target);
    };
    if (openedOnPress) {
      requestAnimationFrame(() => {
        const active2 = activeElement();
        if (!shown || !active2 || !composedContains(shown.el, active2)) {
          run();
        }
      });
    } else {
      run();
    }
  }
  function attach2(el, config, binding) {
    const cleanups = [];
    const trigger = options.trigger();
    const host = config.host?.() ?? el;
    stopWatching();
    if (opener === "initial" && !before) {
      openedFrom(focusOutside(el));
    }
    const wasHidden = el.hasAttribute("hidden");
    el.removeAttribute("hidden");
    host.removeAttribute("hidden");
    const backdrop = shown?.backdrop;
    if (backdrop) {
      const stop = showBackdrop(backdrop, config.inline);
      cleanups.push(() => {
        stop();
        hideBackdrop(backdrop);
      });
    }
    if (!config.inline) {
      host.setAttribute("popover", "manual");
      try {
        host.showPopover();
      } catch {
      }
      const active2 = scrolled && activeElement();
      if (active2 && composedContains(el, active2)) {
        for (const [box, [top, left]] of scrolled) {
          box.scrollTo({ top, left, behavior: "instant" });
        }
      }
    }
    scrolled = void 0;
    if (binding || wasHidden) {
      entering.add(el);
    }
    if (config.position && options.position) {
      const placement2 = options.position(
        () => config.anchor?.() ?? options.trigger(),
        el,
        config.position,
        // Nothing shows the popup's place, but it would still take the next
        // Escape or outside press, and come back open with its anchor.
        () => options.close("anchor-hidden", { focus: false })
      );
      place2 = placement2.place;
      checkPlacement = placement2.follow;
      cleanups.push(placement2, () => place2 = checkPlacement = void 0);
      if (config.rendered) {
        cleanups.push(config.rendered(placement2.follow));
      }
    }
    if (!config.inline && !supportsTopLayer() && !host.style.zIndex) {
      host.style.zIndex = "2147483000";
    }
    cleanups.push(
      animateIn(
        el,
        enterPending ? () => {
          enterPending = false;
          complete(true);
        } : void 0
      )
    );
    trackInput();
    let modal = quiet2 ? modalTriple(false) : options.modal();
    const blur = behavior.blur;
    const persistent2 = options.persistent?.() ?? [];
    const pressedBackdrop = (target, event) => target === el && !!event && "clientX" in event && outsideBox(
      { x: event.clientX, y: event.clientY },
      el.getBoundingClientRect()
    );
    const returnsTo = returnTrigger() ?? (!trigger && before?.isConnected ? before : void 0);
    if (returnsTo || !trigger) {
      path = [];
    }
    for (let node = returnsTo ?? null; node && node !== el.ownerDocument.body; node = node.parentElement) {
      const { nextElementSibling: next, previousElementSibling: previous } = node;
      path.push({
        node,
        next: next && new WeakRef(next),
        previous: previous && new WeakRef(previous)
      });
    }
    const own = {
      // Without a trigger, it nests under the open popup it renders inside in
      // the app, though a container takes it elsewhere in the page.
      parent: options.parent?.() ?? (trigger ? findLayer(trigger) : activeLayers().reverse().find((layer2) => {
        const around = layerHosts.get(layer2) ?? layer2.el;
        return !!around && rendersInside(around, el);
      })),
      active: () => store.get().open,
      exiting: () => !store.get().open && store.get().mounted,
      modal: modal.consumeOutsidePress,
      blocking: typeof behavior.blocking === "function" ? behavior.blocking(modal) : behavior.blocking,
      outsidePress: behavior.outsidePress,
      shield: behavior.shield,
      component: options.owner?.component,
      id: options.owner?.id,
      el,
      covers: (target) => host.contains(target),
      contains: (target, event) => el.contains(target) && !pressedBackdrop(target, event) || persistent2.some((node) => node.contains(target)) || (options.contains ? options.contains(target, event) : !!options.trigger()?.contains(target)),
      overBackdrop: (x, y) => closedByPress && !!shown?.backdrop && !outsideBox({ x, y }, shown.backdrop.getBoundingClientRect()) && outsideBox({ x, y }, el.getBoundingClientRect()),
      returnTarget,
      onOutsidePress: (event) => {
        const target = event.composedPath()[0];
        options.close("outside-press", {
          event,
          focus: outsidePressFocus({
            type: event.type,
            focusable: !!target?.closest?.(focusableSelector),
            consumed: modal.consumeOutsidePress
          })
        });
      },
      takesEscape: options.takesEscape,
      onEscape: (event) => {
        event.preventDefault();
        if (options.onEscape) {
          options.onEscape(event);
        } else {
          options.close("escape-key", { event, focus: true });
        }
      },
      onBlur: blur === "never" ? void 0 : blur === "always" ? (event) => options.close("window-blur", { event, focus: false }) : (
        // A click into an iframe never reaches the page.
        ((event) => setTimeout(() => {
          const active2 = focusedFrom(el) ?? el.ownerDocument.activeElement;
          if (active2?.tagName === "IFRAME" && !el.contains(active2)) {
            options.close("focus-out", { event, focus: false });
          }
        }))
      )
    };
    layer = own;
    layerParts.set(own, [el, ...backdrop ? [backdrop] : []]);
    layerHosts.set(own, host);
    cleanups.push(pushLayer(own));
    showsAgain.set(own, {
      inside: (outer) => rendersInside(outer, el) || !!trigger && outer.contains(trigger),
      again: () => {
        const focused = activeElement();
        hide();
        for (const part of [host, backdrop]) {
          try {
            part?.hidePopover();
          } catch {
          }
        }
        show();
        if (focused && focused !== activeElement()) {
          ;
          focused.focus({ preventScroll: true });
        }
      }
    });
    if (modal.inertAndLock) {
      freezing.add(own);
    }
    for (const onShow of [options.onShow, config.onShow]) {
      const cleanup = onShow?.(own);
      if (cleanup) {
        cleanups.push(cleanup);
      }
    }
    let releaseLock;
    let releaseOwnInert;
    let pendingFreeze;
    const freezePage = () => {
      const keep2 = [
        el,
        ...shown?.backdrop ? [shown.backdrop] : [],
        ...persistent2
      ];
      if (trigger && behavior.keepTrigger) {
        keep2.push(trigger);
      }
      for (const layer2 of activeLayers()) {
        if (layer2 !== own && above(layer2, own)) {
          keep2.push(...layerParts.get(layer2) ?? []);
        }
      }
      releaseLock = lockScroll(el.ownerDocument, el);
      const inert = inertOutside(keep2);
      own.keep = inert.keep;
      releaseInert = releaseOwnInert = inert;
    };
    const thawPage = () => {
      pendingFreeze?.();
      releaseOwnInert?.();
      releaseLock?.();
      if (releaseInert === releaseOwnInert) {
        releaseInert = void 0;
      }
      releaseOwnInert = releaseLock = own.keep = void 0;
    };
    if (modal.inertAndLock) {
      pendingFreeze = afterPaint(() => {
        pendingFreeze = void 0;
        if (!store.get().open) {
          return;
        }
        const focused = activeElement();
        freezePage();
        if (tabMode() === "trap" && focused && !usable(focused)) {
          focusPending = true;
          initialFocus(config.initialFocus, config.chosenFocus);
        }
      });
    }
    remodal = () => {
      const next = quiet2 ? modalTriple(false) : options.modal();
      own.modal = next.consumeOutsidePress;
      own.blocking = typeof behavior.blocking === "function" ? behavior.blocking(next) : behavior.blocking;
      if (next.inertAndLock) {
        freezing.add(own);
      } else {
        freezing.delete(own);
      }
      if (next.inertAndLock && !modal.inertAndLock && store.get().open) {
        freezePage();
      } else if (!next.inertAndLock && modal.inertAndLock) {
        thawPage();
      }
      modal = next;
    };
    cleanups.push(thawPage, () => remodal = void 0);
    const beneath = new Set(activeLayers());
    for (let up = own.parent; up; up = up.parent) {
      beneath.add(up);
    }
    beneath.delete(own);
    for (const layer2 of beneath) {
      if (layer2.keep && above(own, layer2)) {
        for (const part of [el, ...backdrop ? [backdrop] : []]) {
          cleanups.push(layer2.keep(part));
        }
      }
    }
    if (tabMode() === "flow" && behavior.dismissOnFocusLoss) {
      let press2;
      cleanups.push(
        on(
          el.ownerDocument,
          "mousedown",
          (event) => {
            press2 = event;
            tabbing = false;
            setTimeout(() => {
              if (press2 === event) {
                press2 = void 0;
              }
            });
          },
          { capture: true }
        ),
        on(el.ownerDocument, "focusin", (event) => {
          tabbing = false;
          const target = focusedFrom(el) ?? event.target;
          if (!store.get().open || layerContains(own, target)) {
            return;
          }
          if (press2 && own.contains(target, press2)) {
            return;
          }
          options.close("focus-out", { event, focus: false });
        }),
        // Tab out of the page lands on the body, which fires no focusin. Other
        // blurs to nothing, like a focused control going away, leave it open.
        on(el, "focusout", (event) => {
          if (!tabbing || event.relatedTarget) {
            return;
          }
          setTimeout(() => {
            const now = activeElement(el.ownerDocument);
            if (store.get().open && !(now && layerContains(own, now))) {
              options.close("focus-out", { event, focus: false });
            }
          });
        })
      );
    }
    if (behavior.movesFocus) {
      let focused;
      let recovering;
      const recover = (from) => {
        clearTimeout(recovering);
        recovering = setTimeout(() => {
          const active2 = activeElement(el.ownerDocument);
          if (store.get().open && focusLost(from) && (!active2 || focusLost(active2))) {
            moveFocus(el);
          }
        });
      };
      const lost = new MutationObserver((records) => {
        if (!focused) {
          return;
        }
        const target = focused;
        const around = records.some(
          (record) => record.type === "attributes" && record.target !== el && composedContains(record.target, target)
        );
        if (!focused.isConnected || around && focusLost(focused)) {
          recover(focused);
          focused = void 0;
        }
      });
      const watched = { childList: true, subtree: true, attributes: true };
      const track = (target) => {
        focused = target;
        for (let root2 = target.getRootNode(); root2 instanceof ShadowRoot && root2 !== el.getRootNode(); root2 = root2.host.getRootNode()) {
          lost.observe(root2, watched);
        }
      };
      lost.observe(el, watched);
      const current = activeElement(el.ownerDocument);
      if (current && composedContains(el, current)) {
        track(current);
      }
      const claim = (event) => {
        if (claimedFocus.has(event)) {
          return false;
        }
        claimedFocus.add(event);
        return true;
      };
      cleanups.push(
        on(el, "focusin", (event) => {
          if (claim(event)) {
            track(event.composedPath()[0]);
          }
        }),
        on(el, "focusout", (event) => {
          if (!claim(event)) {
            return;
          }
          focused = void 0;
          if (!event.relatedTarget) {
            recover(event.composedPath()[0]);
          }
        }),
        () => {
          lost.disconnect();
          clearTimeout(recovering);
        }
      );
    }
    cleanups.push(guardFrames(el, () => tabMode() === "trap"));
    if (behavior.closeWatcher) {
      const stop = watchClose((event) => {
        options.close("back", { event, focus: true });
        return store.get().open;
      });
      if (stop) {
        releaseWatcher = stop;
        cleanups.push(() => {
          stop();
          if (releaseWatcher === stop) {
            releaseWatcher = void 0;
          }
        });
      }
    }
    let seen;
    const onSubmit = (event, form = event.target) => {
      seen = event;
      const submitter = event.submitter;
      const method = submitter?.getAttribute("formmethod") ?? form.getAttribute("method");
      if (event.defaultPrevented || method?.toLowerCase() !== "dialog" || findLayer(form) !== own) {
        return;
      }
      event.preventDefault();
      options.close("close-press", {
        event,
        focus: true,
        returnValue: submitter?.value || void 0
      });
    };
    let late;
    const onOwnSubmit = (event) => {
      const form = event.target;
      late = setTimeout(() => seen !== event && onSubmit(event, form));
    };
    const root = el.getRootNode();
    root.addEventListener("submit", onSubmit);
    el.addEventListener("submit", onOwnSubmit, true);
    cleanups.push(() => {
      root.removeEventListener("submit", onSubmit);
      el.removeEventListener("submit", onOwnSubmit, true);
      clearTimeout(late);
    });
    if (store.get().open && !focusPending && tabMode() === "trap" && focusIsLost()) {
      focusPending = true;
    }
    const inside = activeLayers().filter(
      (other) => other !== own && showsAgain.get(other)?.inside(host)
    );
    for (const other of inside) {
      const shows = showsAgain.get(other);
      const nested = inside.some(
        (mid) => mid !== other && mid.el instanceof HTMLElement && shows.inside(mid.el)
      );
      if (!nested) {
        shows.again();
      }
    }
    queueMicrotask(() => initialFocus(config.initialFocus, config.chosenFocus));
    return () => {
      cleanups.forEach((cleanup) => cleanup());
      if (layer === own) {
        layer = void 0;
      }
      if (store.get().mounted) {
        return;
      }
      el.toggleAttribute("hidden", true);
      if (!config.inline) {
        try {
          host.hidePopover();
        } catch {
        }
      }
    };
  }
  function show(binding = false) {
    if (!bound || shown) {
      return;
    }
    const { el, config } = bound;
    shown = { el, cleanup: () => {
    }, backdrop: config.backdrop?.() };
    shown.cleanup = attach2(el, config, binding);
  }
  function showBackdrop(backdrop, inline = false) {
    backdrop.removeAttribute("hidden");
    if (inline) {
      return animateIn(backdrop);
    }
    backdrop.setAttribute("popover", "manual");
    try {
      backdrop.showPopover();
    } catch {
    }
    if (!supportsTopLayer() && !backdrop.style.zIndex) {
      backdrop.style.zIndex = "2147483000";
    }
    return animateIn(backdrop);
  }
  function hideBackdrop(backdrop) {
    if (!store.get().mounted) {
      backdrop.toggleAttribute("hidden", true);
      try {
        backdrop.hidePopover();
      } catch {
      }
    }
  }
  function hide() {
    if (!shown) {
      return;
    }
    const { cleanup } = shown;
    shown = void 0;
    cleanup();
  }
  function keydown(event) {
    tabbing = event.key === "Tab";
    if (event.key === "Escape" && layer) {
      return escapeLayer(layer, event);
    }
    const popup = shown?.el;
    if (event.key !== "Tab" || !popup) {
      return;
    }
    const mode = tabMode();
    if (mode === "native") {
      return;
    }
    if (mode === "close") {
      return options.close("focus-out", { event, focus: false });
    }
    const list = tabbables(popup);
    const stops2 = composedTabbables(popup);
    const first = stops2[0];
    const last = stops2.at(-1);
    const active2 = activeElement();
    const atStart = !first || active2 === first || active2 === popup;
    const atEnd = !last || active2 === last;
    const ahead2 = mode === "trap" ? positiveTabStops(list, popup) : [];
    if (ahead2.length) {
      const order = [...ahead2, ...list.filter((el) => !ahead2.includes(el))];
      const index = order.indexOf(active2);
      const next = active2 === popup ? order.at(event.shiftKey ? -1 : 0) : order.at((index + (event.shiftKey ? -1 : 1)) % order.length);
      const crossing = ahead2.includes(active2) || !!next && ahead2.includes(next);
      const shadow = active2?.shadowRoot;
      const entersShadow = !event.shiftKey && !!shadow && tabbables(shadow).length > 0;
      if (active2 !== popup && (index < 0 || !crossing || entersShadow)) {
        return;
      }
      event.preventDefault();
      next?.focus({ preventScroll: true });
      return;
    }
    if (mode === "trap") {
      if (event.shiftKey ? atStart : atEnd) {
        event.preventDefault();
        ((event.shiftKey ? last : first) ?? popup).focus({
          preventScroll: true
        });
        return;
      }
      const index = list.indexOf(active2);
      const next = index < 0 ? void 0 : list[index + (event.shiftKey ? -1 : 1)];
      const group = next && !next.checked ? radioGroup(next) : [];
      if (group.some((radio) => radio.checked) && !group.includes(active2)) {
        event.preventDefault();
        next?.focus({ preventScroll: true });
        return;
      }
      setTimeout(() => {
        const now = activeElement(popup.ownerDocument);
        if (shown?.el === popup && !(now && (composedContains(popup, now) || !!layer && layerContains(layer, now)))) {
          ;
          ((event.shiftKey ? last : first) ?? popup).focus({
            preventScroll: true
          });
        }
      });
      return;
    }
    const trigger = options.trigger() ?? (before?.isConnected ? before : void 0);
    if (!trigger) {
      return;
    }
    if (event.shiftKey && atStart) {
      event.preventDefault();
      trigger.focus({ preventScroll: true });
    } else if (!event.shiftKey && atEnd) {
      const next = nextTabbable(trigger, popup);
      if (!next) {
        return;
      }
      event.preventDefault();
      next.focus();
    }
  }
  return {
    // Call from the content slot's `bind`. Content kept mounted binds while
    // closed and shows when the popup opens. Vue sets refs on a client-only
    // mount before the app is in the document, and a disconnected popup can't
    // be shown, so it waits for that.
    bind(el, config = {}) {
      let cancelled = false;
      const unregister = registerPopupElement(el);
      const start = () => {
        bound = { el, config };
        if (store.get().mounted) {
          if (shown && shown.el !== el) {
            hide();
          }
          show(true);
        }
      };
      if (el.isConnected) {
        start();
      } else {
        queueMicrotask(() => {
          if (!cancelled && el.isConnected) {
            start();
          }
        });
      }
      return () => {
        cancelled = true;
        const setting = options.finalFocus?.() ?? "trigger";
        unregister();
        if (bound?.el !== el) {
          return;
        }
        bound = void 0;
        if (shown?.el === el) {
          const active2 = activeElement();
          const held2 = store.get().open && behavior.movesFocus && !quiet2 && (!active2 || active2 === el.ownerDocument.body || composedContains(el, active2));
          const from = upstream;
          hide();
          if (held2) {
            const range = caret;
            caret = void 0;
            queueMicrotask(() => {
              if (!bound && !el.isConnected && focusIsLost()) {
                returnFocus(el, from, true, range, setting);
              }
            });
          }
        }
      };
    },
    // Call from the content's keydown, for keys from this popup only.
    keydown,
    // Call from the trigger's keydown. Tab from the trigger enters an open
    // flowing popup, even when it renders somewhere else in the document.
    triggerKeydown(event) {
      const popup = shown?.el;
      if (event.key !== "Tab" || event.shiftKey || !popup || !store.get().open) {
        return;
      }
      if (tabMode() !== "flow") {
        return;
      }
      event.preventDefault();
      (composedTabbables(popup)[0] ?? popup).focus({ preventScroll: true });
    },
    // Call before opening, with how and from what event.
    opening(by, event) {
      opener = by;
      openedOnPress = event?.type === "pointerdown";
      openedByKey = event?.type === "keydown";
    },
    opener: () => opener,
    // For the popup's control only: hears every open and close first, from any
    // source, and returns why a close happened. A second call replaces the first.
    observe(listener) {
      observer = listener;
    },
    // Asks the component to close, returning focus, like a sheet swiped away.
    requestClose: (reason, event) => options.close(reason, { event, focus: true }),
    // Where focus goes on the next close. Reset after every close, and on open.
    returnFocus(mode) {
      returnMode = mode;
    },
    // Runs the component's initial focus now, like when a controller asks an open popup.
    initialFocus,
    // Places the shown popup again now, without animating, like once its size is known.
    place: () => place2?.(),
    // Checks the shown popup's placement without starting it over, like when
    // its arrow binds late, so an animation it runs goes on.
    checkPlacement: () => checkPlacement?.(),
    // Applies `modal` again while shown, after it changed, like a sheet
    // crossing the snap point above which it's modal. Focus doesn't move.
    updateModal: () => remodal?.(),
    layer: () => layer,
    element: () => shown?.el,
    // For a component whose state the layer reads through a lens, which
    // derives `mounted` with a controlled `open` itself.
    mountedAs,
    // Call from a backdrop's `bind`. A backdrop that binds after its popup
    // has shown goes into the top layer, and the popup goes back above it.
    // Returns a cleanup.
    backdrop(backdrop) {
      if (!shown || shown.backdrop === backdrop) {
        return () => {
        };
      }
      const { el } = shown;
      const host = bound?.config.host?.() ?? el;
      const inline = !!bound?.config.inline;
      shown.backdrop = backdrop;
      const stop = showBackdrop(backdrop, inline);
      const active2 = activeElement();
      if (!inline) {
        try {
          host.hidePopover();
          host.showPopover();
        } catch {
        }
      }
      if (active2 && active2 !== activeElement()) {
        active2.focus({ preventScroll: true });
      }
      const release2 = layer?.keep?.(backdrop);
      return () => {
        release2?.();
        stop();
        if (shown?.backdrop === backdrop) {
          shown.backdrop = void 0;
        }
        hideBackdrop(backdrop);
      };
    }
  };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/popups/modal-attribute.js
function pointerModalAttribute(attribute) {
  if (attribute === null) {
    return void 0;
  }
  if (attribute === "false") {
    return false;
  }
  if (attribute === "pointer") {
    return "pointer";
  }
  return true;
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/platform/anchoring.js
var supported;
function supportsAnchoring() {
  supported ??= typeof CSS !== "undefined" && typeof CSS.supports === "function" && [
    "position-anchor: --a",
    "position-try-fallbacks: flip-y",
    "position-visibility: always"
  ].every((declaration) => CSS.supports(declaration));
  return supported;
}
var fillsLayoutViewport = (viewport) => {
  const root = document.documentElement;
  return !viewport.x && !viewport.y && Math.abs(viewport.width - root.clientWidth) < 1 && Math.abs(viewport.height - root.clientHeight) < 1;
};
function anchorable(anchor, shown, el, style, viewport) {
  if (!supportsAnchoring() || anchor.getRootNode() !== el.getRootNode() || !(shown.width || shown.height) || !fillsLayoutViewport(viewport)) {
    return false;
  }
  const moves2 = (durations) => durations.split(",").some((duration) => parseFloat(duration) > 0);
  return !moves2(style.transitionDuration) && (style.animationName === "none" || !moves2(style.animationDuration));
}
function anchorStyles(name, side, align, options, size) {
  const { sideOffset, alignOffset, collisionPadding: padding } = options;
  const vertical = side === "top" || side === "bottom";
  const [start, end] = vertical ? ["left", "right"] : ["top", "bottom"];
  const length = vertical ? size.width : size.height;
  const ideal = align === "start" ? `anchor(${start}) + ${alignOffset}px` : align === "end" ? `anchor(${end}) - ${length + alignOffset}px` : `anchor(center) - ${length / 2 - alignOffset}px`;
  const facing = opposite[side];
  return {
    // Whole pixels, so text inside renders the same each time.
    [facing]: `round(anchor(${side}), 1px)`,
    [side]: "auto",
    [`margin-${facing}`]: `${sideOffset}px`,
    [`margin-${side}`]: `${padding}px`,
    [start]: `round(min(max(${ideal}, min(${padding}px, anchor(${end}))), max(100% - ${length + padding}px, anchor(${start}) - ${length}px)), 1px)`,
    "position-anchor": name,
    "position-try-fallbacks": vertical ? "flip-y" : "flip-x",
    // Its initial value hides a popup whose anchor is scrolled out of view.
    "position-visibility": "always"
  };
}
var names2 = /* @__PURE__ */ new WeakMap();
var named = globalThis[/* @__PURE__ */ Symbol.for("ui-sdk.anchor-names@1")] ??= { count: 0 };
function nameAnchor(anchor) {
  let name = names2.get(anchor);
  if (!name) {
    name = `--ui-anchor-${++named.count}`;
    names2.set(anchor, name);
  }
  const own = anchor.style.getPropertyValue("anchor-name");
  if (!own.split(",").some((part) => part.trim() === name)) {
    const current = getComputedStyle(anchor).getPropertyValue("anchor-name");
    anchor.style.setProperty(
      "anchor-name",
      current && current !== "none" ? `${current}, ${name}` : name
    );
  }
  return name;
}
function unnameAnchor(anchor) {
  const name = names2.get(anchor);
  const rest = anchor.style.getPropertyValue("anchor-name").split(",").map((part) => part.trim()).filter((part) => part && part !== name);
  if (rest.length) {
    anchor.style.setProperty("anchor-name", rest.join(", "));
  } else {
    anchor.style.removeProperty("anchor-name");
  }
  if (!anchor.getAttribute("style")) {
    anchor.removeAttribute("style");
  }
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/platform/moves.js
var wakers = /* @__PURE__ */ new Map();
var idle = () => {
};
var unlisten = idle;
var wakeOutside = (event) => wakers.forEach(
  (popup, wake) => event.target instanceof Node && popup?.contains(event.target) || wake()
);
var wakeOnChanges = (records) => wakers.forEach(
  (popup, wake) => records.some(
    (record) => record.attributeName != "aria-activedescendant" && !popup?.contains(record.target)
  ) && wake()
);
function listen2() {
  const listening = new AbortController();
  const options = { capture: true, passive: true, signal: listening.signal };
  const targets = [
    // Pointer moves and focus can change layout through `:hover` and `:focus`
    // styles, and typing through fields that grow with their text. A
    // transition starts after its delay.
    [
      document,
      [
        "scroll",
        "load",
        "input",
        "pointermove",
        "focusin",
        "transitionstart",
        "animationstart"
      ]
    ],
    [window, ["resize"]],
    // Pinch zoom moves the visual viewport without resizing the window.
    [window.visualViewport, ["resize", "scroll"]],
    [document.fonts, ["loadingdone"]]
  ];
  for (const [target, types] of targets) {
    for (const type of types) {
      target?.addEventListener(type, wakeOutside, options);
    }
  }
  const changes = new MutationObserver(wakeOnChanges);
  changes.observe(document, {
    subtree: true,
    childList: true,
    attributes: true,
    characterData: true
  });
  return () => {
    listening.abort();
    changes.disconnect();
  };
}
var roots = /* @__PURE__ */ new Map();
function listenIn2(root) {
  const listening = new AbortController();
  const options = { capture: true, passive: true, signal: listening.signal };
  for (const type of ["scroll", "load", "transitionstart", "animationstart"]) {
    root.addEventListener(type, wakeOutside, options);
  }
  const changes = new MutationObserver(wakeOnChanges);
  changes.observe(root, {
    subtree: true,
    childList: true,
    attributes: true,
    characterData: true
  });
  return () => {
    listening.abort();
    changes.disconnect();
  };
}
function shadowRootsAround(node) {
  const found2 = [];
  for (let at = node; at; ) {
    if (at.nodeType === 11 && "host" in at) {
      found2.push(at);
      at = at.host;
    } else {
      at = at.assignedSlot ?? at.parentNode;
    }
  }
  return found2;
}
function watchShadowRoots(shadowRoots) {
  const watched = [...shadowRoots];
  for (const root of watched) {
    const entry = roots.get(root) ?? { count: 0, stop: listenIn2(root) };
    entry.count++;
    roots.set(root, entry);
  }
  return () => {
    for (const root of watched.splice(0)) {
      const entry = roots.get(root);
      if (--entry.count) {
        continue;
      }
      entry.stop();
      roots.delete(root);
    }
  };
}
function watchMoves(wake, popup) {
  if (!wakers.size) {
    unlisten = listen2();
  }
  const sizes = typeof ResizeObserver == "function" ? new ResizeObserver(wake) : void 0;
  if (popup) {
    sizes?.observe(popup);
  }
  wakers.set(wake, sizes && popup);
  return () => {
    sizes?.disconnect();
    wakers.delete(wake);
    if (wakers.size) {
      return;
    }
    unlisten();
    unlisten = idle;
  };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/platform/position.js
function renderedRect(el) {
  let rendered2 = el;
  if (!el.getClientRects().length) {
    if (getComputedStyle(el).display !== "contents") {
      return void 0;
    }
    rendered2 = el.ownerDocument.createRange();
    rendered2.selectNodeContents(el);
    if (!rendered2.getClientRects().length) {
      return void 0;
    }
  }
  const { x, y, width, height } = rendered2.getBoundingClientRect();
  return { x, y, width, height };
}
function anchorRect(anchor) {
  const rect = "getBoundingClientRect" in anchor ? anchor.getBoundingClientRect() : { width: 0, height: 0, ...anchor };
  return {
    x: rect.x,
    y: rect.y,
    width: rect.width,
    height: rect.height,
    left: rect.x,
    top: rect.y,
    right: rect.x + rect.width,
    bottom: rect.y + rect.height
  };
}
var isVertical = (side) => side === "top" || side === "bottom";
function place(anchor, size, side, align, options) {
  const { sideOffset, alignOffset } = options;
  const vertical = side === "top" || side === "bottom";
  let x = 0;
  let y = 0;
  if (side === "bottom") {
    y = anchor.y + anchor.height + sideOffset;
  }
  if (side === "top") {
    y = anchor.y - size.height - sideOffset;
  }
  if (side === "right") {
    x = anchor.x + anchor.width + sideOffset;
  }
  if (side === "left") {
    x = anchor.x - size.width - sideOffset;
  }
  if (vertical) {
    if (align === "start") {
      x = anchor.x + alignOffset;
    }
    if (align === "center") {
      x = anchor.x + anchor.width / 2 - size.width / 2 + alignOffset;
    }
    if (align === "end") {
      x = anchor.x + anchor.width - size.width - alignOffset;
    }
  } else {
    if (align === "start") {
      y = anchor.y + alignOffset;
    }
    if (align === "center") {
      y = anchor.y + anchor.height / 2 - size.height / 2 + alignOffset;
    }
    if (align === "end") {
      y = anchor.y + anchor.height - size.height - alignOffset;
    }
  }
  return { x, y };
}
function overflow(side, point, size, viewport, padding) {
  if (side === "bottom") {
    return point.y + size.height - (viewport.y + viewport.height - padding);
  }
  if (side === "top") {
    return viewport.y + padding - point.y;
  }
  if (side === "right") {
    return point.x + size.width - (viewport.x + viewport.width - padding);
  }
  return viewport.x + padding - point.x;
}
function available(side, anchor, viewport, options) {
  const { sideOffset, collisionPadding: padding } = options;
  const height = side === "bottom" ? viewport.y + viewport.height - padding - (anchor.y + anchor.height + sideOffset) : side === "top" ? anchor.y - sideOffset - padding - viewport.y : viewport.height - padding * 2;
  const width = side === "right" ? viewport.x + viewport.width - padding - (anchor.x + anchor.width + sideOffset) : side === "left" ? anchor.x - sideOffset - padding - viewport.x : viewport.width - padding * 2;
  return { width: Math.max(0, width), height: Math.max(0, height) };
}
var physicalAlign = (side, align, rtl = false) => rtl && isVertical(side) && align !== "center" ? align === "start" ? "end" : "start" : align;
var clamp = (value, min, max) => Math.min(Math.max(value, min), Math.max(min, max));
function computePlacement(anchor, size, visible, placement2) {
  const viewport = { x: 0, y: 0, ...visible };
  const options = {
    ...placement2,
    side: physicalSide(placement2.side, placement2.rtl)
  };
  const align = physicalAlign(options.side, options.align, options.rtl);
  let side = options.side;
  let point = place(anchor, size, side, align, options);
  const over = overflow(side, point, size, viewport, options.collisionPadding);
  if (over > 0) {
    const other = opposite[side];
    const otherPoint = place(anchor, size, other, align, options);
    if (overflow(other, otherPoint, size, viewport, options.collisionPadding) < over) {
      side = other;
      point = otherPoint;
    }
  }
  const padding = options.collisionPadding;
  const room = available(side, anchor, viewport, options);
  let inside = false;
  if (overflow(side, point, size, viewport, padding) > 0) {
    if ((side === "top" || side === "bottom") && size.height && (anchor.height >= size.height || options.inside)) {
      inside = true;
      point.y = clamp(
        clamp(
          point.y,
          viewport.y + padding,
          viewport.y + viewport.height - size.height - padding
        ),
        anchor.y,
        anchor.y + anchor.height - size.height
      );
      room.height = Math.max(0, viewport.height - padding * 2);
    } else if ((side === "left" || side === "right") && size.width && (anchor.width >= size.width || options.inside)) {
      inside = true;
      point.x = clamp(
        clamp(
          point.x,
          viewport.x + padding,
          viewport.x + viewport.width - size.width - padding
        ),
        anchor.x,
        anchor.x + anchor.width - size.width
      );
      room.width = Math.max(0, viewport.width - padding * 2);
    }
  }
  if (side === "top" || side === "bottom") {
    const x = clamp(
      point.x,
      viewport.x + padding,
      viewport.x + viewport.width - size.width - padding
    );
    point.x = x === point.x ? x : clamp(x, anchor.x - size.width, anchor.x + anchor.width);
  } else {
    const y = clamp(
      point.y,
      viewport.y + padding,
      viewport.y + viewport.height - size.height - padding
    );
    point.y = y === point.y ? y : clamp(y, anchor.y - size.height, anchor.y + anchor.height);
  }
  return {
    ...point,
    side,
    align: options.align,
    available: room,
    inside
  };
}
var stillFrames = 3;
var slowCheck = 500;
var roomVariables = ["--available-height", "--available-width"];
var roomRegistered = false;
function preparePosition() {
  if (roomRegistered) {
    return;
  }
  roomRegistered = true;
  ahead(() => registerUninherited(roomVariables));
}
function createWriter(el) {
  const written = /* @__PURE__ */ new Map();
  const changed2 = (name, value) => {
    if (written.get(name) === value) {
      return false;
    }
    written.set(name, value);
    return true;
  };
  return {
    style(name, value) {
      if (changed2(`style:${name}`, value)) {
        el.style.setProperty(name, value);
      }
    },
    attribute(name, value) {
      if (!changed2(name, value)) {
        return;
      }
      if (value === null) {
        el.removeAttribute(name);
      } else {
        el.setAttribute(name, value);
      }
    },
    reset: () => written.clear()
  };
}
function visibleViewport() {
  const visual = window.visualViewport;
  return {
    x: visual?.offsetLeft ?? 0,
    y: visual?.offsetTop ?? 0,
    width: visual?.width ?? document.documentElement.clientWidth,
    height: visual?.height ?? document.documentElement.clientHeight
  };
}
function position(anchorOrGetter, el, optionsOrGetter = {}, onAnchorHidden) {
  const read = () => typeof optionsOrGetter === "function" ? optionsOrGetter() : optionsOrGetter;
  const anchorOf = () => typeof anchorOrGetter === "function" ? anchorOrGetter() : anchorOrGetter;
  const resolve = (options) => ({
    side: options.side ?? "bottom",
    align: options.align ?? "start",
    sideOffset: Number(options.sideOffset ?? 4),
    alignOffset: Number(options.alignOffset ?? 0),
    collisionPadding: Number(options.collisionPadding ?? 8)
  });
  registerUninherited(roomVariables);
  Object.assign(el.style, {
    position: "fixed",
    inset: "auto",
    margin: "0",
    left: "0",
    top: "0"
  });
  const popup = createWriter(el);
  const style = getComputedStyle(el);
  let arrowWriter;
  let last = "";
  let insideAt = "";
  let placed = false;
  let renderedAnchor;
  let unwatched = false;
  let stopped = false;
  let watchedRoots = [];
  let unwatchRoots = () => {
  };
  let decided = false;
  let anchoring;
  let anchoredAt = { left: "0", top: "0" };
  let lastAnchorBox;
  const anchoredStyles = /* @__PURE__ */ new Set();
  function unanchor(at = { left: "0", top: "0" }) {
    if (anchoring) {
      unnameAnchor(anchoring.anchor);
    }
    anchoring = void 0;
    for (const name of anchoredStyles) {
      popup.style(name, "");
    }
    anchoredStyles.clear();
    last = "";
    popup.style("inset", "auto");
    popup.style("margin", "0");
    popup.style("left", at.left);
    popup.style("top", at.top);
  }
  function update() {
    if (stopped) {
      return false;
    }
    const options = read();
    const resolved = resolve(options);
    const arrowPadding = Number(options.arrowPadding ?? 6);
    const anchor = anchorOf();
    if (!anchor) {
      return false;
    }
    const node = "nodeType" in anchor ? anchor : void 0;
    const shown = node && renderedRect(node);
    if (node && placed && (!node.isConnected || !shown)) {
      if (anchoring) {
        unanchor(anchoredAt);
      }
      if (node.isConnected && renderedAnchor === node) {
        renderedAnchor = void 0;
        onAnchorHidden?.();
      }
      return false;
    }
    renderedAnchor = shown ? node : void 0;
    const around = node ? shadowRootsAround(node) : [];
    if (around.length !== watchedRoots.length || around.some((root, index) => root !== watchedRoots[index])) {
      unwatchRoots();
      watchedRoots = around;
      unwatchRoots = watchShadowRoots(around);
    }
    unwatched = !node && "getBoundingClientRect" in anchor;
    const viewport = visibleViewport();
    if (anchoring && (node !== anchoring.anchor || !fillsLayoutViewport(viewport))) {
      unanchor();
    }
    if (!decided) {
      decided = true;
      if (node && shown && anchorable(node, shown, el, style, viewport)) {
        anchoring = { anchor: node, name: nameAnchor(node) };
      } else {
        for (const name of leftoverStyles) {
          if (el.style.getPropertyValue(name)) {
            el.style.removeProperty(name);
          }
        }
      }
    } else if (anchoring) {
      nameAnchor(anchoring.anchor);
    }
    const first = !placed;
    const settles = first && entering.has(el);
    const transition = el.style.transition;
    if (first && !settles) {
      el.style.transition = "none";
    }
    const a = anchorRect(shown ?? anchor);
    const offsets = { width: el.offsetWidth, height: el.offsetHeight };
    const arrow = arrowOf(options);
    const arrowSize = arrow ? { width: arrow.offsetWidth, height: arrow.offsetHeight } : void 0;
    const surroundings = `${a.x},${a.y},${a.width},${a.height},${viewport.x},${viewport.y},${viewport.width},${viewport.height},${resolved.side},${resolved.align},${resolved.sideOffset},${resolved.alignOffset},${resolved.collisionPadding}`;
    const content = `${el.scrollWidth},${el.scrollHeight}`;
    const key = `${surroundings},${offsets.width},${offsets.height},${content},${arrowSize?.width ?? ""},${arrowSize?.height ?? ""},${arrowPadding}`;
    if (key === last && (!arrow || arrow === arrowWriter?.el)) {
      return false;
    }
    last = key;
    const inner = {
      left: el.clientLeft,
      top: el.clientTop,
      width: el.clientWidth,
      height: el.clientHeight
    };
    const rtl = style.direction === "rtl";
    const exact = exactSize(style, offsets);
    if (anchoring) {
      const side = physicalSide(resolved.side, rtl);
      const styles = anchorStyles(
        anchoring.name,
        side,
        physicalAlign(side, resolved.align, rtl),
        resolved,
        exact
      );
      for (const [name, value] of Object.entries(styles)) {
        anchoredStyles.add(name);
        popup.style(name, value);
      }
    }
    const box = untransformed(el.getBoundingClientRect(), exact, style);
    const { scale } = box;
    let size = {
      width: exact.width * scale.x,
      height: exact.height * scale.y
    };
    const placement2 = {
      ...resolved,
      inside: insideAt === surroundings,
      sideOffset: resolved.sideOffset * (isVertical(resolved.side) ? scale.y : scale.x),
      alignOffset: resolved.alignOffset * (isVertical(resolved.side) ? scale.x : scale.y),
      rtl
    };
    const anchorBox = { x: a.x, y: a.y, width: a.width, height: a.height };
    let result = computePlacement(anchorBox, size, viewport, placement2);
    const vertical = isVertical(result.side);
    const length = vertical ? "height" : "width";
    const room = vertical ? "--available-height" : "--available-width";
    const given = el.style.getPropertyValue(room);
    let outgrew = false;
    if (exact[length] >= parseFloat(given) - 1) {
      const larger = computePlacement(
        anchorBox,
        { ...size, [length]: size[length] + 1 },
        viewport,
        placement2
      );
      if (larger.side !== result.side) {
        const lengthScale = vertical ? scale.y : scale.x;
        el.style.setProperty(
          room,
          `${larger.available[length] / lengthScale}px`
        );
        const measured = exactSize(style, {
          width: el.offsetWidth,
          height: el.offsetHeight
        });
        el.style.setProperty(room, given);
        const grown = { ...size, [length]: measured[length] * lengthScale };
        const flipped = computePlacement(anchorBox, grown, viewport, placement2);
        if (flipped.side !== result.side) {
          size = grown;
          result = flipped;
          outgrew = true;
        }
      }
    }
    insideAt = result.inside ? surroundings : "";
    const previous = lastAnchorBox;
    lastAnchorBox = anchorBox;
    const near = (point) => Math.abs(box.x - point.x) <= 1 && Math.abs(box.y - point.y) <= 1;
    if (anchoring) {
      const caughtUp = near(result);
      const behind = !caughtUp && (outgrew || !!previous && near(computePlacement(previous, size, viewport, placement2)));
      if (!caughtUp && !behind) {
        unanchor();
        if (!settles) {
          el.style.transition = transition;
        }
        return update();
      }
      if (behind) {
        last = "";
      }
      anchoredAt = {
        left: `${parseFloat(style.left) + parseFloat(style.marginLeft)}px`,
        top: `${parseFloat(style.top) + parseFloat(style.marginTop)}px`
      };
    } else {
      const origin = {
        x: box.x - (parseFloat(style.left) || 0) * scale.x,
        y: box.y - (parseFloat(style.top) || 0) * scale.y
      };
      const ratio = el.ownerDocument.defaultView?.devicePixelRatio || 1;
      const snap = (value) => Math.round(value * ratio) / ratio;
      popup.style("left", `${snap((result.x - origin.x) / scale.x)}px`);
      popup.style("top", `${snap((result.y - origin.y) / scale.y)}px`);
    }
    const across = isVertical(result.side) ? scale.x : scale.y;
    if (first) {
      placed = true;
      if (!settles) {
        void style.left;
        el.style.transition = transition;
      }
    }
    popup.attribute("data-side", result.side);
    popup.attribute("data-align", result.align);
    popup.style("--available-height", `${result.available.height / scale.y}px`);
    popup.style("--available-width", `${result.available.width / scale.x}px`);
    popup.style("--anchor-width", `${a.width / scale.x}px`);
    popup.style("--anchor-height", `${a.height / scale.y}px`);
    const [originX, originY] = transformOrigin(
      result.side,
      result.align,
      rtl,
      a,
      size,
      result
    );
    popup.style(
      "--transform-origin",
      `${Math.round(originX / scale.x)}px ${Math.round(originY / scale.y)}px`
    );
    const paddingBox = {
      x: result.x + inner.left * scale.x,
      y: result.y + inner.top * scale.y,
      width: inner.width * scale.x,
      height: inner.height * scale.y
    };
    const edge = arrowOffset(a, paddingBox, result.side, arrowPadding * across);
    popup.style("--arrow-offset", `${Math.round(edge / across)}px`);
    if (arrow && arrowSize) {
      const box2 = { ...paddingBox, ...size };
      const length2 = {
        width: arrowSize.width * scale.x,
        height: arrowSize.height * scale.y
      };
      const placed2 = computeArrow(
        a,
        box2,
        length2,
        result.side,
        arrowPadding * across
      );
      const offset = Math.round(placed2.offset / across);
      if (arrowWriter?.el !== arrow) {
        arrowWriter = { el: arrow, write: createWriter(arrow) };
      }
      const { write } = arrowWriter;
      write.style("position", "absolute");
      write.style("left", isVertical(result.side) ? `${offset}px` : "");
      write.style("top", isVertical(result.side) ? "" : `${offset}px`);
      write.attribute("data-side", result.side);
      write.attribute("data-align", result.align);
      write.attribute("data-arrow-clamped", placed2.clamped ? "" : null);
    }
    return true;
  }
  let frame = 0;
  let still = 0;
  function loop() {
    frame = 0;
    still = update() ? 0 : still + 1;
    if (still < stillFrames || unwatched) {
      frame = requestAnimationFrame(loop);
    }
  }
  function wake() {
    still = 0;
    frame ||= requestAnimationFrame(loop);
  }
  const unwatch = watchMoves(wake, el);
  const slow = setInterval(() => frame || update() && wake(), slowCheck);
  update();
  wake();
  const stop = () => {
    cancelAnimationFrame(frame);
    clearInterval(slow);
    unwatch();
    unwatchRoots();
    watchedRoots = [];
    stopped = true;
  };
  const initial = read();
  let asked = optionsKey(initial);
  let askedArrow = arrowOf(initial);
  function follow() {
    const options = read();
    const next = optionsKey(options);
    const arrow = arrowOf(options);
    if (next === asked && arrow === askedArrow) {
      return;
    }
    asked = next;
    askedArrow = arrow;
    wake();
  }
  return Object.assign(stop, {
    follow,
    place() {
      placed = false;
      last = "";
      popup.reset();
      arrowWriter?.write.reset();
      update();
    }
  });
}
var leftoverStyles = [
  "position-anchor",
  "position-try-fallbacks",
  "position-visibility"
];
var arrowOf = (options) => typeof options.arrow === "function" ? options.arrow() : options.arrow;
var optionsKey = (options) => [
  options.side,
  options.align,
  options.sideOffset,
  options.alignOffset,
  options.collisionPadding,
  options.arrowPadding
].join();
function exactSize(style, offsets) {
  const px = (name) => parseFloat(style.getPropertyValue(name)) || 0;
  const edges = (start, end) => style.boxSizing === "border-box" ? 0 : px(`padding-${start}`) + px(`padding-${end}`) + px(`border-${start}-width`) + px(`border-${end}-width`);
  const width = parseFloat(style.width) + edges("left", "right");
  const height = parseFloat(style.height) + edges("top", "bottom");
  const exact = {
    width: Math.abs(width - offsets.width) < 1,
    height: Math.abs(height - offsets.height) < 1
  };
  return {
    width: exact.width ? width : offsets.width,
    height: exact.height ? height : offsets.height,
    exact
  };
}
var angle = (value) => {
  const number = parseFloat(value) || 0;
  if (value.endsWith("turn")) {
    return number * 2 * Math.PI;
  }
  if (value.endsWith("grad")) {
    return number * Math.PI / 200;
  }
  if (value.endsWith("rad")) {
    return number;
  }
  return number * Math.PI / 180;
};
var remainingScale = (shown, whole, exact = false) => whole > 0.01 && Math.abs(shown - whole) >= (exact ? 0.05 : 1) ? shown / whole : 1;
function untransformed(rect, size, style) {
  const hasTranslate = !!style.translate && style.translate !== "none";
  const hasRotate = !!style.rotate && style.rotate !== "none";
  const hasScale = !!style.scale && style.scale !== "none";
  const hasTransform = !!style.transform && style.transform !== "none";
  if (!hasTranslate && !hasRotate && !hasScale && !hasTransform) {
    return {
      x: rect.x,
      y: rect.y,
      scale: {
        x: remainingScale(rect.width, size.width, size.exact?.width),
        y: remainingScale(rect.height, size.height, size.exact?.height)
      }
    };
  }
  const [originX = 0, originY = 0] = style.transformOrigin.split(" ").map((part) => parseFloat(part) || 0);
  const length = (part, whole) => !part ? 0 : part.endsWith("%") ? parseFloat(part) / 100 * whole : parseFloat(part) || 0;
  const moves2 = hasTranslate ? style.translate.split(" ") : [];
  const moveX = length(moves2[0], size.width);
  const moveY = length(moves2[1], size.height);
  const turn = hasRotate ? style.rotate.split(" ") : [];
  const named2 = { x: [1, 0, 0], y: [0, 1, 0], z: [0, 0, 1] }[turn[0]];
  const [kx, ky, kz] = named2 ?? (turn.length === 4 ? turn.slice(0, 3).map(parseFloat) : [0, 0, 1]);
  const axis = Math.hypot(kx, ky, kz) || 1;
  const [ux, uy, uz] = [kx / axis, ky / axis, kz / axis];
  const radians = turn.length ? angle(turn[turn.length - 1]) : 0;
  const [cos, sin] = [Math.cos(radians), Math.sin(radians)];
  const r = [
    cos + (1 - cos) * ux * ux,
    (1 - cos) * ux * uy - sin * uz,
    (1 - cos) * ux * uy + sin * uz,
    cos + (1 - cos) * uy * uy
  ];
  const [scaleX = 1, scaleY = scaleX] = hasScale ? style.scale.split(" ").map(parseFloat) : [];
  const matrix = hasTransform ? /^matrix(3d)?\((.*)\)$/.exec(style.transform) : null;
  const m = matrix?.[2].split(",").map(parseFloat) ?? [];
  const [a, b, c, d, e, f, p, q, w] = !matrix ? [1, 0, 0, 1, 0, 0, 0, 0, 1] : matrix[1] ? [m[0], m[1], m[4], m[5], m[12], m[13], m[3], m[7], m[15]] : [...m, 0, 0, 1];
  const corner = (x, y) => {
    const [dx, dy] = [x - originX, y - originY];
    const depth = p * dx + q * dy + w || 1;
    const tx = scaleX * (a * dx + c * dy + e) / depth;
    const ty = scaleY * (b * dx + d * dy + f) / depth;
    return [
      originX + moveX + r[0] * tx + r[1] * ty,
      originY + moveY + r[2] * tx + r[3] * ty
    ];
  };
  const corners = [
    corner(0, 0),
    corner(size.width, 0),
    corner(0, size.height),
    corner(size.width, size.height)
  ];
  const xs = corners.map(([x]) => x);
  const ys = corners.map(([, y]) => y);
  const left = Math.min(...xs);
  const top = Math.min(...ys);
  const scale = {
    x: remainingScale(rect.width, Math.max(...xs) - left, size.exact?.width),
    y: remainingScale(rect.height, Math.max(...ys) - top, size.exact?.height)
  };
  return { x: rect.x - scale.x * left, y: rect.y - scale.y * top, scale };
}
function computeArrow(anchor, popup, arrow, side, padding) {
  const vertical = side === "top" || side === "bottom";
  const length = vertical ? arrow.width : arrow.height;
  const center = vertical ? anchor.x + anchor.width / 2 - popup.x : anchor.y + anchor.height / 2 - popup.y;
  const ideal = center - length / 2;
  const max = (vertical ? popup.width : popup.height) - length - padding;
  const offset = Math.max(padding, Math.min(ideal, max));
  return { offset: Math.round(offset), clamped: Math.abs(offset - ideal) > 0.5 };
}
function arrowOffset(anchor, box, side, padding) {
  const vertical = side === "top" || side === "bottom";
  const center = vertical ? anchor.x + anchor.width / 2 - box.x : anchor.y + anchor.height / 2 - box.y;
  const length = vertical ? box.width : box.height;
  return Math.round(
    Math.min(Math.max(center, padding), Math.max(padding, length - padding))
  );
}
function transformOrigin(side, align, rtl, a, size, point) {
  if (side === "top" || side === "bottom") {
    const start = rtl ? a.right - point.x : a.left - point.x;
    const end = rtl ? a.left - point.x : a.right - point.x;
    const x = align === "center" ? a.left + a.width / 2 - point.x : align === "start" ? start : end;
    if (point.inside) {
      return [x, side === "bottom" ? 0 : size.height];
    }
    return [x, (side === "bottom" ? a.bottom : a.top) - point.y];
  }
  const y = align === "center" ? a.top + a.height / 2 - point.y : align === "start" ? a.top - point.y : a.bottom - point.y;
  if (point.inside) {
    return [side === "right" ? 0 : size.width, y];
  }
  return [(side === "right" ? a.right : a.left) - point.x, y];
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/focus/collection.js
function moveIndex(index, step, count2, loop) {
  if (step === "first") {
    return 0;
  }
  if (step === "last") {
    return count2 - 1;
  }
  const next = index + step;
  if (loop) {
    return (next % count2 + count2) % count2;
  }
  return Math.max(0, Math.min(count2 - 1, next));
}
function scrollToShow(scroll, viewport, start, size, before = 0, after = 0) {
  if (start - before < scroll) {
    return Math.max(0, start - before);
  }
  if (start + size + after > scroll + viewport) {
    return Math.max(0, start + size + after - viewport);
  }
  return scroll;
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/focus/move-wait.js
function watchMoveWait(from, leave) {
  if (!isBrowser) {
    return () => {
    };
  }
  const doc = from?.ownerDocument ?? document;
  let watching2 = true;
  const stop = () => {
    watching2 = false;
    doc.removeEventListener("focusin", focusIn, true);
    doc.removeEventListener("focusout", focusOut, true);
    doc.removeEventListener("pointerdown", pressed, true);
    doc.removeEventListener("keydown", pressed, true);
  };
  const left = (target, event) => {
    if (watching2) {
      stop();
      leave(target, event);
    }
  };
  const focusIn = (event) => left(event.target, event);
  const pressed = (event) => left(null, event);
  const focusOut = (event) => {
    if (from && event.target === from && !event.relatedTarget) {
      queueMicrotask(() => {
        if (from.isConnected && doc.activeElement !== from) {
          left(null);
        }
      });
    }
  };
  doc.addEventListener("focusin", focusIn, true);
  doc.addEventListener("focusout", focusOut, true);
  doc.addEventListener("pointerdown", pressed, true);
  doc.addEventListener("keydown", pressed, true);
  return stop;
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/text/locale.js
function toLocale(tag) {
  try {
    return Intl.getCanonicalLocales(
      tag ? tag.split(/[.@]/)[0].replaceAll("_", "-") : []
    )[0];
  } catch {
  }
}
function userLocale() {
  if (typeof navigator === "undefined") {
    return void 0;
  }
  return toLocale(navigator.languages?.[0] ?? navigator.language);
}
function pageLocale(el) {
  if (typeof document === "undefined") {
    return void 0;
  }
  const lang = (el ?? document.documentElement).closest("[lang]")?.getAttribute("lang");
  return toLocale(lang) ?? userLocale();
}
function bindPageLocale(el, set) {
  const read = () => set(pageLocale(el) ?? null);
  if (el.isConnected) {
    read();
  } else {
    queueMicrotask(read);
  }
}
var localeOf = (state) => state.locale ?? state.pageLocale ?? "en-US";

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/text/match.js
var latinLetters = "abcdefghijklmnopqrstuvwxyz";
var diacritics = /\p{Diacritic}/gu;
var latin = /\p{Script=Latin}/u;
var ascii = /^[\u0000-\u007f]*$/;
var specialCase = /^(tr|az|lt)\b/i;
function createFolder(locale) {
  const collator = new Intl.Collator(locale, {
    sensitivity: "base",
    usage: "search"
  });
  const lower = specialCase.test(locale ?? "") ? (text) => text.toLocaleLowerCase(locale) : (text) => text.toLowerCase();
  const chars = /* @__PURE__ */ new Map();
  const texts = /* @__PURE__ */ new Map();
  function foldChar(char) {
    let folded = chars.get(char);
    if (folded !== void 0) {
      return folded;
    }
    const lowered = lower(char);
    if (char < "\x80") {
      chars.set(char, lowered);
      return lowered;
    }
    const stripped = lower(char.normalize("NFD").replace(diacritics, ""));
    if (stripped.length === char.length && stripped !== lowered && collator.compare(char, stripped) === 0) {
      folded = stripped;
    } else if (latin.test(char)) {
      folded = [...latinLetters].find(
        (letter) => collator.compare(char, letter) === 0
      );
    }
    folded ??= lowered.length === char.length ? lowered : char;
    chars.set(char, folded);
    return folded;
  }
  function fold(text) {
    let folded = texts.get(text);
    if (folded !== void 0) {
      return folded;
    }
    if (ascii.test(text)) {
      folded = lower(text);
    } else {
      folded = "";
      for (const char of text) {
        folded += foldChar(char);
      }
    }
    if (texts.size > 5e4) {
      texts.clear();
    }
    texts.set(text, folded);
    return folded;
  }
  return { locale, fold };
}
var folder;
var folderVersion = 0;
var watching = false;
function userFolder() {
  if (folder) {
    return folder;
  }
  if (!watching && typeof window !== "undefined" && typeof window.addEventListener === "function") {
    watching = true;
    window.addEventListener("languagechange", () => {
      folderVersion++;
      folder = void 0;
    });
  }
  folderVersion++;
  return folder = createFolder(userLocale());
}
var foldText = (text) => (folder ?? userFolder()).fold(text);
function leadingSpaces(text) {
  let index = 0;
  while (index < text.length && text.charCodeAt(index) <= 32) {
    index++;
  }
  return index;
}
var separatorTable = /* @__PURE__ */ (() => {
  const table = new Uint8Array(128);
  for (const char of " -_/.:,()[]@#") {
    table[char.charCodeAt(0)] = 1;
  }
  return table;
})();
var startsWord = (text, index) => index === 0 || separatorTable[text.charCodeAt(index - 1)] === 1;
function matchRanges(text, query, mode) {
  const needle = foldText(query.trim());
  if (!needle) {
    return [];
  }
  const haystack = foldText(text);
  const index = haystack.indexOf(needle);
  if (mode === "startsWith") {
    const start = leadingSpaces(haystack);
    return haystack.startsWith(needle, start) ? [{ start, end: start + needle.length }] : [];
  }
  if (index !== -1) {
    const start = mode === "fuzzy" ? wordStart(haystack, needle, index) : index;
    return [{ start, end: start + needle.length }];
  }
  return mode === "fuzzy" ? letterRanges(haystack, needle) : [];
}
function wordStart(haystack, needle, first) {
  for (let index = first; index !== -1; index = haystack.indexOf(needle, index + 1)) {
    if (startsWord(haystack, index)) {
      return index;
    }
  }
  return first;
}
function letterRanges(haystack, needle) {
  const ranges = [];
  let position2 = 0;
  for (const char of needle) {
    if (char === " ") {
      continue;
    }
    const found2 = haystack.indexOf(char, position2);
    if (found2 === -1) {
      return [];
    }
    const last = ranges.at(-1);
    if (last && last.end === found2) {
      last.end = found2 + 1;
    } else {
      ranges.push({ start: found2, end: found2 + 1 });
    }
    position2 = found2 + 1;
  }
  return ranges;
}
function matchSegments(text, ranges) {
  if (!ranges.length) {
    return [{ text, match: false }];
  }
  const segments = [];
  let position2 = 0;
  for (const { start, end } of ranges) {
    if (start > position2) {
      segments.push({ text: text.slice(position2, start), match: false });
    }
    segments.push({ text: text.slice(start, end), match: true });
    position2 = end;
  }
  if (position2 < text.length) {
    segments.push({ text: text.slice(position2), match: false });
  }
  return segments;
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/text/typeahead.js
function normalize(text) {
  const folded = foldText(text);
  const length = folded.length;
  if (!length) {
    return folded;
  }
  const first = folded.charCodeAt(0);
  const last = folded.charCodeAt(length - 1);
  if (first > 32 && first < 127 && last > 32 && last < 127) {
    return folded;
  }
  return folded.trim();
}
function isTypeaheadKey(event) {
  return event.key.length === 1 && !event.ctrlKey && !event.metaKey && !event.altKey;
}
function collectText(node) {
  let text = "";
  for (let child = node.firstChild; child; child = child.nextSibling) {
    if (child.nodeType === 3) {
      text += child.nodeValue;
    } else if (child.nodeType === 1) {
      const element2 = child;
      if (element2.hasAttribute("hidden") || element2.hasAttribute("aria-hidden") && element2.getAttribute("aria-hidden") === "true") {
        continue;
      }
      text += element2.firstElementChild ? collectText(element2) : element2.textContent ?? "";
    }
  }
  return text;
}
function textOf(el) {
  if (el.hasAttribute("aria-hidden") && el.getAttribute("aria-hidden") === "true") {
    return "";
  }
  if (!el.firstElementChild) {
    return el.textContent ?? "";
  }
  return collectText(el);
}
function labelOf(el) {
  const text = textOf(el).replace(/\s+/g, " ").trim();
  return text || (el.getAttribute("aria-label") ?? "");
}
function searchStart(current, query) {
  return query.length === 1 ? current + 1 : Math.max(current, 0);
}
function createTypeahead(timeout = 500) {
  let query = "";
  let lastKey = "";
  let stepping = false;
  let timer;
  function reset() {
    query = "";
    lastKey = "";
    stepping = false;
    clearTimeout(timer);
  }
  function scan(labels, prefix, start) {
    const count2 = labels.length;
    for (let step = 0; step < count2; step++) {
      const index = ((start + step) % count2 + count2) % count2;
      if (normalize(labels[index]).startsWith(prefix)) {
        return index;
      }
    }
    return -1;
  }
  function search(key, labels, current) {
    if (key.length !== 1 || key === " " && !query) {
      return -1;
    }
    clearTimeout(timer);
    timer = setTimeout(reset, timeout);
    const char = normalize(key) || key;
    stepping = char === lastKey && (stepping || query.length === 1);
    lastKey = char;
    query += char;
    if (stepping) {
      const whole = scan(labels, query, Math.max(current, 0));
      return whole !== -1 ? whole : scan(labels, char, searchStart(current, char));
    }
    return scan(labels, query, searchStart(current, query));
  }
  return Object.assign(search, { reset, active: () => query.length > 0 });
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/lists/listbox-engine.js
function toListItem(entry) {
  return typeof entry === "string" ? { value: entry, label: entry } : entry;
}
var isGroup = (entry) => typeof entry === "object" && "type" in entry && entry.type === "group";
var isSeparator = (entry) => typeof entry === "object" && "type" in entry && entry.type === "separator";
function capData(data, maxVisible) {
  const result = [];
  let left = maxVisible;
  let cut = false;
  for (const entry of data) {
    if (left <= 0) {
      cut = true;
      break;
    }
    if (isGroup(entry)) {
      const items = entry.items.slice(0, left);
      left -= items.length;
      cut ||= items.length < entry.items.length;
      result.push(cut ? { ...entry, items } : entry);
    } else {
      result.push(entry);
      left -= isSeparator(entry) ? 0 : 1;
    }
  }
  if (!cut) {
    return data;
  }
  while (result.length && isSeparator(result[result.length - 1])) {
    result.pop();
  }
  return result;
}
function flattenData(data, toKey) {
  const entries = [];
  for (let index = 0; index < data.length; index++) {
    const entry = data[index];
    if (isSeparator(entry)) {
      continue;
    }
    if (isGroup(entry)) {
      const group = `group-${index}`;
      for (let childIndex = 0; childIndex < entry.items.length; childIndex++) {
        entries.push(entryOf(toListItem(entry.items[childIndex]), toKey, group));
      }
      continue;
    }
    entries.push(entryOf(toListItem(entry), toKey));
  }
  return entries;
}
function entryOf(item, toKey, group) {
  return {
    key: toKey(item.value),
    value: item.value,
    label: item.label,
    keywords: item.keywords,
    disabled: !!item.disabled,
    group
  };
}
function revealInList(el, stop) {
  for (let node = el.parentElement; node; node = node.parentElement) {
    const style = getComputedStyle(node);
    if (/(auto|scroll)/.test(style.overflowY) && node.scrollHeight > node.clientHeight) {
      const box = node.getBoundingClientRect();
      const layout = node.offsetHeight;
      const scale = layout > 0 && box.height > 0 && Math.abs(layout - box.height) > 0.5 ? layout / box.height : 1;
      const top = (el.getBoundingClientRect().top - box.top) * scale - node.clientTop + node.scrollTop;
      const before = parseFloat(style.scrollPaddingTop) || 0;
      const after = parseFloat(style.scrollPaddingBottom) || 0;
      const shown = scrollToShow(
        node.scrollTop,
        node.clientHeight,
        top,
        el.offsetHeight,
        before,
        after
      );
      const scrollTop = Math.min(shown, node.scrollHeight - node.clientHeight);
      if (scrollTop !== node.scrollTop) {
        node.scrollTop = scrollTop;
      }
      return;
    }
    if (node === stop) {
      return;
    }
  }
}
function createListboxEngine(config, filtering2) {
  const { store } = config;
  const focusMode = typeof config.focus === "function" ? config.focus : () => config.focus;
  const registry2 = createOrder();
  const known = /* @__PURE__ */ new Map();
  const typeahead = createTypeahead();
  const pinned = /* @__PURE__ */ new Set();
  let dataMemo;
  let emptyMemo;
  let visibleMemo;
  let composedMemo;
  let labelsVersion = 0;
  let mountsVersion = 0;
  const toLiveEntry = (item, group) => {
    const key = config.toKey(item.value);
    const baseDisabled = !!item.disabled;
    return {
      key,
      value: item.value,
      label: item.label,
      keywords: item.keywords,
      get disabled() {
        return baseDisabled || !!registry2.get(key)?.meta().disabled;
      },
      group
    };
  };
  function flatten(items) {
    const flat = [];
    for (let index = 0; index < items.length; index++) {
      const entry = items[index];
      if (isSeparator(entry)) {
        continue;
      }
      if (isGroup(entry)) {
        const group = `group-${index}`;
        for (let childIndex = 0; childIndex < entry.items.length; childIndex++) {
          flat.push(toLiveEntry(toListItem(entry.items[childIndex]), group));
        }
        continue;
      }
      flat.push(toLiveEntry(toListItem(entry)));
    }
    return flat;
  }
  const memoOf = (items, memo) => {
    if (memo?.data === items) {
      return memo;
    }
    const flat = flatten(items);
    const byKey = /* @__PURE__ */ new Map();
    for (let index = 0; index < flat.length; index++) {
      byKey.set(flat[index].key, flat[index]);
    }
    return {
      data: items,
      flat,
      byKey
    };
  };
  let indexedList;
  let indexedKeys;
  function indexOf(list, key) {
    if (indexedList !== list) {
      indexedList = list;
      indexedKeys = /* @__PURE__ */ new Map();
      for (let index = 0; index < list.length; index++) {
        const itemKey2 = list[index].key;
        if (!indexedKeys.has(itemKey2)) {
          indexedKeys.set(itemKey2, index);
        }
      }
    }
    return indexedKeys.get(key) ?? -1;
  }
  function data() {
    const items = config.items();
    if (!items) {
      return void 0;
    }
    return dataMemo = memoOf(items, dataMemo);
  }
  function emptySource() {
    const items = config.emptyItems?.();
    return items && (emptyMemo = memoOf(items, emptyMemo));
  }
  function emptyData() {
    if (!config.items() || !(config.showEmpty?.() ?? !config.query().trim())) {
      return void 0;
    }
    return emptySource();
  }
  function dataEntry(key) {
    return data()?.byKey.get(key) ?? emptySource()?.byKey.get(key);
  }
  function visibleData() {
    const source = emptyData() ?? data();
    if (!source) {
      return void 0;
    }
    const query = config.query();
    const filter = config.filter();
    const rank = config.rank?.() ?? false;
    const maxVisible = config.maxVisible?.();
    if (visibleMemo?.data !== source.data || visibleMemo.query !== query || visibleMemo.filter !== filter || visibleMemo.rank !== rank || visibleMemo.maxVisible !== maxVisible) {
      const filtered = filtering2.data(source.data, query, filter, { rank });
      const list = maxVisible === void 0 ? filtered : capData(filtered, Math.max(0, maxVisible));
      visibleMemo = {
        data: source.data,
        query,
        filter,
        rank,
        maxVisible,
        list,
        flat: list === source.data ? source.flat : flatten(list)
      };
    }
    return visibleMemo;
  }
  function matchingKeys() {
    const visible = config.query().trim() || config.maxVisible?.() !== void 0 ? visibleData() : void 0;
    return visible && (visible.keys ??= new Set(visible.flat.map(({ key }) => key)));
  }
  const dataShows = (key, keys = matchingKeys()) => !keys || keys.has(key) || !dataEntry(key);
  function warnIfShared(key, el) {
    const other = registry2.get(key)?.el;
    if (!other || other === el || !other.isConnected) {
      return;
    }
    const slot = el.getAttribute("data-slot") ?? "";
    warn(
      `Two items have the value "${key}". Give each item its own value, or arrow keys skip one and choosing it picks the other.`,
      { component: slot.replace(/-item$/, "") || "listbox" }
    );
  }
  function liveLabel(key, registered2) {
    const meta = registered2.meta();
    const label = meta.label ?? labelOf(registered2.el);
    if (meta.pinned) {
      return label;
    }
    const previous = known.get(key);
    if (previous?.label !== label) {
      known.set(key, { ...previous, label, value: meta.value });
      labelsVersion++;
    }
    return label;
  }
  function registeredEntry(key, registered2) {
    const meta = registered2.meta();
    return {
      key,
      value: meta.value,
      label: liveLabel(key, registered2),
      keywords: meta.keywords,
      // Read live, since the list is cached while an item's props change.
      get disabled() {
        return !!registered2.meta().disabled;
      },
      group: meta.group,
      pinned: meta.pinned
    };
  }
  const asked = /* @__PURE__ */ new Map();
  const indexed = /* @__PURE__ */ new Set();
  const hid = /* @__PURE__ */ new Set();
  const shows = (key, meta) => data() ? dataShows(key) : composedMatches(key, meta);
  function matches2(key, meta) {
    asked.set(key, meta);
    if (meta.index !== void 0) {
      indexed.add(key);
    } else if (indexed.size) {
      indexed.delete(key);
    }
    const shown2 = shows(key, meta);
    if (!shown2) {
      hid.add(key);
    } else if (hid.size) {
      hid.delete(key);
    }
    return shown2;
  }
  function composedMatches(key, meta) {
    const registered2 = registry2.get(key);
    const label = meta.label ?? (registered2 ? liveLabel(key, registered2) : known.get(key)?.label || (typeof meta.value === "string" ? meta.value : ""));
    return filtering2.matches(
      { value: meta.value, label, keywords: meta.keywords },
      config.query(),
      config.filter()
    );
  }
  function dataEntries(flat) {
    if (!pinned.size) {
      return flat;
    }
    const first = flat.length ? registry2.get(flat[0].key)?.el : void 0;
    const before = [];
    const after = [];
    for (const key of pinned) {
      const registered2 = registry2.get(key);
      if (!registered2?.el.isConnected) {
        continue;
      }
      const precedes = !!first?.isConnected && isAfter(registered2.el, first);
      (precedes ? before : after).push(registeredEntry(key, registered2));
    }
    return before.length || after.length ? [...before, ...flat, ...after] : flat;
  }
  function composedEntries() {
    const list = registry2.list();
    const query = config.query();
    const filter = config.filter();
    if (composedMemo?.order === list && composedMemo.query === query && composedMemo.filter === filter && composedMemo.version === labelsVersion) {
      return composedMemo.list;
    }
    const activeFilter = filter !== false && filter !== void 0 && !!query.trim();
    const result = [];
    for (let index = 0; index < list.length; index++) {
      const registered2 = list[index];
      const entry = registeredEntry(registered2.key, registered2);
      if (!activeFilter || entry.pinned || filtering2.matches(
        { value: entry.value, label: entry.label, keywords: entry.keywords },
        query,
        filter
      )) {
        result.push(entry);
      }
    }
    composedMemo = {
      order: list,
      query,
      filter,
      version: labelsVersion,
      list: result
    };
    return result;
  }
  function entries() {
    const visible = visibleData();
    if (visible) {
      return dataEntries(visible.flat);
    }
    return composedEntries();
  }
  const disabled = (entry) => entry.disabled || !!config.blocked?.(entry);
  function find(key) {
    if (key === null) {
      return void 0;
    }
    const fromData = dataEntry(key);
    if (fromData) {
      return fromData;
    }
    const registered2 = registry2.get(key);
    if (registered2) {
      return registeredEntry(key, registered2);
    }
    const remembered = known.get(key);
    if (remembered) {
      return {
        key,
        value: remembered.value,
        label: remembered.label,
        disabled: false
      };
    }
  }
  let frame = 0;
  function reveal(el, focus, rerendering = false) {
    if (focusMode() === "real" && focus && config.active()) {
      el.focus({ preventScroll: true });
    }
    if (config.keepInView?.() === false) {
      return;
    }
    if (rerendering && typeof requestAnimationFrame === "function") {
      frame ||= requestAnimationFrame(() => {
        frame = 0;
        const key = store.get().highlighted;
        const current = key === null ? void 0 : registry2.get(key)?.el;
        if (current?.isConnected) {
          reveal(current, false);
        }
      });
      return;
    }
    revealInList(el, (config.scrollRoot ?? config.container)?.());
  }
  let shown = null;
  let listedQuery;
  let listedItems;
  function highlight(key, { focus = true, event } = {}) {
    store.set({ highlighted: key });
    if (config.onHighlight || config.onLastReached) {
      const list = entries();
      const index = key === null ? -1 : indexOf(list, key);
      config.onHighlight?.(key, index, event);
      if (config.onLastReached && index !== -1) {
        let last = list.length - 1;
        if (config.skipDisabled) {
          while (last > 0 && list[last].disabled) {
            last--;
          }
        }
        if (index === last) {
          config.onLastReached();
        }
      }
    }
    if (key === null) {
      return;
    }
    const el = registry2.get(key)?.el;
    if (el?.isConnected) {
      shown = key;
      const query = config.query();
      const items = config.items();
      const rerendering = query !== listedQuery || items !== listedItems;
      listedQuery = query;
      listedItems = items;
      reveal(el, focus, rerendering);
    }
  }
  function stepKey(step, { loop = config.loop() && Math.abs(Number(step)) === 1 } = {}) {
    const all = entries();
    const count2 = all.length;
    if (!count2) {
      return void 0;
    }
    const current = store.get().highlighted;
    if (!config.skipDisabled) {
      const index2 = current === null ? -1 : indexOf(all, current);
      if (index2 !== -1 || typeof step !== "number") {
        return all[moveIndex(index2, step, count2, loop)].key;
      }
      return all[step > 0 ? 0 : count2 - 1].key;
    }
    if (step === "first") {
      for (let index2 = 0; index2 < count2; index2++) {
        if (!all[index2].disabled) {
          return all[index2].key;
        }
      }
      return void 0;
    }
    if (step === "last") {
      for (let index2 = count2 - 1; index2 >= 0; index2--) {
        if (!all[index2].disabled) {
          return all[index2].key;
        }
      }
      return void 0;
    }
    const currentIndex = current === null ? -1 : indexOf(all, current);
    if (currentIndex === -1) {
      if (step > 0) {
        for (let index2 = 0; index2 < count2; index2++) {
          if (!all[index2].disabled) {
            return all[index2].key;
          }
        }
      } else {
        for (let index2 = count2 - 1; index2 >= 0; index2--) {
          if (!all[index2].disabled) {
            return all[index2].key;
          }
        }
      }
      return void 0;
    }
    if (step === 1) {
      for (let index2 = currentIndex + 1; index2 < count2; index2++) {
        if (!all[index2].disabled) {
          return all[index2].key;
        }
      }
      if (loop) {
        for (let index2 = 0; index2 <= currentIndex; index2++) {
          if (!all[index2].disabled) {
            return all[index2].key;
          }
        }
        return void 0;
      }
      if (!all[currentIndex].disabled) {
        return all[currentIndex].key;
      }
      for (let index2 = 0; index2 < currentIndex; index2++) {
        if (!all[index2].disabled) {
          return all[currentIndex].key;
        }
      }
      return void 0;
    }
    if (step === -1) {
      for (let index2 = currentIndex - 1; index2 >= 0; index2--) {
        if (!all[index2].disabled) {
          return all[index2].key;
        }
      }
      if (loop) {
        for (let index2 = count2 - 1; index2 >= currentIndex; index2--) {
          if (!all[index2].disabled) {
            return all[index2].key;
          }
        }
        return void 0;
      }
      if (!all[currentIndex].disabled) {
        return all[currentIndex].key;
      }
      for (let index2 = currentIndex + 1; index2 < count2; index2++) {
        if (!all[index2].disabled) {
          return all[currentIndex].key;
        }
      }
      return void 0;
    }
    const list = [];
    let index = -1;
    let before = 0;
    for (let i = 0; i < count2; i++) {
      if (!all[i].disabled) {
        if (i === currentIndex) {
          index = list.length;
        } else if (i < currentIndex) {
          before++;
        }
        list.push(all[i]);
      }
    }
    if (!list.length) {
      return void 0;
    }
    if (index !== -1) {
      return list[moveIndex(index, step, list.length, loop)].key;
    }
    if (!loop && before === (step > 0 ? list.length : 0)) {
      return all[currentIndex].key;
    }
    return list[moveIndex(step > 0 ? before - 1 : before, step, list.length, loop)].key;
  }
  function move(step, event) {
    const key = stepKey(step);
    if (key !== void 0) {
      highlight(key, { event });
    }
  }
  function search(char, from) {
    const list = entries().filter((entry) => !entry.pinned);
    const found2 = typeahead(
      char,
      list.map((entry) => disabled(entry) ? "" : entry.label),
      list.findIndex((entry) => entry.key === from)
    );
    return found2 === -1 ? void 0 : list[found2];
  }
  function focusLost2(el) {
    const doc = el.ownerDocument;
    return !doc.activeElement || doc.activeElement === doc.body;
  }
  let moves2;
  let observedParents;
  function observeParent(parent) {
    if (typeof MutationObserver === "undefined") {
      return;
    }
    if (!moves2) {
      moves2 = new MutationObserver(moved);
    }
    if (!observedParents) {
      observedParents = /* @__PURE__ */ new WeakSet();
    }
    if (!observedParents.has(parent)) {
      observedParents.add(parent);
      moves2.observe(parent, { childList: true });
    }
  }
  function moved() {
    const key = store.get().highlighted;
    const el = key === null ? void 0 : registry2.get(key)?.el;
    if (el?.isConnected && focusLost2(el)) {
      reveal(el, true);
    }
  }
  let pendingMounts;
  let pendingLeaves;
  function flushMounts() {
    const batch = pendingMounts;
    pendingMounts = void 0;
    if (!batch) {
      return;
    }
    for (let index = 0; index < batch.length; index++) {
      const entry = batch[index];
      if (registry2.get(entry.key) !== entry || !entry.el.isConnected) {
        continue;
      }
      liveLabel(entry.key, entry);
      if (store.get().highlighted === entry.key && shown !== entry.key) {
        shown = entry.key;
        reveal(entry.el, false);
      }
      if (entry.el.parentNode) {
        observeParent(entry.el.parentNode);
      }
    }
  }
  function flushLeaves() {
    const batch = pendingLeaves;
    pendingLeaves = void 0;
    if (!batch) {
      return;
    }
    for (let index = 0; index < batch.length; index++) {
      left(batch[index][0], batch[index][1]);
    }
  }
  let unwatchReturn;
  config.onDestroy?.(() => unwatchReturn?.());
  function focusWhenMounted(key, el) {
    const shouldFocus = () => store.get().highlighted === key && config.active();
    if (focusMode() !== "real" || !shouldFocus() || el.ownerDocument.activeElement === el) {
      return;
    }
    queueMicrotask(() => {
      if (shouldFocus() && el.isConnected) {
        unwatchReturn?.();
        reveal(el, true);
      }
    });
  }
  function register2(key, el, meta) {
    mountsVersion++;
    if (dev) {
      warnIfShared(key, el);
    }
    if (listedQuery === void 0) {
      listedQuery = config.query();
      listedItems = config.items();
    }
    const entry = { key, el, meta };
    const remove = registry2.add(entry);
    const current = meta();
    if (current.index !== void 0) {
      indexed.add(key);
    }
    if (current.pinned) {
      pinned.add(key);
    } else {
      const previous = known.get(key);
      if (current.label !== void 0 && previous?.label !== current.label) {
        labelsVersion++;
      }
      known.set(key, {
        ...previous,
        label: current.label ?? previous?.label ?? "",
        value: current.value,
        keywords: current.keywords,
        group: current.group
      });
    }
    if (!pendingMounts) {
      pendingMounts = [entry];
      queueMicrotask(flushMounts);
    } else {
      pendingMounts.push(entry);
    }
    config.onRegister?.(key);
    focusWhenMounted(key, el);
    return () => {
      if (registry2.get(key) !== entry) {
        return;
      }
      remove();
      mountsVersion++;
      pinned.delete(key);
      if (!registry2.size()) {
        moves2?.disconnect();
        observedParents = void 0;
      }
      config.onRegister?.(key);
      if (!pendingLeaves) {
        pendingLeaves = [[key, el]];
        queueMicrotask(flushLeaves);
      } else {
        pendingLeaves.push([key, el]);
      }
    };
  }
  function left(key, el) {
    if (registry2.get(key) || store.get().highlighted !== key) {
      return;
    }
    const lost = focusMode() === "real" && config.active() && focusLost2(el);
    if (dataEntry(key)) {
      if (lost) {
        awaitReturn(key, el);
      }
      return;
    }
    store.set({ highlighted: null });
    config.onHighlight?.(null, -1);
    if (lost) {
      config.container?.()?.focus({ preventScroll: true });
    }
  }
  function awaitReturn(key, el) {
    unwatchReturn?.();
    unwatchReturn = watchMoveWait(el, () => {
      unwatchReturn = void 0;
      if (store.get().highlighted === key) {
        store.set({ highlighted: null });
        config.onHighlight?.(null, -1);
      }
    });
  }
  return {
    entries,
    visibleData,
    // Every data item, whatever the query. Undefined for composed items.
    dataItems: () => data()?.flat,
    find,
    disabled,
    // Whether an item is disabled by itself, which keys and the pointer pass
    // over. A `blocked` item can't be chosen but stays reachable.
    isItemDisabled: (key) => !!find(key)?.disabled,
    highlight,
    move,
    stepKey,
    // The first item that can be chosen, for highlighting the best match.
    firstEnabled: () => entries().find((entry) => !entry.pinned && !disabled(entry))?.key,
    search,
    register: register2,
    typing: () => typeahead.active(),
    resetTyping: () => typeahead.reset(),
    // The label of an item, from data, a mounted item, or one that was mounted before.
    labelOf(key) {
      const fromData = dataEntry(key);
      if (fromData) {
        return fromData.label;
      }
      const registered2 = registry2.get(key);
      if (registered2) {
        return liveLabel(key, registered2);
      }
      return known.get(key)?.label;
    },
    valueOf(key) {
      const fromData = dataEntry(key);
      if (fromData) {
        return fromData.value;
      }
      return registry2.get(key)?.meta().value ?? known.get(key)?.value;
    },
    matches: matches2,
    // What each item shows from the list as a whole: "-" while hidden, the
    // list's size when placed by `index`, then `more` (like "s" when selected).
    // Empty entries are omitted so unchanged items stay absent.
    listing(more, selectedKeys2, previous) {
      const keys = data() ? matchingKeys() : void 0;
      const filtering22 = !!keys || !data() && !!config.query().trim();
      if (!filtering22 && (!more || selectedKeys2 !== void 0)) {
        if (!indexed.size && (!selectedKeys2 || !selectedKeys2.length)) {
          return emptyListing;
        }
        const listing2 = {};
        if (indexed.size) {
          const size2 = String(entries().length);
          const selected = selectedKeys2?.length ? new Set(selectedKeys2) : void 0;
          for (const key of indexed) {
            const meta = asked.get(key) ?? registry2.get(key)?.meta();
            if (meta?.index !== void 0) {
              listing2[key] = selected?.has(key) ? `${size2}s` : size2;
            } else {
              indexed.delete(key);
            }
          }
        }
        if (selectedKeys2) {
          for (let index = 0; index < selectedKeys2.length; index++) {
            const key = selectedKeys2[index];
            if (typeof listing2[key] !== "string") {
              listing2[key] = "s";
            }
          }
        }
        return listing2;
      }
      const listing = {};
      const seen = /* @__PURE__ */ new Set();
      let size;
      const shown2 = filtering22 && !keys ? new Set(composedEntries().map((entry) => entry.key)) : void 0;
      const add = (key, item, latest) => {
        if (seen.has(key)) {
          return;
        }
        seen.add(key);
        const registered2 = registry2.get(key);
        const meta = latest ? item : registered2?.meta() ?? item;
        const matched = keys ? dataShows(key, keys) : !shown2 || shown2.has(key) || !registered2?.el.isConnected && composedMatches(key, meta);
        let entry = matched ? "" : "-";
        if (meta.index !== void 0) {
          entry += size ??= entries().length;
        }
        if (more) {
          entry += more(key, meta.value);
        }
        if (entry || hid.size && hid.delete(key) && typeof previous?.[key] !== "string") {
          listing[key] = entry;
        }
      };
      for (const [key, item] of asked) {
        add(key, item, true);
      }
      for (const [key, item] of known) {
        add(key, item, false);
      }
      const items = data()?.flat;
      if (items) {
        for (let index = 0; index < items.length; index++) {
          const entry = items[index];
          add(entry.key, entry, false);
        }
      }
      const emptyItems = emptySource()?.flat;
      if (emptyItems) {
        for (let index = 0; index < emptyItems.length; index++) {
          const entry = emptyItems[index];
          add(entry.key, entry, false);
        }
      }
      return listing;
    },
    // Everything the listing depends on besides a component's own state, like
    // the selected value. The listing changes only when one of these does. A
    // data list's entries don't depend on which items are mounted or on their
    // labels, only on its pinned items, which count toward its size. So rows
    // scrolling into a virtualized list don't make it list every item again.
    listingInputs: () => [
      config.items() ? pinned.size : mountsVersion,
      config.items() ? 0 : labelsVersion,
      config.query(),
      config.filter(),
      config.items(),
      config.emptyItems?.(),
      config.showEmpty?.(),
      config.rank?.(),
      config.maxVisible?.()
    ],
    // The keys of the items that match and can be chosen, in one group or in
    // all, leaving out pinned entries. For selecting all of them at once.
    selectable(group) {
      const keys = [];
      for (const entry of entries()) {
        if (entry.pinned || entry.disabled) {
          continue;
        }
        if (group !== void 0 && (registry2.get(entry.key)?.meta().group ?? entry.group) !== group) {
          continue;
        }
        keys.push(entry.key);
      }
      return keys;
    },
    // How many items match, leaving out pinned entries like a create option.
    count() {
      let count2 = 0;
      for (const entry of entries()) {
        if (!entry.pinned) {
          count2++;
        }
      }
      return count2;
    },
    // Whether any item of a composed group matches.
    groupMatches(group) {
      if (data() || !config.query().trim()) {
        return true;
      }
      return registry2.list().some(
        (registered2) => registered2.meta().group === group && composedMatches(registered2.key, registered2.meta())
      );
    },
    element: (key) => registry2.get(key)?.el,
    // Counts every label change, so a part showing a label can re-render.
    labelsVersion: () => labelsVersion,
    // Remembers a label, like the one an item had when it was chosen.
    remember(key, label, value, keywords) {
      const current = known.get(key);
      const words = current?.keywords;
      const sameText = current?.label === label && (!keywords || words?.length === keywords.length && keywords.every((word, index) => word === words[index]));
      if (current && sameText) {
        if (current.value !== value) {
          known.set(key, { ...current, value });
        }
        return;
      }
      known.set(key, {
        ...current,
        label,
        value,
        ...keywords && { keywords }
      });
      labelsVersion++;
    }
  };
}
var emptyListing = Object.freeze({});

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/lists/listbox.js
function textMatchesNeedle(text, needle, mode) {
  const haystack = foldText(text);
  return mode === "startsWith" ? haystack.startsWith(needle, leadingSpaces(haystack)) : haystack.includes(needle);
}
function itemMatchesNeedle(item, needle, mode) {
  if (textMatchesNeedle(item.label, needle, mode)) {
    return true;
  }
  const keywords = item.keywords;
  if (keywords) {
    for (let index = 0; index < keywords.length; index++) {
      if (textMatchesNeedle(keywords[index], needle, mode)) {
        return true;
      }
    }
  }
  return false;
}
function itemScore(item, query, filter) {
  if (filter === false || filter === void 0 || !query.trim()) {
    return 1;
  }
  if (typeof filter === "function") {
    const result = filter(item, query);
    return typeof result === "number" ? Math.max(0, result) : result ? 1 : 0;
  }
  const needle = foldText(query.trim());
  return !needle || itemMatchesNeedle(item, needle, filter) ? 1 : 0;
}
function itemMatches(item, query, filter) {
  return itemScore(item, query, filter) > 0;
}
function filterData(data, query, filter, { rank = false } = {}) {
  if (filter === false || filter === void 0) {
    return data;
  }
  const trimmed = query.trim();
  if (!trimmed) {
    return data;
  }
  if (rank) {
    return rankData(data, query, trimmed, filter);
  }
  const needle = typeof filter === "function" ? "" : foldText(trimmed);
  if (typeof filter !== "function" && !needle) {
    return data;
  }
  const matchesEntry = (entry) => {
    if (typeof filter === "function") {
      const result2 = filter(toListItem(entry), query);
      return typeof result2 === "number" ? result2 > 0 : !!result2;
    }
    return typeof entry === "string" ? textMatchesNeedle(entry, needle, filter) : itemMatchesNeedle(entry, needle, filter);
  };
  const result = [];
  let separator;
  const keep2 = (entry) => {
    if (separator && result.length) {
      result.push(separator);
    }
    separator = void 0;
    result.push(entry);
  };
  for (let index = 0; index < data.length; index++) {
    const entry = data[index];
    if (isSeparator(entry)) {
      separator = entry;
      continue;
    }
    if (isGroup(entry)) {
      const items = [];
      for (let childIndex = 0; childIndex < entry.items.length; childIndex++) {
        const child = entry.items[childIndex];
        if (matchesEntry(child)) {
          items.push(child);
        }
      }
      if (items.length) {
        keep2({ ...entry, items });
      }
      continue;
    }
    if (matchesEntry(entry)) {
      keep2(entry);
    }
  }
  return result;
}
var byScore = (a, b) => b.score - a.score;
function rankData(data, query, trimmed, filter) {
  const needle = typeof filter === "function" ? "" : foldText(trimmed);
  const scoreEntry = (entry) => {
    if (typeof filter === "function") {
      const result2 = filter(toListItem(entry), query);
      return typeof result2 === "number" ? Math.max(0, result2) : result2 ? 1 : 0;
    }
    if (!needle) {
      return 1;
    }
    return (typeof entry === "string" ? textMatchesNeedle(entry, needle, filter) : itemMatchesNeedle(entry, needle, filter)) ? 1 : 0;
  };
  const ranked = [];
  let ordered2 = true;
  let previousScore = Infinity;
  let separator;
  const keep2 = (entry, score) => {
    if (score > previousScore) {
      ordered2 = false;
    }
    previousScore = score;
    ranked.push({
      entry,
      score,
      separator: ranked.length ? separator : void 0
    });
    separator = void 0;
  };
  for (let index = 0; index < data.length; index++) {
    const entry = data[index];
    if (isSeparator(entry)) {
      separator = entry;
      continue;
    }
    if (isGroup(entry)) {
      const items = [];
      let groupOrdered = true;
      let groupPrevious = Infinity;
      for (let childIndex = 0; childIndex < entry.items.length; childIndex++) {
        const child = entry.items[childIndex];
        const score2 = scoreEntry(child);
        if (score2 > 0) {
          if (score2 > groupPrevious) {
            groupOrdered = false;
          }
          groupPrevious = score2;
          items.push({ entry: child, score: score2 });
        }
      }
      if (!items.length) {
        continue;
      }
      if (!groupOrdered) {
        items.sort(byScore);
      }
      const entries = [];
      for (let itemIndex = 0; itemIndex < items.length; itemIndex++) {
        entries.push(items[itemIndex].entry);
      }
      keep2({ ...entry, items: entries }, items[0].score);
      continue;
    }
    const score = scoreEntry(entry);
    if (score > 0) {
      keep2(entry, score);
    }
  }
  if (!ordered2) {
    ranked.sort(byScore);
    const result2 = [];
    for (let index = 0; index < ranked.length; index++) {
      result2.push(ranked[index].entry);
    }
    return result2;
  }
  const result = [];
  for (let index = 0; index < ranked.length; index++) {
    const item = ranked[index];
    if (item.separator) {
      result.push(item.separator);
    }
    result.push(item.entry);
  }
  return result;
}
var filtering = { data: filterData, matches: itemMatches };
function createFilteredListbox(config) {
  return createListboxEngine(config, filtering);
}
function filterAttribute(modes, fallback) {
  return (attribute) => {
    if (attribute === null) {
      return void 0;
    }
    if (attribute === "false") {
      return false;
    }
    return modes.includes(attribute) ? attribute : fallback;
  };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/text/name-check-stub.js
function checkName(_el, _part, _from) {
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/lists/item-icon.js
var marks = /* @__PURE__ */ new WeakMap();
function mark(el, attribute) {
  let counts = marks.get(el);
  if (!counts) {
    marks.set(el, counts = {});
  }
  counts[attribute] = (counts[attribute] ?? 0) + 1;
  if (counts[attribute] === 1) {
    el.setAttribute(attribute, "");
  }
  return () => {
    counts[attribute]--;
    if (counts[attribute] === 0) {
      el.removeAttribute(attribute);
    }
  };
}
var mirrorRule = "@layer ui-sdk{:where([data-mirror][aria-hidden]){display:inline-block}:where([data-mirror][aria-hidden]:dir(rtl)){scale:-1 1}}";
function addMirrorRule(doc) {
  writeStyle(doc, "ui-sdk-mirror", mirrorRule);
}
function placeIcon(el, placement2, subscribe2, found2) {
  let unmarkItem;
  let unmarkList;
  let unsubscribe;
  let active2 = true;
  const place2 = () => {
    const item = el.parentElement?.closest(placement2.item);
    if (!item) {
      return false;
    }
    if (!unmarkItem) {
      unmarkItem = mark(item, "data-has-icon");
      found2(item);
    }
    if (!placement2.list) {
      return true;
    }
    const list = item.parentElement?.closest(placement2.list);
    if (list) {
      unmarkList = mark(list, "data-has-icons");
    }
    return !!list;
  };
  const placeOnChange = () => {
    if (!place2()) {
      return;
    }
    unsubscribe?.();
    unsubscribe = void 0;
  };
  if (!place2()) {
    queueMicrotask(() => {
      if (active2 && !place2()) {
        unsubscribe = subscribe2(placeOnChange);
      }
    });
  }
  return () => {
    active2 = false;
    unsubscribe?.();
    unmarkItem?.();
    unmarkList?.();
  };
}
function itemIconPart(placement2) {
  return {
    // An icon's id is made for it, and its item is the one it's inside.
    props: {
      mirror: "boolean",
      id: "id",
      item: { kind: "string", from: "item.value" }
    },
    state: (state, { props }) => ({ mirror: !!props.mirror }),
    attrs: (state, { props }) => ({
      "aria-hidden": "true",
      "data-mirror": props.mirror ? "" : void 0
    }),
    bind(el, { api, props, id, store }) {
      addMirrorRule(el.ownerDocument);
      const found2 = (item) => dev && queueMicrotask(() => {
        if (item.isConnected) {
          checkName(item, "An item with only an icon", {
            component: placement2.component,
            id
          });
        }
      });
      const other = placement2.subscribe?.(api);
      const subscribe2 = (listener) => {
        const offs = [store.subscribe(listener), other?.(listener)];
        return () => offs.forEach((off) => off?.());
      };
      const unplace = placeIcon(el, placement2, subscribe2, found2);
      const unregister = placement2.register?.(el, { api, props });
      return () => {
        unplace();
        unregister?.();
      };
    }
  };
}
function createItemIcons(store) {
  const icons = /* @__PURE__ */ new Map();
  let queued2 = false;
  const changed2 = () => {
    if (queued2) {
      return;
    }
    queued2 = true;
    queueMicrotask(() => {
      queued2 = false;
      store.set({ icons: store.get().icons + 1 });
    });
  };
  return {
    /** The icon element of an item. */
    get: (key) => icons.get(key),
    /** Remembers an item's icon until another replaces it. `keep` copies it when it leaves. */
    register(key, icon, keep2) {
      icons.set(key, icon);
      changed2();
      return () => {
        if (icons.get(key) === icon && keep2) {
          icons.set(key, keep2(icon));
        }
      };
    }
  };
}
function itemIconsFeature(placement2) {
  return {
    slots: {
      "item-icon": itemIconPart(placement2),
      "value-icon": valueIconPart()
    },
    extend(api) {
      api.internal.hooks.icons = createItemIcons(api.internal.store);
    }
  };
}
var keepCopy = (icon) => icon.cloneNode(true);
var optionIcon = { item: '[role="option"]', list: '[role="listbox"]' };
function rememberIcon(el, { api, props }) {
  return props.item === void 0 ? () => {
  } : api.internal.icons.register(props.item, el, keepCopy);
}
function selectedIcon(api) {
  const keys = api.internal.selection.keys();
  return keys.length === 1 ? api.internal.icons.get(keys[0]) : void 0;
}
function copyIcon(icon, into) {
  into.replaceChildren(
    ...Array.from(icon?.childNodes ?? [], (node) => node.cloneNode(true))
  );
  into.toggleAttribute("data-mirror", !!icon?.hasAttribute("data-mirror"));
}
function valueIconPart() {
  return {
    present: (state, { api }) => selectedIcon(api) !== void 0,
    attrs: () => ({ "aria-hidden": "true" }),
    bind(el, { api, store }) {
      let shown;
      const write = () => {
        const icon = selectedIcon(api);
        if (icon === shown) {
          return;
        }
        shown = icon;
        copyIcon(icon, el);
      };
      write();
      return store.subscribe(write);
    }
  };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/lists/listbox-search.js
function describeList(change) {
  if (change.type === "removed") {
    return `${change.label} removed`;
  }
  if (change.loading) {
    return "Loading";
  }
  if (!change.count) {
    return "No results";
  }
  return change.count === 1 ? "1 result" : `${change.count} results`;
}
function matchMode(filter) {
  return filter === "contains" || filter === "startsWith" || filter === "fuzzy" ? filter : void 0;
}
var unmatched = (text) => ({
  segments: [{ text, match: false }],
  matched: false
});
function itemTextPart() {
  const memo = /* @__PURE__ */ new WeakMap();
  const stateOf = (api, key, text) => {
    const { matchQuery, matchMode: mode } = api.internal;
    const query = mode() ? matchQuery() : "";
    let cache = memo.get(api);
    if (!cache) {
      memo.set(api, cache = /* @__PURE__ */ new Map());
    }
    const last = cache.get(key);
    if (last && last.text === text && last.query === query) {
      return last.state;
    }
    const ranges = query.trim() ? matchRanges(text, query, mode()) : [];
    const state = ranges.length ? { segments: matchSegments(text, ranges), matched: true } : last && !last.state.matched && last.text === text ? last.state : unmatched(text);
    cache.set(key, { text, query, state });
    return state;
  };
  return {
    // Internal: passed by renderers. Its id is made for it.
    props: { text: "string", write: "boolean", id: "id" },
    state: (state, { api, key, props }) => stateOf(api, key, props.text),
    attrs: (state, { api, key, props }) => ({
      "data-matched": stateOf(api, key, props.text).matched ? "" : void 0
    }),
    bind(el, { api, key, props, store }) {
      if (!props.write) {
        return;
      }
      let written;
      const write = () => {
        const next = stateOf(api, key, props.text);
        if (next === written) {
          return;
        }
        written = next;
        el.replaceChildren(
          ...next.segments.map(({ text, match }) => {
            if (!match) {
              return text;
            }
            const mark2 = el.ownerDocument.createElement("mark");
            mark2.textContent = text;
            return mark2;
          })
        );
      };
      write();
      const unsubscribe = store.subscribe(write);
      return () => {
        unsubscribe();
        el.textContent = props.text;
      };
    }
  };
}
var opensIntoList = (event) => !!event && trusted(event) && sourceOf(event) === "virtual";
var ANNOUNCE_DELAY = 500;
function announceResults({
  store,
  query,
  count: count2,
  loading: loading2,
  shown,
  silent,
  empty,
  announcement
}) {
  let timer;
  let previousQuery = query();
  let previousLoading = loading2();
  let waiting = false;
  const say = () => {
    timer = void 0;
    if (!shown() || silent() || !query().trim()) {
      return;
    }
    const change = {
      type: "results",
      count: count2(),
      query: query(),
      loading: loading2()
    };
    if (!change.count && !change.loading && empty()) {
      waiting = false;
      return;
    }
    const message = (announcement() ?? describeList)(change);
    if (message) {
      announce(message);
    }
    waiting = change.loading;
  };
  store.subscribe(() => {
    const next = query();
    const nowLoading = loading2();
    const typed = next !== previousQuery;
    const arrived = previousLoading && !nowLoading && waiting;
    previousQuery = next;
    previousLoading = nowLoading;
    if (!typed && !arrived) {
      return;
    }
    clearTimeout(timer);
    timer = setTimeout(say, ANNOUNCE_DELAY);
  });
}
function createLoadMore({
  count: count2,
  query,
  status,
  onLoadMore
}) {
  let requestedAt = -1;
  let requestedFor = "";
  function reached() {
    const load2 = onLoadMore();
    const current = status();
    if (!load2 || current === "loading") {
      return;
    }
    if (count2() === requestedAt && query() === requestedFor && current !== "error") {
      return;
    }
    requestedAt = count2();
    requestedFor = query();
    load2();
  }
  function bind2(el) {
    const onScroll = (event) => {
      const target = event.target;
      if (!(target instanceof HTMLElement)) {
        return;
      }
      if (target.scrollTop + target.clientHeight >= target.scrollHeight - 40) {
        reached();
      }
    };
    el.addEventListener("scroll", onScroll, { capture: true, passive: true });
    return () => el.removeEventListener("scroll", onScroll, { capture: true });
  }
  return { reached, bind: bind2 };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/focus/press-keeps-focus.js
var fields = 'input, textarea, select, [contenteditable]:not([contenteditable="false"])';
function holdFocus(event, { el }) {
  const field = event.target.closest(fields);
  if (field && !field.contains(el ?? null)) {
    return;
  }
  event.preventDefault();
}
var pressKeepsFocus = { pointerdown: holdFocus, mousedown: holdFocus };

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/lists/listbox-keys.js
var SELECT_ALL = "\0select-all";
var selectAllKey = (group) => group === void 0 ? SELECT_ALL : `${SELECT_ALL}:${group}`;
var isSelectAll = (key) => key.startsWith(SELECT_ALL);
function optionId(id, key) {
  if (!key.startsWith("\0")) {
    return `${id}-option-${idPart(key)}`;
  }
  return `${id}-${key.slice(1).replace(/[^\w-]/g, "-")}`;
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/lists/listbox-value.js
var listFormats = /* @__PURE__ */ new Map();
function formatLabels(labels, {
  maxLabels,
  getMoreLabel
} = {}, locale = "en-US") {
  if (maxLabels === void 0) {
    return labels.join(", ");
  }
  const shown = labels.length > maxLabels ? [
    ...labels.slice(0, maxLabels),
    (getMoreLabel ?? ((count2) => `${count2} more`))(
      labels.length - maxLabels
    )
  ] : labels;
  if (typeof Intl.ListFormat !== "function") {
    return shown.join(", ");
  }
  const joined = getMoreLabel ? locale : "en-US";
  let format = listFormats.get(joined);
  if (!format) {
    listFormats.set(
      joined,
      format = new Intl.ListFormat(joined, { type: "conjunction" })
    );
  }
  return format.format(shown);
}
function listOf(value) {
  return Array.isArray(value) ? value : value === null || value === void 0 ? [] : [value];
}
var holds = (memo, value) => Array.isArray(value) ? sameValue(memo.values, value) : memo.value === value;
function createValueSelection(config) {
  const { store, options, listbox, toKey, onDestroy } = config;
  let keysMemo;
  let labelsQueued = false;
  let learned = false;
  let lastLabels = [];
  let restoring2;
  let stopWaiting;
  let filling = false;
  onDestroy(stopRestoring);
  deriveFromOptions(
    { store },
    ["value", "initial"],
    (synced, state, next) => {
      if (synced.multiple === void 0 || synced.multiple === state.multiple) {
        return;
      }
      const shaped = (value) => synced.multiple ? listOf(value) : Array.isArray(value) ? value[0] ?? null : value;
      return {
        initial: shaped(state.initial),
        ...next.value === void 0 && { value: shaped(state.value) }
      };
    }
  );
  function memoFor(value) {
    const given = options();
    const { itemToValue } = given;
    const waiting = restoring2?.value === value ? restoring2 : void 0;
    const memo = keysMemo?.restoring === waiting ? keysMemo : void 0;
    if (memo && memo.value === value && memo.options === given) {
      return memo;
    }
    if (memo && memo.itemToValue === itemToValue && holds(memo, value)) {
      memo.value = value;
      memo.options = given;
      return memo;
    }
    const values2 = [...listOf(value)];
    const keys2 = values2.map(
      (item, index) => waiting?.keys.get(index) ?? toKey(item)
    );
    return keysMemo = {
      value,
      options: given,
      itemToValue,
      values: values2,
      keys: keys2,
      set: new Set(keys2),
      restoring: waiting
    };
  }
  function stopRestoring() {
    stopWaiting?.();
    stopWaiting = restoring2 = void 0;
  }
  function fillArrived() {
    const current = restoring2;
    if (!current) {
      return;
    }
    if (store.get().value !== current.value) {
      return stopRestoring();
    }
    const values2 = [...listOf(current.value)];
    const keys2 = new Map(current.keys);
    for (const [index, key] of current.keys) {
      const value2 = listbox.valueOf(key);
      if (value2 === void 0) {
        continue;
      }
      values2[index] = value2;
      keys2.delete(index);
    }
    if (keys2.size === current.keys.size) {
      return;
    }
    const value = Array.isArray(current.value) ? values2 : values2[0];
    if (keys2.size) {
      restoring2 = { value, keys: keys2 };
    } else {
      stopRestoring();
    }
    filling = true;
    try {
      store.set({ value });
    } finally {
      filling = false;
    }
  }
  const values = () => memoFor(store.get().value).values;
  const keys = () => memoFor(store.get().value).keys;
  function isSelected(key, itemValue) {
    const equal = options().isItemEqualToValue;
    if (equal && itemValue !== void 0) {
      return values().some((value) => equal(itemValue, value));
    }
    return memoFor(store.get().value).set.has(key);
  }
  function labelOf2(value) {
    const itemToLabel = options().itemToLabel;
    if (itemToLabel) {
      return itemToLabel(value);
    }
    const label = listbox.labelOf(toKey(value));
    if (label !== void 0) {
      return label;
    }
    return typeof value === "string" ? value : toKey(value);
  }
  function queueLabels() {
    if (labelsQueued) {
      return;
    }
    labelsQueued = true;
    queueMicrotask(() => {
      labelsQueued = false;
      store.set({ labels: listbox.labelsVersion() });
    });
  }
  const unlabeled = () => keys().filter((key) => listbox.labelOf(key) === void 0);
  return {
    values,
    keys,
    // The keys of a value, for attributes that render from a state snapshot.
    keysOf: (value) => memoFor(value).keys,
    isSelected,
    labelOf: labelOf2,
    // Each value's label, the same list while nothing changed, so a part that reads it doesn't re-render.
    labels() {
      const next = values().map(labelOf2);
      if (next.length !== lastLabels.length || next.some((label, index) => label !== lastLabels[index])) {
        lastLabels = next;
      }
      return lastLabels;
    },
    queueLabels,
    // Learns the labels of values whose items aren't mounted, like on the
    // server or in a closed list, from the items among an adapter's children,
    // so a label that changes while closed still shows.
    learn(find) {
      if (options().itemToLabel) {
        return false;
      }
      const unmounted = new Set(keys().filter((key) => !listbox.element(key)));
      if (!unmounted.size) {
        return false;
      }
      const version = listbox.labelsVersion();
      for (const { value, label } of find(unmounted)) {
        listbox.remember(toKey(value), label, value);
      }
      const changed2 = listbox.labelsVersion() !== version;
      if (changed2 && learned) {
        queueLabels();
      }
      learned = true;
      return changed2;
    },
    // Whether a closed list must mount its items hidden for the value: for a
    // label only its item knows, or for a value icon in the page, which copies
    // its item's icon. Not for a label the root found among its children.
    needsItems: (hasValueIcon) => unlabeled().length > 0 || hasValueIcon && keys().length > 0,
    // The value with an item added, or removed when it's there, for `multiple`.
    toggled(key, itemValue) {
      if (!isSelected(key, itemValue)) {
        return [...values(), itemValue];
      }
      return values().filter((value) => toKey(value) !== key);
    },
    // The value without one item's key, for removing a chip.
    without: (key) => values().filter((value) => toKey(value) !== key),
    // What selecting nothing is: `null`, or an empty list with `multiple`.
    empty: () => store.get().multiple ? [] : null,
    // Sets the value a browser restored, from the keys it saved, through
    // `write`. Keys whose items haven't arrived hold their place until they
    // do, unless something sets the value first.
    restore(saved, write) {
      stopRestoring();
      let keys2 = [];
      try {
        const parsed2 = JSON.parse(saved);
        if (Array.isArray(parsed2)) {
          keys2 = parsed2;
        }
      } catch {
      }
      const { multiple } = store.get();
      if (!multiple) {
        keys2 = keys2.slice(0, 1);
      }
      const waiting = /* @__PURE__ */ new Map();
      const found2 = keys2.map((key, index) => {
        const value2 = listbox.valueOf(key);
        if (value2 === void 0) {
          waiting.set(index, key);
        }
        return value2 ?? key;
      });
      const value = multiple ? found2 : found2[0] ?? null;
      if (!waiting.size) {
        return write(value);
      }
      const request = { value, keys: waiting };
      restoring2 = request;
      write(value);
      if (restoring2 !== request) {
        return;
      }
      const held2 = store.get().value;
      if (!sameValue(held2, value)) {
        return stopRestoring();
      }
      restoring2 = { value: held2, keys: waiting };
      stopWaiting = store.subscribe(fillArrived);
    },
    stopRestoring,
    // Whether the value changing now is a restore's late items taking their slots.
    isFilling: () => filling
  };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/live.js
function live(read) {
  return {
    read,
    /**
     * Writes the attributes to `el` now and on every change the part hears.
     * Returns the cleanup, which removes them again.
     */
    attach(part, el) {
      const channel = `live:${part.id}`;
      const write = () => applyAttrs(el, liveAttrs(part), channel);
      write();
      const unsubscribe = subscribe(part, write);
      return () => {
        unsubscribe();
        applyAttrs(el, {}, channel);
      };
    }
  };
}
function direct(names3) {
  const written = /* @__PURE__ */ new WeakMap();
  return {
    names: names3,
    /** Keeps the attributes current on `el` on every change the part hears. Returns the cleanup. */
    attach: (part, el) => {
      let last = attrs(part);
      let own = written.get(el);
      if (own) {
        for (const [name, value] of own) {
          if (last[name] === void 0 && el.getAttribute(name) === value) {
            el.removeAttribute(name);
          }
        }
        own.clear();
      }
      const sync = (values) => {
        for (let index = 0; index < names3.length; index++) {
          const name = names3[index];
          const value = values[name];
          if (value === void 0) {
            if (last[name] !== void 0 && el.getAttribute(name) === last[name]) {
              el.removeAttribute(name);
            }
            continue;
          }
          const current = el.getAttribute(name);
          if (name === "aria-labelledby" && madeLabel(value)) {
            const label = el.getAttribute("aria-label");
            if (label?.trim() && label !== values["aria-label"]) {
              if (current !== null && current === last[name]) {
                el.removeAttribute(name);
              }
              continue;
            }
          }
          if (current === value) {
            continue;
          }
          if (authorOwned.has(name) && current !== null && current !== last[name]) {
            continue;
          }
          el.setAttribute(name, value);
          if (!own) {
            written.set(el, own = /* @__PURE__ */ new Map());
          }
          own.set(name, value);
        }
        last = values;
      };
      sync(last);
      return subscribe(part, () => sync(attrs(part)));
    }
  };
}
var applied = /* @__PURE__ */ new WeakMap();
var found = /* @__PURE__ */ new WeakMap();
var writing;
function applyAttrs(el, attrs2, channel = "render") {
  writeAttrs(el, attrs2, channel, false);
}
function releaseAttrs(el, channel, keep2 = []) {
  const written = applied.get(el)?.[channel];
  const kept = {};
  for (const name of keep2) {
    kept[name] = written?.get(name);
  }
  writeAttrs(el, kept, channel, true);
}
function markAuthored(el, name) {
  if (el === writing) {
    return;
  }
  for (const written of Object.values(applied.get(el) ?? {})) {
    written.delete(name);
  }
  for (const values of Object.values(found.get(el) ?? {})) {
    values.delete(name);
  }
}
function isAuthored(el, name) {
  const current = el.getAttribute(name);
  if (current === null) {
    return false;
  }
  for (const written of Object.values(applied.get(el) ?? {})) {
    if (written.get(name) === current) {
      return false;
    }
  }
  return true;
}
function writeAttrs(el, attrs2, channel, release2, firstWrite) {
  const outer = writing;
  writing = el;
  try {
    if (firstWrite && !applied.get(el)?.[channel]) {
      firstWrite(el, attrs2, channel, applied.get(el));
    }
    writeChannel(el, attrs2, channel, release2);
  } finally {
    writing = outer;
  }
}
function writeChannel(el, attrs2, channel, release2) {
  const channels = applied.get(el);
  if (!channels && !release2) {
    writeFirst(el, attrs2, channel);
    return;
  }
  writeAgain(el, attrs2, channel, release2, channels);
}
function writeFirst(el, attrs2, channel) {
  const written = /* @__PURE__ */ new Map();
  if (attrs2.style !== void 0) {
    for (const [property, value] of styleDeclarations(attrs2.style)) {
      written.set(`style:${property}`, value);
      if (el.style.getPropertyValue(property) !== value) {
        el.style.setProperty(property, value);
      }
    }
  }
  const named2 = madeLabel(attrs2["aria-labelledby"]) && !!el.getAttribute("aria-label")?.trim();
  for (const [name, value] of Object.entries(attrs2)) {
    if (value === void 0 || name === "style") {
      continue;
    }
    const current = el.getAttribute(name);
    if (name === "id" && keepsId(current, {}, channel)) {
      continue;
    }
    if (name === "aria-labelledby" && named2) {
      if (madeLabel(current)) {
        keepFound(el, channel, name, current);
        el.removeAttribute(name);
      }
      continue;
    }
    if (current !== null && current !== value && authorOwned.has(name) && !(name === "aria-labelledby" && madeLabel(current))) {
      continue;
    }
    written.set(name, value);
    if (current !== null) {
      keepFound(el, channel, name, current);
    }
    if (current === value) {
      continue;
    }
    if (name === "value" && isTextField(el) && el.value !== value) {
      el.value = value;
    }
    el.setAttribute(name, value);
  }
  applied.set(el, { [channel]: written });
}
function writeAgain(el, attrs2, channel, release2, channels) {
  const previous = channels?.[channel];
  let hasDefined = false;
  let hasAuthorOwned = false;
  for (const name in attrs2) {
    if (attrs2[name] !== void 0) {
      hasDefined = true;
      if (authorOwned.has(name)) {
        hasAuthorOwned = true;
      }
    }
  }
  if (!previous && !hasDefined) {
    if (release2) {
      delete found.get(el)?.[channel];
    }
    return;
  }
  if (!channels) {
    applied.set(el, channels = {});
  }
  const written = /* @__PURE__ */ new Map();
  const styles = attrs2.style === void 0 ? void 0 : styleDeclarations(attrs2.style);
  if (styles) {
    for (let index = 0; index < styles.length; index++) {
      written.set(`style:${styles[index][0]}`, styles[index][1]);
    }
  }
  for (const name in attrs2) {
    const value = attrs2[name];
    if (value !== void 0 && name !== "style") {
      written.set(name, value);
    }
  }
  const id = written.has("id") || previous?.has("id") ? el.getAttribute("id") : null;
  const keeps = keepsId(id, channels, channel);
  if (keeps) {
    written.delete("id");
  }
  if (!hasAuthorOwned && previous) {
    for (const name of previous.keys()) {
      if (authorOwned.has(name)) {
        hasAuthorOwned = true;
        break;
      }
    }
  }
  let authors;
  let read;
  if (hasAuthorOwned) {
    authors = /* @__PURE__ */ new Set();
    read = /* @__PURE__ */ new Map();
    const checkAuthor = (name) => {
      if (!authorOwned.has(name) || read.has(name)) {
        return;
      }
      const current = el.getAttribute(name);
      read.set(name, current);
      if (current === null || current === written.get(name) || name === "aria-labelledby" && madeLabel(current)) {
        return;
      }
      for (const key in channels) {
        if (channels[key].get(name) === current) {
          return;
        }
      }
      authors.add(name);
    };
    for (const name of written.keys()) {
      checkAuthor(name);
    }
    if (previous) {
      for (const name of previous.keys()) {
        checkAuthor(name);
      }
    }
    for (const name of authors) {
      written.delete(name);
    }
  }
  const reference = written.get("aria-labelledby");
  if (reference !== void 0 && madeLabel(reference) && isAuthored(el, "aria-label") && !!el.getAttribute("aria-label")?.trim()) {
    written.delete("aria-labelledby");
  }
  if (previous) {
    for (const name of previous.keys()) {
      if (written.has(name) || authors?.has(name) || name === "id" && keeps) {
        continue;
      }
      if (name.startsWith("style:")) {
        el.style.removeProperty(name.slice(6));
        continue;
      }
      if (!release2) {
        el.removeAttribute(name);
        keepFound(el, channel, name, null);
        continue;
      }
      const current = el.getAttribute(name);
      if (current !== previous.get(name)) {
        continue;
      }
      const original = found.get(el)?.[channel]?.get(name);
      if (original === void 0) {
        el.removeAttribute(name);
      } else if (current !== original) {
        el.setAttribute(name, original);
      }
    }
  }
  if (styles) {
    for (let index = 0; index < styles.length; index++) {
      const [property, value] = styles[index];
      if (el.style.getPropertyValue(property) !== value) {
        el.style.setProperty(property, value);
      }
    }
  }
  for (const name in attrs2) {
    const value = attrs2[name];
    if (value === void 0 || !written.has(name)) {
      continue;
    }
    const current = name === "id" ? id : read?.has(name) ? read.get(name) : el.getAttribute(name);
    if (current !== (previous?.get(name) ?? null)) {
      keepFound(el, channel, name, current);
    }
    if (current === value) {
      continue;
    }
    if (name === "value" && isTextField(el) && el.value !== value) {
      el.value = value;
    }
    el.setAttribute(name, value);
  }
  if (written.size) {
    channels[channel] = written;
  } else {
    delete channels[channel];
  }
  if (release2) {
    const originals = found.get(el)?.[channel];
    for (const [name, value] of originals ?? []) {
      if (!previous?.has(name) && !el.hasAttribute(name)) {
        el.setAttribute(name, value);
      }
    }
    for (const name of originals ? [...originals.keys()] : []) {
      if (!written.has(name)) {
        originals.delete(name);
      }
    }
  }
}
function keepFound(el, channel, name, value) {
  const kept = value == null || name === "id" ? void 0 : references.includes(name) ? authoredIds(value) : value;
  if (kept === void 0) {
    return void found.get(el)?.[channel]?.delete(name);
  }
  let channels = found.get(el);
  if (!channels) {
    found.set(el, channels = {});
  }
  ;
  (channels[channel] ??= /* @__PURE__ */ new Map()).set(name, kept);
}
var authoredIds = (ids) => ids.split(/\s+/).filter((id) => id && !id.startsWith("ui-sdk-")).join(" ") || void 0;
function keepsId(id, channels, channel) {
  if (id === null || id === channels[channel]?.get("id")) {
    return false;
  }
  if (!id.startsWith("ui-sdk-")) {
    return true;
  }
  for (const key in channels) {
    if (channels[key].get("id") === id) {
      return true;
    }
  }
  return false;
}
var isTextField = (el) => el.localName === "textarea" || el.localName === "input" && el.type !== "file";
function styleDeclarations(css2) {
  const declarations = [];
  for (const declaration of css2.split(";")) {
    const index = declaration.indexOf(":");
    if (index > 0) {
      declarations.push([
        declaration.slice(0, index).trim(),
        declaration.slice(index + 1).trim()
      ]);
    }
  }
  return declarations;
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/lists/listbox-select-all.js
var groupOf = (key) => key === SELECT_ALL ? void 0 : key.slice(SELECT_ALL.length + 1);
function coverage({ listbox, selection, limit }, key) {
  const keys = listbox.selectable(groupOf(key));
  let selected = 0;
  for (const item of keys) {
    if (selection.isSelected(item)) {
      selected++;
    }
  }
  const max = limit?.();
  const fits = max === void 0 || selection.keys().length + keys.length - selected <= max;
  return { keys, selected, fits };
}
function selectAllState(api, key, highlighted) {
  const { keys, selected, fits } = coverage(api.internal, key);
  const checked = keys.length > 0 && selected === keys.length;
  return {
    checked,
    indeterminate: selected > 0 && !checked,
    highlighted: highlighted === key,
    disabled: !keys.length || !checked && !fits
  };
}
function toggledAll(api, key) {
  const { listbox, selection } = api.internal;
  const { keys, selected, fits } = coverage(api.internal, key);
  if (!keys.length) {
    return void 0;
  }
  if (selected === keys.length) {
    const removed = new Set(keys);
    return selection.values().filter((value) => !removed.has(selection.keysOf([value])[0]));
  }
  if (!fits) {
    return void 0;
  }
  const added = keys.filter((item) => !selection.isSelected(item));
  for (const item of added) {
    const entry = listbox.find(item);
    if (entry) {
      listbox.remember(item, entry.label, entry.value);
    }
  }
  return [...selection.values(), ...added.map((item) => listbox.valueOf(item))];
}
function selectAllFeature({ focus }) {
  return {
    slots: { "select-all": selectAllPart({ focus }) },
    extend(api) {
      api.internal.hooks.choose = (key, event) => {
        const value = toggledAll(api, key);
        if (value) {
          api.internal.changeValue(value, { reason: "item-press", event });
        }
      };
    }
  };
}
function selectAllPart({ focus }) {
  return {
    present: (state) => state.multiple,
    state: (state, { api, key }) => selectAllState(api, key, state.highlighted),
    role: "option",
    focus,
    attrs: (state, { id, api, key }) => {
      const { checked, indeterminate, disabled } = selectAllState(
        api,
        key,
        state.highlighted
      );
      return {
        id: optionId(id, key),
        tabindex: focus === "roving" || state.focusInList ? "-1" : void 0,
        "aria-selected": String(checked),
        "aria-checked": checked ? "true" : indeterminate ? "mixed" : "false",
        "aria-disabled": disabled ? "true" : void 0,
        "data-disabled": disabled ? "" : void 0,
        ...checkedAttrs(indeterminate ? "indeterminate" : checked)
      };
    },
    live: live((state, { key }) => ({
      "data-highlighted": state.highlighted === key ? "" : void 0
    })),
    on: {
      ...pressKeepsFocus,
      pointermove: (event, { api, key }) => api.internal.hover(key, event)
    },
    press: ({ api, key }, event) => api.internal.choose(key, event),
    bind: (el, { api, key }) => api.internal.listbox.register(key, el, () => ({
      value: key,
      label: textOf(el),
      pinned: true
    }))
  };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/popups/presentation.js
var loading;
var load = () => loading ??= import("./chunk-KA3XKS4C.js");
var matches = (query) => isBrowser && typeof matchMedia === "function" && matchMedia(query).matches;
function matchesSheet() {
  return matches("(max-width: 640px) and (pointer: coarse)");
}
function createPresentation(store, layer, setting, fallback, dismissal) {
  const resolve = () => {
    const value2 = setting();
    return value2 === "sheet" || value2 === "auto" && matchesSheet() ? "sheet" : fallback;
  };
  const open = () => store.set({ presentation: resolve() });
  const value = setting();
  if (value === "sheet") {
    open();
  }
  if (isBrowser && !loading && (value === "sheet" || value === "auto" && matches("(pointer: coarse)"))) {
    ;
    (window.requestIdleCallback ?? setTimeout)(
      () => load().then((sheet) => sheet.prepareVariables())
    );
  }
  return {
    open,
    /** How it would present if it opened now. */
    resolve,
    bind(el, config) {
      const popup = layer();
      if (setting() === "auto" && popup.opener() === "initial" && store.get().open) {
        queueMicrotask(open);
      }
      if (store.get().presentation !== "sheet") {
        return popup.bind(el, config);
      }
      let cleanup;
      let cancelled = false;
      const hide = () => el.hidden || (el.hidden = true);
      const hidden2 = new MutationObserver(hide);
      const show = (present2) => {
        hidden2.disconnect();
        if (!cancelled) {
          cleanup = present2();
        }
      };
      load().then(
        ({ presentSheet }) => show(
          () => presentSheet(el, popup, { ...dismissal?.sheet, ...config })
        ),
        () => show(() => popup.bind(el, config))
      );
      hide();
      hidden2.observe(el, { attributeFilter: ["hidden"] });
      const unregister = registerPopupElement(el);
      return () => {
        cancelled = true;
        hidden2.disconnect();
        unregister();
        cleanup?.();
      };
    }
  };
}
var sheetModal = (presentation, setting, fallback) => setting ?? (presentation === "sheet" ? true : fallback);

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/popups/dismissal.js
function createDismissal(options, rules2 = {}) {
  const dismissible = () => options().dismissible !== false;
  const attempt = (reason, event) => options().onDismissAttempt?.({
    reason,
    event
  });
  return {
    allows(reason, event) {
      const refused = rules2.refusal?.(reason) ?? (isDismissal(reason) && !dismissible() ? "attempt" : void 0);
      if (!refused) {
        return true;
      }
      if (refused === "attempt" && reason !== "focus-out" && reason !== "window-blur") {
        attempt(reason, event);
        rules2.refused?.(reason);
      }
      return false;
    },
    sheet: {
      dismissible,
      onDismissAttempt: (event) => attempt("swipe", event)
    }
  };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/option-names.js
var capitalized = (key) => `${key[0].toUpperCase()}${key.slice(1)}`;
var callbackName = (key, kind) => `on${capitalized(key)}${kind}`;

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/change.js
function debug(context, key, value, reason, source) {
  if (dev && context.options().debug) {
    console.debug(
      `[ui-sdk] ${context.label}#${context.id} ${key}: ${String(value)} (${reason}, ${source})`
    );
  }
}
function changeFrom(context, source) {
  const { store, options } = context;
  const requested = /* @__PURE__ */ new Map();
  const asked = /* @__PURE__ */ new Map();
  const changing = /* @__PURE__ */ new Map();
  context.onOptions((next, synced) => {
    if (dev) {
      heardControlled(requested, next);
    }
    if (!synced) {
      return;
    }
    let source2;
    for (const [key, entry] of requested) {
      if (!(key in synced)) {
        continue;
      }
      if (sameValue(synced[key], entry.value)) {
        source2 = entry.source;
      }
      requested.delete(key);
    }
    return source2;
  });
  if (dev) {
    context.onDestroy(() => forgetControlled(requested));
  }
  return (key, value, details) => {
    if (changing.has(key) && sameValue(changing.get(key), value)) {
      return false;
    }
    const ask = (asked.get(key) ?? 0) + 1;
    asked.set(key, ask);
    const previous = store.get()[key];
    if (sameValue(previous, value)) {
      return false;
    }
    const { reason, event } = details;
    const callbackDetails = createDetails(
      details,
      details.source ?? source(reason, event)
    );
    if (dev) {
      checkEvent(reason, event, { component: context.label, id: context.id });
    }
    debug(context, key, value, reason, callbackDetails.source);
    const current = options();
    const isControlled = current[key] !== void 0;
    const outer = changing.has(key);
    const outerValue = changing.get(key);
    changing.set(key, value);
    try {
      withSource(callbackDetails.source, () => {
        const name = callbackName(key, "Change");
        const callback = current[name];
        if (typeof callback === "function") {
          const prevented = dev && !!event?.defaultPrevented;
          callback(value, callbackDetails);
          if (dev) {
            checkPrevented(name, prevented, callbackDetails, {
              component: context.label,
              id: context.id
            });
          }
        }
        const askedInside = asked.get(key) !== ask;
        if (!callbackDetails.canceled && !isControlled && !askedInside) {
          store.set({ [key]: value });
        }
      });
    } finally {
      if (outer) {
        changing.set(key, outerValue);
      } else {
        changing.delete(key);
      }
    }
    if (dev) {
      emit({
        type: "change",
        component: context.label,
        id: context.id,
        key,
        value,
        reason,
        source: callbackDetails.source,
        canceled: callbackDetails.canceled,
        controlled: isControlled
      });
    }
    if (callbackDetails.canceled) {
      watchers.cancel?.(context.id, key, callbackDetails.source);
      return false;
    }
    watchers.change?.(context.id, key, value, callbackDetails, previous);
    if (isControlled) {
      requested.set(key, { value, source: callbackDetails.source });
      if (dev) {
        expectControlled(
          requested,
          {
            component: context.label,
            id: context.id,
            key,
            value,
            reason,
            source: callbackDetails.source
          },
          () => options()[key]
        );
      }
    }
    return true;
  };
}
function log(context, key, value, details) {
  const source = details.source ?? resolveSource(details.reason);
  if (dev) {
    emit({
      type: "change",
      component: context.label,
      id: context.id,
      key,
      value,
      reason: details.reason,
      source,
      canceled: false,
      controlled: false
    });
  }
  debug(context, key, value, details.reason, source);
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/input-source.js
var changeSource = (reason, event) => resolveSource(reason, event && (() => sourceOf(event)));
function inputSource() {
  trackInput();
  return changeSource;
}
function createChange(context, source = inputSource()) {
  return changeFrom(context, source);
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/elements.js
function elements(context, slot) {
  const bound = [...context.parts()].filter(
    (part) => part.slot === slot && !!part.el?.isConnected
  );
  return inDocumentOrder(bound).map(({ el, key, props }) => ({
    el,
    key,
    props
  }));
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/action.js
var DEFAULT_PENDING_ANNOUNCEMENT = "Loading";
var PENDING_ANNOUNCE_DELAY = 1e3;
var popupResults = /* @__PURE__ */ new WeakSet();
var popupResult = (promise) => (popupResults.add(promise), promise);
var isPromise = (value) => !!value && typeof value.then === "function" && !popupResults.has(value);
function announcePending(context, isPending) {
  const say = () => {
    const text = context.options().pendingAnnouncement ?? DEFAULT_PENDING_ANNOUNCEMENT;
    import("./chunk-5TOERBVS.js").then(
      ({ announce: announce2 }) => wasPending && announce2(text),
      () => {
      }
    );
  };
  let timer;
  let wasPending = false;
  const unsubscribe = context.store.subscribe(() => {
    const pending = isPending();
    if (pending === wasPending) {
      return;
    }
    wasPending = pending;
    clearTimeout(timer);
    if (pending) {
      timer = setTimeout(say, PENDING_ANNOUNCE_DELAY);
    }
  });
  context.onDestroy(() => {
    wasPending = false;
    clearTimeout(timer);
    unsubscribe();
  });
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/popups/popup-steps.js
function unopened(reason, event) {
  return popupResult(
    Promise.resolve({
      reason,
      source: changeSource(reason, event)
    })
  );
}
function createOpenSteps(config) {
  const { popup, store, rules: rules2 = {} } = config;
  const imperative = "imperative";
  const triggerPress = "trigger-press";
  let pending;
  let requested;
  let openAnchor;
  popup.observe((open) => {
    const closed = open ? void 0 : requested ?? { reason: imperative, source: "programmatic" };
    requested = void 0;
    if (!closed) {
      return;
    }
    pending?.resolve(closed);
    pending = void 0;
    return closed;
  });
  config.onDestroy(() => {
    pending?.resolve({ reason: "unmount", source: "programmatic" });
    pending = void 0;
  });
  function result(signal) {
    if (!pending) {
      let resolve;
      const promise = popupResult(
        new Promise((done) => resolve = done)
      );
      pending = { promise, resolve };
    }
    if (signal && !signal.aborted) {
      const abort = () => popup.requestClose("imperative");
      signal.addEventListener("abort", abort, { once: true });
      pending.promise.then(() => signal.removeEventListener("abort", abort));
    }
    return pending.promise;
  }
  let changingTo;
  const change = (open, details) => {
    const before = changingTo;
    changingTo = open;
    try {
      return config.change(open, details);
    } finally {
      changingTo = before;
    }
  };
  function show(request = {}, openReason) {
    return attempt(request, openReason).result;
  }
  function attempt(request, openReason) {
    const { event, signal } = request;
    if (signal?.aborted) {
      return { opened: false, result: unopened(imperative) };
    }
    const payloadReason = request.reason ?? (event ? triggerPress : imperative);
    const reason = openReason ?? payloadReason;
    const settled = { ...request, reason, payloadReason };
    let opened = false;
    const open = (by = request.by ?? "imperative") => {
      openAnchor = request.anchor;
      const restorePayload = config.payload?.opening(
        request.trigger,
        request.payload,
        {
          reason: payloadReason,
          event
        }
      );
      popup.opening(by, event);
      opened = change(true, { reason, event });
      if (!opened) {
        restorePayload?.();
      }
      return opened;
    };
    if (store.get().open) {
      if (popup.opener() === "hover" && request.by !== "hover") {
        popup.opening(request.by ?? "imperative", event);
      }
      if (request.trigger === void 0 && config.payload?.reopening(request, { reason: payloadReason }) && request.anchor) {
        openAnchor = request.anchor;
      }
      rules2.reopen?.(settled, open);
      return { opened, result: result(signal) };
    }
    if (rules2.open) {
      rules2.open(settled, open);
    } else {
      open();
    }
    return {
      opened,
      result: opened ? result(signal) : unopened(reason, event)
    };
  }
  function hide(request = {}) {
    if (!store.get().open) {
      return false;
    }
    const { event, returnValue } = request;
    const reason = request.reason ?? imperative;
    if (config.dismissal && !config.dismissal.allows(reason, event)) {
      return false;
    }
    let closed = false;
    const close = () => {
      requested = { reason, source: changeSource(reason, event), returnValue };
      popup.returnFocus(request.focus ?? config.returnFocus ?? true);
      const changed2 = change(false, {
        reason,
        event,
        ...returnValue !== void 0 && { returnValue }
      });
      if (!changed2) {
        popup.returnFocus(true);
        requested = void 0;
      }
      closed = changed2;
      return changed2;
    };
    if (rules2.close) {
      rules2.close({ ...request, reason }, close);
    } else {
      close();
    }
    return closed;
  }
  function takeOver({
    trigger,
    payload,
    anchor,
    reason,
    event
  }) {
    openAnchor = anchor;
    config.payload?.handOver(trigger, payload, { reason, event });
  }
  const showFor = (reason, event) => attempt(
    { reason: imperative, event },
    reason
  ).opened;
  return {
    // The controller's methods. Components add `focus` and `getPayload` themselves, so lists don't expose a payload.
    api: {
      isOpen: () => store.get().open,
      setOpen: (open, { reason, event } = {}) => open !== (changingTo ?? store.get().open) && (open ? showFor(reason, event) : hide({ reason, event })),
      // An app's event is no trigger's, so the reason stays "imperative" unless it names one.
      open: (options = {}) => show({ ...options, reason: options.reason ?? imperative }),
      close: ({
        reason,
        event,
        returnValue
      } = {}) => hide({ reason, event, returnValue }),
      toggle: ({ reason, event } = {}) => store.get().open ? hide({ reason, event }) : showFor(reason, event)
    },
    show,
    attempt,
    hide,
    takeOver,
    // The next close, for an `open()` that opened the popup its own way.
    result,
    // A controller's or a take-over's anchor. The component falls back to its own.
    anchor: () => openAnchor
  };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/popups/create-popup.js
function createPopup(primitiveContext, config) {
  const context = primitiveContext;
  const { store, element: element2, options } = context;
  const { preset } = config;
  const contentSlot = config.slot ?? "content";
  const triggerSlot = config.trigger ?? "trigger";
  const change = createChange(context);
  const contentProps = (key) => key !== void 0 && context.props(contentSlot, key) || elements(context, contentSlot)[0]?.props || context.props(contentSlot) || {};
  const triggerElement2 = () => {
    if (rules2?.trigger) {
      return rules2.trigger();
    }
    const key = store.get().trigger;
    return key !== null && element2(triggerSlot, key) || element2(triggerSlot);
  };
  let goneAtOpen = null;
  let onlyTrigger;
  const openedFrom = () => {
    const key = store.get().trigger;
    if (rules2?.trigger || key === null || key === goneAtOpen) {
      return triggerElement2();
    }
    const only = onlyTrigger ?? elements(context, triggerSlot).length <= 1;
    return element2(triggerSlot, key) ?? (only ? element2(triggerSlot) : void 0);
  };
  let wasOpen = store.get().open;
  store.subscribe(() => {
    const { open, trigger } = store.get();
    if (open === wasOpen) {
      return;
    }
    wasOpen = open;
    if (!open) {
      return;
    }
    goneAtOpen = trigger !== null && !element2(triggerSlot, trigger) ? trigger : null;
    onlyTrigger = elements(context, triggerSlot).length <= 1;
  });
  function nextTrigger(except) {
    for (const part of context.parts()) {
      if (part.slot === triggerSlot && part.key !== except && part.el?.isConnected) {
        return part.key;
      }
    }
  }
  const core = {
    label: context.label,
    role: config.role ?? preset.role,
    store,
    options,
    onOptions: context.onOptions,
    onDestroy: context.onDestroy,
    element: element2,
    parts: context.parts,
    preset,
    // The layer and the steps are made last, since they call the features,
    // which reach them through these once something happens.
    get popup() {
      return popup;
    },
    get control() {
      return control;
    },
    triggerElement: triggerElement2,
    triggerSlot,
    nextTrigger,
    // Before any binds, like on a server, the first rendered.
    firstTrigger() {
      for (const part of context.parts()) {
        if (part.slot === triggerSlot) {
          return nextTrigger() ?? part.key;
        }
      }
    },
    triggerDisabled: (key) => !!context.props(triggerSlot, key)?.disabled,
    contentProps
  };
  const rules2 = core.rules = config.rules?.(core);
  const dismissal = preset.dismissal?.(options, rules2);
  const presentation = preset.presentation?.(core, dismissal);
  const press2 = preset.press?.(core);
  const group = preset.group?.(core);
  const hover = preset.hover?.(core, group);
  const focus = preset.focus?.(core);
  const triggerName2 = preset.triggerName?.(core);
  const modality2 = preset.modality?.(core);
  preset.resetStyles?.prepare(context.label, contentSlot);
  preset.placement?.prepare();
  function modalOf(arriving, state) {
    if (preset.modal === void 0) {
      return;
    }
    return {
      modal: arriving.modal ?? (state.presentation === "sheet" ? true : preset.modal)
    };
  }
  function updateModal() {
    const patch = modalOf(options(), store.get());
    if (patch) {
      store.set(patch);
    }
  }
  function dismiss(reason, details) {
    if (rules2?.dismiss) {
      rules2.dismiss(reason, details);
    } else {
      control.hide({ reason, ...details });
    }
  }
  const popup = createPopupLayer({
    ...config.behavior,
    preset: preset.behavior,
    position: preset.placement?.position,
    owner: { component: context.label, id: context.id },
    store,
    trigger: triggerElement2,
    returnTrigger: openedFrom,
    contains: (target, event) => rules2?.contains ? rules2.contains(target, event) : !!triggerElement2()?.contains(target) || !!press2?.contains(target, event),
    close: dismiss,
    modal: () => rules2?.modal?.() ?? modalTriple(store.get().modal),
    parent: () => rules2?.parent?.(),
    persistent: () => rules2?.persistent?.() ?? [],
    finalFocus: () => contentProps().finalFocus,
    takesEscape: rules2?.takesEscape,
    onEscape: (event) => rules2?.onEscape ? rules2.onEscape(event) : dismiss("escape-key", { event, focus: true }),
    onShow(layer) {
      const cleanup = rules2?.onShow?.(layer);
      const el = modality2 && popup.element();
      if (!el) {
        return cleanup;
      }
      const untrack = modality2(el);
      return () => {
        cleanup?.();
        untrack();
      };
    },
    onOpenChange(open, closed) {
      rules2?.onOpenChange?.(open, closed);
      group?.change(open);
      hover?.change(open);
      if (open) {
        presentation?.open();
        updateModal();
        return;
      }
      hover?.clear();
      focus?.clear();
    },
    onOpenChangeComplete(open, closed) {
      rules2?.onOpenChangeComplete?.(open, closed);
      options().onOpenChangeComplete?.(open);
    }
  });
  const control = createOpenSteps({
    dismissal,
    popup,
    store,
    payload: preset.payload?.(
      store,
      (payload, details) => change("payload", payload, details)
    ),
    change: (open, details) => change("open", open, { ...details, ...rules2?.details?.() }),
    onDestroy: context.onDestroy,
    // Read on every close, once the rules exist.
    get returnFocus() {
      return rules2?.returnFocus;
    },
    rules: {
      // A pending hover open or close never fires once something else opens it.
      open(request, open) {
        hover?.clear();
        group?.opening(request.event);
        if (rules2?.open) {
          rules2.open(request, open);
        } else {
          open();
        }
      },
      // Another trigger that shares the open popup takes it over, with its payload.
      reopen(request) {
        hover?.clear();
        if (rules2?.reopen) {
          return rules2.reopen(request);
        }
        const { trigger, payload, payloadReason, event } = request;
        if (trigger !== void 0 && trigger !== store.get().trigger) {
          control.takeOver({ trigger, payload, reason: payloadReason, event });
        }
      },
      close(request, close) {
        hover?.closing();
        return rules2?.close ? rules2.close(request, close) : close();
      }
    }
  });
  updateModal();
  deriveFromOptions(
    context,
    ["modal"],
    (synced, state, arriving) => modalOf(arriving, { ...state, ...synced })
  );
  let modalShown = store.get().modal;
  store.subscribe(() => {
    const { modal } = store.get();
    if (modal === modalShown) {
      return;
    }
    modalShown = modal;
    popup.updateModal();
  });
  const features = {
    dismissal,
    presentation,
    press: press2,
    group,
    hover,
    focus,
    triggerName: triggerName2,
    rules: rules2
  };
  const controller = {
    ...control.api,
    getPayload: () => store.get().payload,
    focus: () => triggerElement2()?.focus()
  };
  return {
    ...controller,
    // Internal. Used by parts and adapters: the core the features share, with
    // them and what the parts call.
    internal: Object.assign(core, features)
  };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/focus/roving-focus.js
var stops = /* @__PURE__ */ new WeakMap();
function rovingStopOf(el) {
  return stops.get(el)?.();
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/text/apart.js
function apart(el, name) {
  const display2 = el.ownerDocument.defaultView?.getComputedStyle(el).display;
  return !!display2 && display2 !== "inline" && (!display2.startsWith("inline") || !!name.trim());
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/text/labels.js
function labelElements(el) {
  const labels = el.labels;
  return labels && typeof labels.item === "function" ? [...labels] : [];
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/text/accessible-name.js
var implicitRoles = [
  ["button", "button"],
  ["a[href]", "link"],
  ["input[type=checkbox][switch]", "switch"],
  ["input[type=checkbox]", "checkbox"],
  ["input[type=radio]", "radio"],
  ["input[type=range]", "slider"],
  ["dialog", "dialog"],
  ["h1, h2, h3, h4, h5, h6", "heading"]
];
var namedByContent = /* @__PURE__ */ new Set([
  "button",
  "cell",
  "checkbox",
  "columnheader",
  "gridcell",
  "heading",
  "link",
  "menuitem",
  "menuitemcheckbox",
  "menuitemradio",
  "option",
  "radio",
  "row",
  "rowheader",
  "switch",
  "tab",
  "treeitem"
]);
function roleOf(el) {
  const explicit = el.getAttribute("role")?.trim().split(/\s+/)[0];
  if (explicit) {
    return explicit;
  }
  return implicitRoles.find(([selector]) => el.matches(selector))?.[1] ?? "";
}
function isHidden(el) {
  if (el.hasAttribute("hidden") || el.getAttribute("aria-hidden") === "true") {
    return true;
  }
  const style = el.ownerDocument.defaultView?.getComputedStyle(el);
  return style?.display === "none" || style?.visibility === "hidden";
}
function byId(el, id) {
  const root = el.getRootNode();
  return root.getElementById?.(id) ?? null;
}
function labelledByOf(el) {
  return (el.getAttribute("aria-labelledby") ?? "").split(/\s+/).map((id) => id && byId(el, id)).filter((label) => !!label).map((label) => label.getAttribute("aria-label") ?? contentOf(label, true)).join(" ");
}
function embeddedName(el) {
  if (el.localName === "img") {
    return el.getAttribute("alt") ?? "";
  }
  if (el.localName === "fieldset") {
    const legend = [...el.children].find(
      (child) => child.localName === "legend"
    );
    return legend ? contentOf(legend) : "";
  }
  if (el.localName !== "svg") {
    return "";
  }
  return [...el.children].find((child) => child.localName === "title")?.textContent ?? "";
}
function nameWithin(el, labelling, hidden2) {
  if (el.matches("input, select, textarea")) {
    return "";
  }
  const own = !labelling && labelledByOf(el) || el.getAttribute("aria-label")?.trim() || embeddedName(el);
  if (own) {
    return ` ${own} `;
  }
  if (el.localName === "svg") {
    return "";
  }
  const content = contentOf(el, labelling, hidden2);
  const title = el.getAttribute("title");
  return content || (title ? ` ${title} ` : "");
}
function contentOf(el, labelling = false, hidden2) {
  let text = "";
  for (const node of el.childNodes) {
    if (node.nodeType === Node.TEXT_NODE) {
      text += node.nodeValue;
    } else if (node.nodeType === Node.ELEMENT_NODE) {
      hidden2 ??= isHidden(el);
      if (!hidden2 && isHidden(node)) {
        continue;
      }
      const name = nameWithin(node, labelling, hidden2);
      text += apart(node, name) ? ` ${name} ` : name;
    }
  }
  return text;
}
var collapse = (text) => text.replace(/\s+/g, " ").trim();
var labelsOf = (el) => labelElements(el).map((label) => contentOf(label)).join(" ");
var ariaLabelOf = (el) => el.getAttribute("aria-label") ?? "";
var contentNameOf = (el) => namedByContent.has(roleOf(el)) ? contentOf(el) : "";
var titleOf = (el) => el.getAttribute("title") ?? "";
var nameSources = [
  labelledByOf,
  ariaLabelOf,
  labelsOf,
  embeddedName,
  contentNameOf,
  titleOf
];
function firstName(el, sources) {
  for (const source of sources) {
    const name = collapse(source(el));
    if (name) {
      return name;
    }
  }
  return "";
}
function accessibleName(el) {
  return firstName(el, nameSources);
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/popups/popup-features.js
function initialFocusTarget(content, setting = "auto", preferred) {
  if (setting === "none") {
    return;
  }
  if (setting === "content") {
    return content;
  }
  if (setting === "auto") {
    const first = composedTabbables(content)[0];
    const stop = first && rovingStopOf(first);
    return preferred?.() ?? (stop && composedContains(content, stop) ? stop : first) ?? content;
  }
  if (typeof setting === "function") {
    return setting() ?? content;
  }
  if (typeof setting === "string") {
    return content.querySelector(setting) ?? content;
  }
  return isBrowser && setting instanceof HTMLElement ? setting : content;
}
function contentAnchor(el, setting, fallback) {
  if (typeof setting !== "string") {
    return setting ?? fallback();
  }
  const root = el.getRootNode();
  const own = root === el.ownerDocument ? null : root.querySelector(setting);
  return own ?? el.ownerDocument.querySelector(setting);
}
function placementOptions(props, defaults, arrow) {
  return {
    side: props.side ?? defaults.side ?? "bottom",
    align: props.align ?? defaults.align,
    sideOffset: props.sideOffset ?? defaults.sideOffset ?? 4,
    alignOffset: props.alignOffset ?? defaults.alignOffset ?? 0,
    collisionPadding: props.collisionPadding,
    arrow,
    arrowPadding: props.arrowPadding
  };
}
var placement = {
  position,
  prepare: () => whenKept(preparePosition),
  anchor: contentAnchor,
  options: placementOptions
};

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/popups/popup-modality.js
function popupModality(core) {
  return (el) => trackModality(
    el,
    modalityOf(core.popup.opener()),
    () => core.rules?.modalityKeys ? core.rules.modalityKeys() : [core.triggerElement()]
  );
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/popups/popup-payload.js
function createPopupPayload(store, change) {
  return {
    // Call before an open fires `onOpenChange`, so it reads the new payload.
    // Returns what puts the trigger and payload back, for an open that was canceled.
    opening(trigger, payload, details) {
      const previous = {
        trigger: store.get().trigger,
        payload: store.get().payload
      };
      if (trigger !== void 0) {
        store.set({ trigger });
      }
      change(payload, details);
      return () => {
        store.set({ trigger: previous.trigger });
        if (!change(previous.payload, details)) {
          store.set({ payload: previous.payload });
        }
      };
    },
    // Another trigger takes the open popup over, with its own payload.
    handOver(trigger, payload, details) {
      store.set({ trigger });
      change(payload, details);
    },
    // A controller opens the popup while it's open. A payload it passes
    // replaces the current one, like a handover, and the trigger key stays, as
    // when a controller opens it closed. Without a payload nothing changes.
    // Returns whether the payload changed, so the caller can move its anchor too.
    reopening(openOptions, details) {
      return "payload" in openOptions && change(openOptions.payload, details);
    }
  };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/popups/popup-presets.js
function sheetPresentation(core, dismissal) {
  const dialog = core.preset.behavior === "dialog";
  if (dialog) {
    core.store.set({ presentation: "dialog" });
  }
  return createPresentation(
    core.store,
    () => core.popup,
    () => core.rules?.presentation ? core.rules.presentation() : core.options().presentation,
    dialog ? "dialog" : "popover",
    dismissal
  );
}
var menuPreset = {
  payload: createPopupPayload,
  behavior: "menu",
  role: "menu",
  dismissal: createDismissal,
  placement,
  presentation: sheetPresentation,
  modality: popupModality
};
var selectPreset = {
  behavior: "select",
  modal: "pointer",
  dismissal: createDismissal,
  placement,
  presentation: sheetPresentation,
  modality: popupModality
};

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/forms/value.js
function prototypeValue(el) {
  return Object.getOwnPropertyDescriptor(Object.getPrototypeOf(el), "value");
}
function pageDocument(el) {
  const doc = el.ownerDocument;
  return doc.defaultView ? doc : globalThis.document ?? doc;
}
function afterReset(event, run) {
  setTimeout(() => {
    if (!event.defaultPrevented) {
      run();
    }
  });
}
function watchDocumentReset(input, run) {
  return onDocument(
    pageDocument(input),
    "reset",
    (event) => {
      if (event.target === input.form) {
        afterReset(event, run);
      }
    },
    true
  );
}
var scriptWrites = /* @__PURE__ */ new Set();
function writeFromScript(el, write) {
  if (scriptWrites.has(el)) {
    return write();
  }
  scriptWrites.add(el);
  try {
    write();
  } finally {
    scriptWrites.delete(el);
  }
}
function writingFromScript(el) {
  for (let node = el; node; node = node.parentElement) {
    if (scriptWrites.has(node)) {
      return true;
    }
  }
  return false;
}
function writeValue(el, value, options) {
  if (options?.asUser && !writingFromScript(el)) {
    prototypeValue(el).set.call(el, value);
    el.dispatchEvent(new Event("input", { bubbles: true, composed: true }));
  } else if (el.value !== value) {
    el.value = value;
  }
}
function keepsValueOnReset(value, defaultValue) {
  return value !== void 0 && defaultValue === void 0;
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/forms/form.js
var internalsOf = /* @__PURE__ */ new WeakMap();
var focusOf = /* @__PURE__ */ new WeakMap();
function focusWith(el, focus) {
  focusOf.set(el, focus);
  return () => {
    if (focusOf.get(el) === focus) {
      focusOf.delete(el);
    }
  };
}
function focusControl(el) {
  const focus = focusOf.get(el);
  if (focus) {
    focus();
  } else {
    el.focus();
  }
}
var focusing = /* @__PURE__ */ new WeakSet();
function claimInvalidFocus(el, form) {
  const owner = form ?? el.ownerDocument;
  if (focusing.has(owner)) {
    return;
  }
  focusing.add(owner);
  setTimeout(() => focusing.delete(owner));
  focusControl(el);
}
function attachFormInternals(el, internals, bind2) {
  internalsOf.set(el, { internals, bind: bind2 });
}
function formInternals(el) {
  return el ? internalsOf.get(el)?.internals : void 0;
}
var messages = /* @__PURE__ */ new Map();
function valueMissingMessage(type) {
  if (typeof document === "undefined") {
    return "";
  }
  if (!messages.has(type)) {
    const control = type === "select" ? document.createElement("select") : Object.assign(document.createElement("input"), { type });
    control.name = "message";
    control.required = true;
    messages.set(type, control.validationMessage);
  }
  return messages.get(type);
}
var validityListeners = /* @__PURE__ */ new Set();
function validityChanged(el) {
  validityListeners.forEach((listener) => listener(el));
}
function dispatchChange(el, types = ["input", "change"]) {
  if (!el || writingFromScript(el)) {
    return;
  }
  queueMicrotask(() => {
    if (!el.isConnected) {
      return;
    }
    if (types.includes("input")) {
      el.dispatchEvent(new Event("input", { bubbles: true, composed: true }));
    }
    if (types.includes("change")) {
      el.dispatchEvent(new Event("change", { bubbles: true }));
    }
  });
}
function fieldsetDisabled(el) {
  for (let node = el.parentElement; node; node = node.parentElement) {
    if (!(node instanceof HTMLFieldSetElement) || !node.disabled) {
      continue;
    }
    const legend = node.querySelector(":scope > legend");
    if (!legend?.contains(el)) {
      return true;
    }
  }
  return false;
}
var hiddenInputStyle = `${visuallyHiddenStyle};opacity:0;pointer-events:none`;
var hiddenInputRule = `@layer ui-sdk{:where(:is(input,textarea)[data-slot][aria-hidden="true"][tabindex="-1"]){${hiddenInputStyle}}}`;
function associate(input, options) {
  const unwatchReset = watchDocumentReset(input, () => {
    options.reset();
    options.write();
  });
  const onFocus = () => options.focus();
  input.addEventListener("focus", onFocus);
  const written = () => `${input.checked} ${input.value}`;
  let unpinned;
  const onInvalid = () => {
    if (unpinned) {
      return;
    }
    const held2 = written();
    input.style.inset = "auto";
    unpinned = options.subscribe(() => {
      if (written() !== held2 || input.validity.valid) {
        unpinned?.();
        unpinned = void 0;
        input.style.inset = "0";
      }
    });
  };
  input.addEventListener("invalid", onInvalid);
  const unwatchFieldsets = watchFieldsets(input, options.disabled);
  return () => {
    unwatchReset();
    unpinned?.();
    input.removeEventListener("focus", onFocus);
    input.removeEventListener("invalid", onInvalid);
    unwatchFieldsets();
  };
}
var moves = /* @__PURE__ */ new WeakMap();
function watchFieldsets(el, onChange) {
  let disabled;
  let observer;
  let active2 = true;
  const check = () => {
    let lastFieldset = null;
    let now = false;
    for (let node = el.parentElement; node; node = node.parentElement) {
      if (node instanceof HTMLFieldSetElement) {
        lastFieldset = node;
        if (!now && node.disabled) {
          const legend = node.querySelector(":scope > legend");
          if (!legend?.contains(el)) {
            now = true;
          }
        }
      }
    }
    if (lastFieldset && typeof MutationObserver !== "undefined") {
      observer ??= new MutationObserver(check);
      observer.disconnect();
      for (let node = el.parentElement; node; node = node.parentElement) {
        observer.observe(node, {
          childList: true,
          attributeFilter: ["disabled"]
        });
        if (node === lastFieldset) {
          break;
        }
      }
    } else {
      observer?.disconnect();
    }
    if (now !== disabled) {
      onChange(disabled = now);
    }
  };
  const watch = () => {
    if (!active2) {
      return;
    }
    check();
    moves.set(el, check);
  };
  if (el.isConnected) {
    watch();
  } else {
    queueMicrotask(watch);
  }
  return () => {
    active2 = false;
    observer?.disconnect();
    moves.delete(el);
  };
}
var elementMoved = (el) => moves.get(el)?.();
var isDisabled = (state) => state.disabled || state.formDisabled;
function bindValueInput(input, options) {
  const write = () => writeValue(input, options.value());
  write();
  const onChange = (event) => {
    if (!trusted(event) || input.value === options.value()) {
      return;
    }
    options.autofill?.(input.value);
    write();
  };
  input.addEventListener("change", onChange);
  const cleanups = [
    options.subscribe(write),
    associate(input, { ...options, write }),
    () => input.removeEventListener("change", onChange)
  ];
  return () => cleanups.forEach((cleanup) => cleanup());
}
function bindInternals(el, options) {
  const attached2 = internalsOf.get(el);
  return attached2 ? attached2.bind(el, attached2.internals, options) : () => {
  };
}
var labelCount = globalThis[/* @__PURE__ */ Symbol.for("ui-sdk.label-ids@1")] ??= { count: 0 };
function nameFromLabels(el, target = el) {
  return formInternals(el) ? labelledBy(target, () => labelsOf2(el), el) : () => {
  };
}
function labelsOf2(el) {
  const labels = [];
  const around = el.closest("label");
  if (around?.control === el) {
    labels.push(around);
  }
  if (el.id) {
    const root = el.getRootNode();
    root.querySelectorAll(`label[for="${CSS.escape(el.id)}"]`).forEach((label) => {
      if (label !== around && label.control === el) {
        labels.push(label);
      }
    });
  }
  return labels.sort(documentOrder);
}
function labelledBy(el, findLabels, watch = el) {
  let written;
  const update = () => {
    const current = el.getAttribute("aria-labelledby");
    if (current !== null && current !== written) {
      return;
    }
    if (el.hasAttribute("aria-label")) {
      if (written !== void 0) {
        el.removeAttribute("aria-labelledby");
      }
      written = void 0;
      return;
    }
    const labels = findLabels();
    for (const label of labels) {
      if (!label.id) {
        label.id = `ui-sdk-native-label-${++labelCount.count}`;
      }
    }
    const ids = labels.map((label) => label.id).join(" ");
    if (!ids) {
      if (written !== void 0) {
        el.removeAttribute("aria-labelledby");
      }
      written = void 0;
      return;
    }
    written = ids;
    if (current !== ids) {
      el.setAttribute("aria-labelledby", ids);
    }
  };
  queueMicrotask(update);
  watch.addEventListener("focusin", update);
  return () => watch.removeEventListener("focusin", update);
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/lists/listbox-listing.js
var noListing = {};
function keepListing(store, listbox, selection) {
  let last;
  deriveState(
    { store },
    ["listing"],
    (state) => {
      const inputs = [
        ...listbox.listingInputs(),
        ...selection?.inputs() ?? []
      ];
      if (!last || !sameValue(inputs, last.inputs)) {
        const next = listbox.listing(
          selection?.entry,
          selection?.selectedKeys?.(),
          state.listing
        );
        last = {
          inputs,
          listing: sameEntries(state.listing, next) ? state.listing : next
        };
      }
      return { listing: last.listing };
    },
    { live: false }
  );
}
function sameEntries(a, b) {
  for (const key in a) {
    if (a[key] !== b[key]) {
      return false;
    }
  }
  for (const key in b) {
    if (typeof a[key] !== "string") {
      return false;
    }
  }
  return true;
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/bound-keys.js
var queued = /* @__PURE__ */ new WeakMap();
function later(store, edit) {
  const waiting = queued.get(store);
  if (waiting) {
    return void waiting.push(edit);
  }
  const edits = [edit];
  queued.set(store, edits);
  afterBind(() => {
    queued.delete(store);
    const draft = {};
    for (const run of edits) {
      run(draft);
    }
    store.set(draft);
  });
}
function keyWhileBound(store, field, key) {
  const edit = (change) => later(store, (draft) => {
    draft[field] = change(
      draft[field] ?? store.get()[field]
    );
  });
  let bound = true;
  let added = false;
  edit((keys) => {
    if (!bound) {
      return keys;
    }
    added = true;
    return [...keys, key];
  });
  return () => {
    bound = false;
    edit((keys) => {
      if (!added) {
        return keys;
      }
      const index = keys.indexOf(key);
      return index === -1 ? keys : keys.filter((_, at) => at !== index);
    });
  };
}
function flagWhileBound(store, key, { now = false } = {}) {
  const flag = (value) => now ? store.set({ [key]: value }) : later(store, (draft) => draft[key] = value);
  flag(true);
  return () => flag(false);
}
function settleFlag(store, key) {
  later(store, (draft) => {
    if (draft[key] === void 0 && store.get()[key] === null) {
      draft[key] = false;
    }
  });
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/lists/listbox-parts.js
var noItems = [];
var listStepKeys = [
  "ArrowDown",
  "ArrowUp",
  "PageDown",
  "PageUp",
  "ctrl+n",
  "ctrl+p"
];
var isLocked = (state) => isDisabled(state) || state.readOnly;
var formAttrs = (state) => ({
  "data-disabled": isDisabled(state) ? "" : void 0,
  "data-readonly": state.readOnly ? "" : void 0,
  "data-required": state.required ? "" : void 0
});
function stashContent(el, shown, subscribe2) {
  const stash = el.ownerDocument.createDocumentFragment();
  const write = () => {
    if (shown() && stash.childNodes.length) {
      el.append(stash);
    } else if (!shown() && el.childNodes.length) {
      stash.append(...Array.from(el.childNodes));
    }
  };
  write();
  const unsubscribe = subscribe2(write);
  return () => {
    unsubscribe();
    if (stash.childNodes.length) {
      el.append(stash);
    }
  };
}
function warnIfUnnamed(el, message, from, named2 = () => false) {
  if (!isBrowser) {
    return;
  }
  setTimeout(() => {
    if (!el.isConnected || named2() || el.getAttribute("aria-labelledby") || el.getAttribute("aria-label") || labelsOf2(el).length) {
      return;
    }
    warn(message, from);
  }, 300);
}
function positionAttrs(index, listbox) {
  if (index === void 0) {
    return {};
  }
  return {
    "aria-posinset": String(index + 1),
    "aria-setsize": String(listbox.entries().length)
  };
}
function registerItem(el, {
  api,
  key,
  props
}) {
  return api.internal.listbox.register(key, el, () => {
    const latest = api.internal.itemProps(key) ?? props;
    return {
      value: latest.value,
      label: latest.label,
      keywords: latest.keywords,
      disabled: latest.disabled,
      group: latest.group,
      index: latest.index
    };
  });
}
function bindItem(el, { api, key, props }) {
  const unregister = registerItem(el, { api, key, props });
  if (api.internal.selection.isSelected(key, props.value)) {
    api.internal.selection.queueLabels();
  }
  return unregister;
}
function optionGroupPart() {
  return {
    // Its id is made for it, and names the group its items and label are in.
    props: { id: "id" },
    role: "group",
    attrs: (state, { id, key, api }) => ({
      "aria-labelledby": groupLabelledBy(state, id, key),
      hidden: api.internal.listbox.groupMatches(key) ? void 0 : ""
    })
  };
}
var groupLabelledBy = (state, id, group) => state.groupLabels.includes(group) ? `${id}-group-${idPart(group)}` : void 0;
function optionSeparatorPart() {
  return {
    role: "none",
    attrs: (state, { api }) => ({
      "aria-hidden": "true",
      hidden: api.internal.filterQuery() && !state.items ? "" : void 0
    })
  };
}
function emptyPart() {
  const isEmpty = (state, api) => api.internal.isEmpty(state);
  return {
    // Internal: passed by renderers.
    props: { stash: "boolean" },
    state: (state, { api }) => ({
      loading: state.status === "loading",
      empty: isEmpty(state, api),
      query: state.query
    }),
    role: "status",
    attrs: (state, { api }) => ({
      "aria-live": "polite",
      "aria-atomic": "true",
      "data-empty": isEmpty(state, api) ? "" : void 0,
      "data-loading": state.status === "loading" ? "" : void 0
    }),
    bind(el, { api, store, props }) {
      if (props.stash) {
        return stashContent(
          el,
          () => isEmpty(store.get(), api),
          store.subscribe
        );
      }
    }
  };
}
function statusPart() {
  return {
    state: (state, { api }) => ({
      status: state.status,
      loading: state.status === "loading",
      count: api.internal.itemCount()
    }),
    role: "status",
    attrs: (state) => ({
      "aria-live": "polite",
      "aria-atomic": "true",
      "data-loading": state.status === "loading" ? "" : void 0
    })
  };
}
function rootPart({
  focusOnSelfClick
}) {
  return {
    attrs: (state) => ({ ...formAttrs(state), ...openAttrs(state.open) }),
    bind: (el, context) => bindFormRoot(el, context, { focusOnSelfClick })
  };
}
function bindFormRoot(el, { api, store }, { focusOnSelfClick }) {
  const { selection } = api.internal;
  const unbind = bindInternals(el, {
    value: () => {
      const keys = selection.keys();
      return store.get().multiple ? keys : keys[0] ?? null;
    },
    name: () => store.get().name,
    state: () => JSON.stringify(selection.keys()),
    restore: api.internal.restore,
    valueMissing: () => store.get().required && selection.keys().length === 0,
    message: () => valueMissingMessage("select"),
    anchor: api.internal.controlElement,
    focus: api.focus,
    reset: api.internal.reset,
    disabled: api.internal.setFormDisabled,
    subscribe: store.subscribe
  });
  let unname = () => {
  };
  queueMicrotask(() => {
    const control = api.internal.controlElement();
    if (control) {
      unname = nameFromLabels(el, control);
    }
  });
  const onClick = (event) => {
    if (event.target === el) {
      api.focus();
    }
  };
  if (focusOnSelfClick) {
    el.addEventListener("click", onClick);
  }
  return () => {
    unbind();
    unname();
    el.removeEventListener("click", onClick);
  };
}
function hiddenInputPart(slot) {
  return {
    attrs: (state, { id, api }) => {
      const keys = api.internal.selection.keysOf(state.value);
      return {
        id: `${id}-${slot}`,
        name: state.multiple ? void 0 : state.name,
        value: state.multiple ? keys.join(",") : keys[0] ?? "",
        form: state.form,
        autocomplete: state.autoComplete,
        required: state.required ? "" : void 0,
        disabled: state.disabled ? "" : void 0,
        "aria-hidden": "true",
        tabindex: "-1",
        style: hiddenInputStyle
      };
    },
    bind: (el, { api, store }) => bindValueInput(el, {
      value: () => {
        const keys = api.internal.selection.keys();
        return store.get().multiple ? keys.join(",") : keys[0] ?? "";
      },
      subscribe: store.subscribe,
      focus: api.focus,
      autofill: api.internal.autofill,
      reset: api.internal.reset,
      disabled: api.internal.setFormDisabled
    })
  };
}
function valueInputPart() {
  return {
    props: { value: "string" },
    attrs: (state, { props }) => ({
      type: "hidden",
      name: state.name,
      value: props.value,
      form: state.form,
      disabled: isDisabled(state) ? "" : void 0
    })
  };
}
function itemIndicatorPart() {
  return {
    // Its id is made for it, and its item is the one it's inside, which every
    // renderer fills in, so `item` is set by the time it's read.
    props: {
      item: { kind: "string", from: "item.value", required: true },
      keepMounted: "boolean",
      id: "id"
    },
    present: (state, { props, api }) => !!props.keepMounted || api.internal.selection.isSelected(props.item),
    state: (state, { props, api }) => ({
      selected: api.internal.selection.isSelected(props.item)
    }),
    attrs: (state, { props, api }) => ({
      "aria-hidden": "true",
      "data-selected": api.internal.selection.isSelected(props.item) ? "" : void 0
    }),
    bind: (el, { api, props }) => api.internal.selection.isSelected(props.item) ? animateEntering(el) : void 0
  };
}
function groupLabelPart() {
  return {
    // Its group is the one it's inside, which every renderer fills in. The
    // group's id keys it too, so labels of two groups are two parts.
    props: {
      id: { kind: "string", from: "group.id", required: true },
      group: { kind: "string", from: "group.id", required: true }
    },
    attrs: (state, { id, props }) => ({
      id: `${id}-group-${idPart(props.group)}`
    }),
    bind: (el, { store, props }) => keyWhileBound(store, "groupLabels", props.group)
  };
}
function arrowPart() {
  return {
    // A sheet isn't placed against the trigger, so there's nothing to point at.
    present: (state) => state.presentation !== "sheet",
    state: (state) => ({ open: state.open }),
    attrs: (state) => ({ "aria-hidden": "true", ...openAttrs(state.open) }),
    // An arrow that binds after its list was placed points at the trigger at once.
    bind(_, { api }) {
      api.internal.popup.checkPlacement();
    }
  };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/lists/listbox-control.js
function initialListControlState(options, query = options.query ?? options.defaultQuery ?? "") {
  const empty = () => options.multiple ? [] : null;
  const value = options.value !== void 0 ? options.value : options.defaultValue ?? empty();
  return {
    open: options.defaultOpen ?? false,
    mounted: options.open ?? options.defaultOpen ?? false,
    payload: void 0,
    titled: false,
    described: false,
    modal: false,
    value,
    initial: options.defaultValue ?? empty(),
    highlighted: null,
    trigger: null,
    prepared: false,
    listed: false,
    multiple: !!options.multiple,
    disabled: !!options.disabled,
    readOnly: !!options.readOnly,
    required: !!options.required,
    name: options.name,
    form: options.form,
    formDisabled: false,
    items: options.items,
    labels: 0,
    icons: 0,
    pageLocale: null,
    query,
    composingFrom: null,
    focusInList: false,
    status: options.status ?? "idle",
    mounts: 0,
    settled: false,
    presentation: "popover",
    groupLabels: [],
    listing: noListing
  };
}
function syncListControlState(options) {
  return {
    multiple: !!options.multiple,
    disabled: !!options.disabled,
    readOnly: !!options.readOnly,
    required: !!options.required,
    name: options.name,
    form: options.form,
    items: options.items,
    status: options.status ?? "idle",
    // Like a native control's default, changing it changes what a reset returns to.
    ...options.defaultValue === void 0 ? {} : { initial: options.defaultValue },
    ...options.open === void 0 ? {} : { open: options.open },
    ...options.value === void 0 ? {} : { value: options.value },
    ...options.query === void 0 ? {} : { query: options.query }
  };
}
function createListControl(context, config) {
  const { id, store, options, element: element2 } = context;
  const change = createChange(context);
  const toKey = (value) => itemKey(value, options().itemToValue);
  const loadMore = createLoadMore({
    count: () => listbox.count(),
    query: config.query,
    status: () => store.get().status,
    onLoadMore: () => options().onLoadMore
  });
  let mountsQueued = false;
  const listbox = createFilteredListbox({
    store,
    onDestroy: context.onDestroy,
    focus: config.focus,
    items: () => store.get().items,
    emptyItems: () => options().emptyItems,
    showEmpty: config.showEmpty,
    toKey,
    filter: config.filter,
    rank: () => typeof options().filter === "function",
    query: config.query,
    loop: () => options().loop ?? true,
    skipDisabled: true,
    active: () => store.get().open,
    blocked: config.blocked ? (entry) => config.blocked(entry, selection) : void 0,
    onHighlight: (key, index, event) => options().onHighlight?.(
      key === null || isSelectAll(key) || config.skip?.(key) ? null : listbox.valueOf(key) ?? null,
      { index, event }
    ),
    onLastReached: loadMore.reached,
    container: config.container ?? (() => element2("list") ?? config.contentElement()),
    scrollRoot: config.contentElement,
    // Parts that depend on the list, like the empty message and groups, update once per batch of items mounting.
    onRegister() {
      if (mountsQueued) {
        return;
      }
      mountsQueued = true;
      afterBind(() => {
        mountsQueued = false;
        store.set({ mounts: store.get().mounts + 1 });
      });
    }
  });
  const selection = createValueSelection({
    store,
    options,
    listbox,
    toKey,
    onDestroy: context.onDestroy
  });
  const formElement = () => {
    const root = element2("root");
    if (formInternals(root)) {
      return root;
    }
    return element2("form-input");
  };
  function setValue(value, {
    reason = "imperative",
    event
  } = {}) {
    const state = store.get();
    if (reason !== "reset" && (isDisabled(state) || state.readOnly)) {
      return false;
    }
    selection.stopRestoring();
    const done = change("value", value, {
      reason,
      event
    });
    if (done && reason !== "reset" && reason !== "restore") {
      dispatchChange(formElement());
    }
    return done;
  }
  const hasValueIcon = () => context.props("value-icon") !== void 0;
  const needsList = () => store.get().items || options().itemToLabel ? hasValueIcon() && selection.keys().length > 0 : selection.needsItems(hasValueIcon());
  const internal = {
    options,
    listbox,
    selection,
    store,
    changeValue: setValue,
    hasValueIcon,
    needsList,
    loadMore,
    matchMode: () => matchMode(options().filter ?? "contains"),
    // Whether no item matches. Composed items register once the content binds.
    isEmpty: (state) => (!!state.items || state.settled) && listbox.count() === 0,
    itemCount: () => listbox.count(),
    // The id aria-activedescendant points at, once that element is in the page.
    activeDescendant(state) {
      const { highlighted } = state;
      if (!state.open || state.focusInList || highlighted === null) {
        return void 0;
      }
      if (!listbox.element(highlighted)?.isConnected) {
        return void 0;
      }
      return optionId(id, highlighted);
    },
    formElement,
    keyOf: toKey,
    isSelected: selection.isSelected,
    labels: selection.labels,
    queueLabels: selection.queueLabels,
    serialized: selection.keys,
    arrowElement: () => element2("arrow"),
    // Web components read `default-value` as keys when items come later. Once
    // they arrive, a value that still names them takes their values, with no
    // change: it's still the default.
    adoptValue: (value) => store.set({ value }),
    setFormDisabled(formDisabled) {
      store.set({ formDisabled });
    },
    // The browser restores a disabled or read-only control too, as a native one.
    restore(saved) {
      selection.restore(
        saved,
        (value) => change("value", value, {
          reason: "restore"
        })
      );
    }
  };
  return {
    change,
    toKey,
    loadMore,
    listbox,
    selection,
    formElement,
    setValue,
    hasValueIcon,
    needsList,
    internal
  };
}
function activateOption(listbox, key, choose, event) {
  const el = listbox.element(key);
  if (el?.matches("a[href]")) {
    return el.click();
  }
  choose(key, event);
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/lists/listbox-keyboard.js
var PAGE = 10;
function listStep(event, { apple: apple2 }) {
  const { key } = event;
  if (key === "ArrowDown") {
    return event.metaKey ? "last" : 1;
  }
  if (key === "ArrowUp") {
    return event.metaKey ? "first" : -1;
  }
  if (key === "PageDown") {
    return PAGE;
  }
  if (key === "PageUp") {
    return -PAGE;
  }
  const emacs = apple2 && event.ctrlKey && !event.metaKey && !event.altKey && !event.shiftKey;
  if (emacs && key === "n") {
    return 1;
  }
  if (emacs && key === "p") {
    return -1;
  }
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/components/select/select-keyboard.js
var HOLD_MS = 200;
var DRAG_PX = 4;
function createSelectKeyboard({
  store,
  listbox,
  selection,
  show,
  hide,
  choose,
  setValue,
  prepare,
  searchElement,
  popupKeyDown
}) {
  let pressClick = false;
  function triggerTypeahead(event) {
    const state = store.get();
    if (state.multiple || state.readOnly || isDisabled(state)) {
      return false;
    }
    const found2 = listbox.search(event.key, selection.keys()[0] ?? null);
    if (!found2) {
      return event.key !== " ";
    }
    const entry = listbox.find(found2.key) ?? found2;
    listbox.remember(entry.key, entry.label, entry.value);
    setValue(entry.value, { reason: "list-navigation", event });
    return true;
  }
  function onTriggerKeyDown(event, trigger) {
    const { open, virtualFocus, searchable, focusInList } = store.get();
    if (open) {
      if (virtualFocus && !searchable && !focusInList) {
        onListKeyDown(event, trigger);
      }
      return;
    }
    if (event.key === " " && listbox.typing()) {
      event.preventDefault();
      if (triggerTypeahead(event)) {
        return;
      }
    }
    const focus = initialHighlightFor(event.key);
    if (focus) {
      event.preventDefault();
      show({ event, by: "keyboard", focus });
      return;
    }
    const nativeButton = trigger?.tagName === "BUTTON";
    if (!nativeButton && (event.key === "Enter" || event.key === " ")) {
      event.preventDefault();
      show({ event, by: "keyboard" });
      return;
    }
    if (isTypeaheadKey(event) && event.key !== " ") {
      prepare();
      if (triggerTypeahead(event)) {
        event.preventDefault();
      }
    }
  }
  function onContentKeyDown(event) {
    if (event.target === searchElement()) {
      return;
    }
    onListKeyDown(event);
  }
  function onListKeyDown(event, trigger) {
    const { highlighted } = store.get();
    if (event.altKey && event.key === "ArrowDown") {
      return;
    }
    if (event.altKey && event.key === "ArrowUp") {
      return chooseAndClose(event);
    }
    const step = selectStep(event, { field: false });
    if (step !== void 0) {
      return moveHighlight(event, step);
    }
    switch (event.key) {
      case "Tab":
        if (trigger) {
          return hide({ reason: "focus-out", event, focus: false });
        }
        return popupKeyDown(event);
      case "Escape":
        return popupKeyDown(event);
      case "Enter":
      case " ":
        return activate(event, highlighted);
    }
    if (isTypeaheadKey(event)) {
      highlightTyped(event, highlighted);
    }
  }
  function moveHighlight(event, step) {
    event.preventDefault();
    listbox.move(step, event);
  }
  function chooseAndClose(event) {
    const { highlighted, multiple } = store.get();
    event.preventDefault();
    if (highlighted !== null && !multiple) {
      choose(highlighted, event);
    } else {
      hide({ reason: "item-press", event });
    }
  }
  function activate(event, highlighted) {
    if (event.key === " " && listbox.typing()) {
      if (highlightTyped(event, highlighted)) {
        return;
      }
      listbox.resetTyping();
    }
    event.preventDefault();
    if (highlighted === null) {
      return;
    }
    activateOption(listbox, highlighted, choose, event);
  }
  function highlightTyped(event, highlighted) {
    const found2 = listbox.search(event.key, highlighted);
    if (!found2) {
      return false;
    }
    event.preventDefault();
    listbox.highlight(found2.key, { event });
    return true;
  }
  function pointerPress(trigger, event) {
    pressClick = true;
    const opening = !store.get().open;
    if (opening) {
      show({ event, by: "pointer" });
    } else {
      hide({ reason: "trigger-press", event });
    }
    const start = { x: event.clientX, y: event.clientY };
    const off = on(trigger.ownerDocument, "pointerup", (up) => {
      off();
      const target = up.composedPath()[0];
      if (!composedContains(trigger, target)) {
        pressClick = false;
      }
      if (!opening) {
        return;
      }
      const held2 = up.timeStamp - event.timeStamp >= HOLD_MS;
      const moved = Math.hypot(up.clientX - start.x, up.clientY - start.y) > DRAG_PX;
      if (!held2 && !moved || composedContains(trigger, target)) {
        return;
      }
      const option = composedClosest(target, '[role="option"]');
      const entry = option && listbox.entries().find((entry2) => listbox.element(entry2.key) === option);
      if (entry) {
        choose(entry.key, up);
      }
    });
  }
  return {
    onTriggerKeyDown,
    onContentKeyDown,
    pointerPress,
    // Whether the click that just happened follows a press that already opened or closed the list.
    consumePressClick() {
      const pressed = pressClick;
      pressClick = false;
      return pressed;
    }
  };
}
function selectStep(event, { field }) {
  if (event.key === "PageUp" || !field && event.key === "Home") {
    return "first";
  }
  if (event.key === "PageDown" || !field && event.key === "End") {
    return "last";
  }
  return listStep(event, { apple: isApple() });
}
function initialHighlightFor(key) {
  if (key === "ArrowDown" || key === "ArrowUp") {
    return "selected";
  }
  if (key === "Home") {
    return "first";
  }
  if (key === "End") {
    return "last";
  }
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/components/select/select-api.js
var virtual = (state) => (state.searchable || state.virtualFocus) && !state.focusInList;
function initialSelectState(options) {
  return {
    ...initialListControlState(options),
    labeled: null,
    autoComplete: options.autoComplete,
    placeholder: options.placeholder,
    searchable: false,
    virtualFocus: !!options.virtualFocus
  };
}
function syncSelectState(options) {
  return {
    ...syncListControlState(options),
    virtualFocus: !!options.virtualFocus,
    autoComplete: options.autoComplete,
    placeholder: options.placeholder
  };
}
function selectApiBody(context) {
  const { id, store, options, element: element2 } = context;
  deriveOpen(
    context,
    ["highlighted", "prepared"],
    (open) => open ? void 0 : { highlighted: null, prepared: true }
  );
  let pendingFocus = "selected";
  let alignOffset;
  const triggerElement2 = () => element2("trigger");
  const focusTrigger = (options2) => triggerElement2()?.focus(options2);
  const contentElement = () => popup.element() ?? element2("content");
  const searchElement = () => element2("input");
  const searching2 = () => virtual(store.get());
  const filterQuery = () => {
    const { searchable, mounted, query, composingFrom } = store.get();
    return searchable && mounted ? composingFrom ?? query : "";
  };
  let pointerX = NaN;
  let pointerY = NaN;
  const listControl = createListControl(context, {
    focus: () => searching2() ? "virtual" : "real",
    showEmpty: () => store.get().searchable && store.get().mounted && !(store.get().composingFrom ?? store.get().query).trim(),
    filter: () => store.get().searchable ? options().filter ?? "contains" : void 0,
    query: filterQuery,
    contentElement
  });
  const { change, listbox, selection, setValue, needsList } = listControl;
  keepListing(store, listbox, {
    entry: (key, value) => selection.isSelected(key, value) ? "s" : "",
    selectedKeys: () => options().isItemEqualToValue ? void 0 : selection.keys(),
    inputs: () => [store.get().value]
  });
  const hooks = {};
  const kit = createPopup(context, {
    preset: selectPreset,
    rules: () => ({
      dismiss(reason, { event, focus }) {
        if (reason === "focus-out") {
          triggerElement2()?.focus({ preventScroll: true });
          return hide({ reason, event, focus: false });
        }
        hide({ reason, event, focus });
      },
      onOpenChange(open) {
        if (open) {
          return;
        }
        alignOffset = void 0;
        listbox.resetTyping();
        store.set({ highlighted: null });
      },
      onOpenChangeComplete(open, closed) {
        if (!closed) {
          return;
        }
        store.set({ focusInList: false });
        if (store.get().query) {
          setQuery("", closed.reason);
        }
      },
      onShow() {
        if (store.get().presentation === "sheet") {
          queueMicrotask(revealSelected);
        }
      },
      open(request, open) {
        const { event, by } = request;
        if (isDisabled(store.get())) {
          return;
        }
        pendingFocus = request.focus ?? "selected";
        const intoList = opensIntoList(event);
        store.set({ focusInList: intoList });
        open(intoList ? "keyboard" : by ?? openerOf(event));
      }
    })
  });
  const { control, popup } = kit.internal;
  const presentation = kit.internal.presentation;
  const { show, hide } = control;
  function revealSelected() {
    const selected = listbox.entries().find((entry) => selection.isSelected(entry.key, entry.value));
    const el = selected && listbox.element(selected.key);
    if (el) {
      revealInList(el, contentElement());
    }
  }
  const chosenFocus = () => (kit.internal.contentProps().initialFocus ?? "auto") !== "auto";
  function initialFocus() {
    const list = listbox.entries().filter((entry) => !entry.pinned && !listbox.disabled(entry));
    const selected = list.find(
      (entry) => selection.isSelected(entry.key, entry.value)
    );
    const target = pendingFocus === "last" ? list.at(-1) : pendingFocus === "first" ? list[0] : selected ?? list[0];
    pendingFocus = "selected";
    const setting = kit.internal.contentProps().initialFocus ?? "auto";
    const content = contentElement();
    const chosen = setting === "auto" || !content ? null : initialFocusTarget(content, setting);
    const focusedItem = chosen && list.find((entry) => listbox.element(entry.key)?.contains(chosen));
    const highlighted = focusedItem ?? target;
    if (highlighted) {
      listbox.highlight(highlighted.key, { focus: false });
    }
    if (chosen !== null) {
      return chosen;
    }
    if (searching2()) {
      return searchElement() ?? (store.get().virtualFocus ? triggerElement2() : void 0) ?? contentElement();
    }
    if (!target) {
      return contentElement();
    }
    return listbox.element(target.key) ?? contentElement();
  }
  function setQuery(query, reason, event, composing = false) {
    if (!change("query", query, { reason, event, composing })) {
      return false;
    }
    highlightFirst(event);
    return true;
  }
  function highlightFirst(event) {
    if (!store.get().open) {
      return;
    }
    const first = listbox.firstEnabled() ?? null;
    hooks.settling?.(true);
    try {
      if (store.get().highlighted !== first) {
        listbox.highlight(first, { focus: false, event });
      }
    } finally {
      hooks.settling?.(false);
    }
    hooks.onHighlightFirst?.(first);
  }
  function choose(key, event) {
    const state = store.get();
    if (isSelectAll(key)) {
      if (!isDisabled(state) && !state.readOnly) {
        hooks.choose?.(key, event);
      }
      return;
    }
    const entry = listbox.find(key);
    if (!entry || listbox.disabled(entry) || isDisabled(state) || state.readOnly) {
      return;
    }
    listbox.remember(key, entry.label, entry.value);
    if (state.multiple) {
      setValue(selection.toggled(key, entry.value), {
        reason: "item-press",
        event
      });
      return;
    }
    setValue(entry.value, { reason: "item-press", event });
    hide({ reason: "item-press", event });
  }
  function prepare() {
    if (!store.get().prepared) {
      store.set({ prepared: true });
    }
  }
  const keyboard = createSelectKeyboard({
    store,
    listbox,
    selection,
    show,
    hide,
    choose,
    setValue,
    prepare,
    searchElement,
    popupKeyDown: (event) => popup.keydown(event)
  });
  function alignedAnchor(content) {
    const trigger = triggerElement2();
    if (!trigger || popup.opener() === "touch") {
      return null;
    }
    const selected = listbox.entries().find((entry) => selection.isSelected(entry.key, entry.value));
    const item = selected && listbox.element(selected.key);
    if (!item) {
      return null;
    }
    const triggerRect = trigger.getBoundingClientRect();
    const contentRect = content.getBoundingClientRect();
    const itemRect = item.getBoundingClientRect();
    alignOffset ??= itemRect.top - contentRect.top + itemRect.height / 2;
    const top = triggerRect.top + triggerRect.height / 2 - alignOffset;
    const view = content.ownerDocument.documentElement;
    if (top < 8 || top + contentRect.height > view.clientHeight - 8) {
      return null;
    }
    return {
      getBoundingClientRect: () => ({
        x: triggerRect.x,
        y: top,
        width: triggerRect.width,
        height: 0
      })
    };
  }
  let previousValue = store.get().value;
  store.subscribe(() => {
    const { value, prepared } = store.get();
    if (value === previousValue) {
      return;
    }
    previousValue = value;
    if (!prepared && needsList()) {
      store.set({ prepared: true });
    }
  });
  const api = {
    id,
    ...kit,
    getValue: () => store.get().value,
    setValue: (value, { reason, event } = {}) => setValue(value, { reason, event }),
    clear: ({
      reason,
      event
    } = {}) => setValue(selection.empty(), { reason, event }),
    getQuery: () => store.get().query,
    setQuery: (query, {
      reason = "imperative",
      event
    } = {}) => setQuery(query, reason, event),
    focus: () => focusTrigger(),
    // Internal. Used by slots and adapters.
    internal: {
      ...listControl.internal,
      context,
      focusTrigger,
      hooks,
      // The icons of items, once an item icon part registers them.
      get icons() {
        return hooks.icons;
      },
      popup,
      presentation,
      show,
      hide,
      choose,
      prepare,
      initialFocus,
      chosenFocus,
      searchElement,
      filterQuery,
      matchQuery: filterQuery,
      setQuery,
      highlightFirst,
      // The pointer highlights what it moves onto, focusing it unless focus stays in the search field.
      hover(key, event) {
        const { open, highlighted } = store.get();
        if (event.pointerType === "touch") {
          return;
        }
        const moved = pointerX !== event.clientX || pointerY !== event.clientY;
        pointerX = event.clientX;
        pointerY = event.clientY;
        if (!open || listbox.isItemDisabled(key) || !moved && highlighted !== null) {
          return;
        }
        const el = listbox.element(key);
        const focused = searching2() || el?.ownerDocument.activeElement === el;
        if (highlighted !== key || !focused) {
          listbox.highlight(key, { event });
        }
      },
      alignedAnchor,
      triggerElement: triggerElement2,
      controlElement: triggerElement2,
      onContentKeyDown: keyboard.onContentKeyDown,
      onTriggerKeyDown: keyboard.onTriggerKeyDown,
      pointerPress: keyboard.pointerPress,
      consumePressClick: keyboard.consumePressClick,
      // Before the items mount, like on the server, the adapter finds the value's labels among its children.
      learnLabels: selection.learn,
      scrollElement: () => element2("list") ?? contentElement(),
      // The props an item last rendered with, read live by its registration.
      itemProps: (key) => context.props("item", key),
      contentProps: (key) => kit.internal.contentProps(key),
      reset() {
        if (keepsValueOnReset(options().value, options().defaultValue)) {
          return;
        }
        setValue(store.get().initial, { reason: "reset" });
      },
      // Picks the item a browser's autofill wrote, by its value or its label.
      autofill(text) {
        const lower = text.toLowerCase();
        const entry = listbox.entries().find(
          (entry2) => entry2.key.toLowerCase() === lower || entry2.label.toLowerCase() === lower
        );
        if (entry && !store.get().multiple) {
          setValue(entry.value, { reason: "item-press" });
        }
      }
    }
  };
  return api;
}
var selectApi = selectApiBody;

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/lists/listbox-popup.js
function bindListContent(el, key, flags, internal, config) {
  const { aligned: aligned2 } = config;
  let active2 = true;
  afterBind(() => active2 && flags.set({ settled: true }));
  const unloading = internal.loadMore.bind(el);
  const unbind = internal.presentation.bind(el, {
    snapPoints: config.snapPoints,
    anchor: () => contentAnchor(
      el,
      internal.contentProps(key).anchor,
      () => aligned2?.() || config.anchor()
    ),
    position: () => {
      const props = internal.contentProps(key);
      const over = aligned2?.() ? { ...props, side: "bottom", align: "start", sideOffset: 0 } : props;
      return placementOptions(over, { align: "start" }, internal.arrowElement());
    },
    rendered: (listener) => onProps(config.part, listener),
    // Focus stays in the field, unless a screen reader's tap moved it into
    // the list. An arrow key that opened the list highlights now.
    initialFocus: internal.initialFocus,
    chosenFocus: internal.chosenFocus
  });
  return () => {
    active2 = false;
    unloading();
    unbind();
    flags.set({ settled: false });
  };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/lists/composition.js
var hangul = /[\u1100-\u11ff\u3130-\u318f\uac00-\ud7af]/;
function composingInput(store, event, filterText) {
  const composing = !!event && isComposing(event) && !isAndroid() && !hangul.test(event.data ?? "");
  const held2 = store.get().composingFrom !== null;
  if (composing && !held2) {
    store.set({ composingFrom: filterText() });
  } else if (!composing && held2) {
    store.set({ composingFrom: null });
  }
  return composing;
}
function endComposition(context, store, key, value, event) {
  if (store.get().composingFrom === null) {
    return;
  }
  store.set({ composingFrom: null });
  const details = createDetails(
    { reason: "input-change", event, composing: false },
    changeSource("input-change", event)
  );
  log(context, key, value, details);
  const callback = context.options()[callbackName(key, "Change")];
  if (typeof callback === "function") {
    callback(value, details);
  }
  watchers.change?.(context.id, key, value, details, value);
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/components/select/select-scroll-arrow.js
var speed = 0.5;
function bindScrollArrow(el, by, scroller) {
  const win = el.ownerDocument.defaultView;
  let frame = 0;
  let last = 0;
  const stop = () => {
    win.cancelAnimationFrame(frame);
    frame = 0;
  };
  const update = () => {
    const room = by < 0 ? scroller.scrollTop : scroller.scrollHeight - scroller.clientHeight - scroller.scrollTop;
    const hidden2 = room < 1;
    if (el.hidden !== hidden2) {
      el.hidden = hidden2;
    }
    if (hidden2) {
      stop();
    }
  };
  const step = (time) => {
    scroller.scrollTop += by * speed * (last ? time - last : 16);
    last = time;
    frame = win.requestAnimationFrame(step);
  };
  const start = (event) => {
    if (event.pointerType !== "touch" && !frame) {
      last = 0;
      frame = win.requestAnimationFrame(step);
    }
  };
  update();
  const resized = typeof ResizeObserver === "undefined" ? void 0 : new ResizeObserver(update);
  resized?.observe(scroller);
  const changed2 = new MutationObserver(update);
  changed2.observe(scroller, {
    childList: true,
    subtree: true,
    attributeFilter: ["hidden"]
  });
  scroller.addEventListener("scroll", update, { passive: true });
  el.addEventListener("pointerenter", start);
  el.addEventListener("pointerleave", stop);
  return () => {
    stop();
    resized?.disconnect();
    changed2.disconnect();
    scroller.removeEventListener("scroll", update);
    el.removeEventListener("pointerenter", start);
    el.removeEventListener("pointerleave", stop);
  };
}
function scrollArrowPart(by) {
  return {
    attrs: () => ({ "aria-hidden": "true" }),
    // The list may bind after an arrow placed before it.
    bind(el, { api }) {
      let stop;
      let bound = true;
      queueMicrotask(() => {
        const scroller = api.internal.scrollElement();
        if (bound && scroller) {
          stop = bindScrollArrow(el, by, scroller);
        }
      });
      return () => {
        bound = false;
        stop?.();
      };
    }
  };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/components/select/select-parts.js
var hasValue = (state) => listOf(state.value).length > 0;
function triggerState(state, props) {
  return {
    open: state.open,
    disabled: isDisabled(state) || !!props.disabled,
    readOnly: state.readOnly,
    required: state.required,
    placeholder: !hasValue(state)
  };
}
function itemState(state, key, props, api) {
  return {
    highlighted: state.highlighted === key,
    selected: api.internal.selection.isSelected(key, props.value),
    disabled: !!props.disabled
  };
}
function contentState(state, { api }) {
  return {
    open: state.open,
    presentation: state.presentation,
    multiple: state.multiple,
    items: api.internal.listbox.visibleData()?.list ?? noItems,
    status: state.status
  };
}
function listName(state, id, api) {
  if (state.labeled) {
    return { "aria-labelledby": `${id}-label` };
  }
  const trigger = state.open && state.labeled === false ? api.internal.triggerElement() : void 0;
  const name = trigger && accessibleName(trigger) || void 0;
  return {
    "aria-labelledby": name ? void 0 : `${id}-trigger`,
    "aria-label": name
  };
}
var unreadByItems = {
  open: [],
  mounted: [],
  value: [],
  initial: [],
  trigger: [],
  prepared: [],
  listed: [],
  labeled: [],
  multiple: [],
  disabled: [],
  readOnly: [],
  required: [],
  name: [],
  form: [],
  autoComplete: [],
  formDisabled: [],
  placeholder: [],
  items: [],
  labels: [],
  icons: [],
  pageLocale: [],
  query: [],
  composingFrom: [],
  searchable: [],
  focusInList: [],
  virtualFocus: [],
  status: [],
  mounts: [],
  settled: [],
  presentation: [],
  groupLabels: [],
  payload: [],
  titled: [],
  named: [],
  described: [],
  modal: []
};
var searching = (state) => state.searchable && !state.focusInList;
var selectSlots = (slot) => ({
  root: slot(rootPart({ focusOnSelfClick: true })),
  label: slot({
    attrs: (state, { id }) => ({ id: `${id}-label`, ...formAttrs(state) }),
    // Pressing the label focuses the trigger without opening the list, like a native select's label.
    press: ({ api }) => api.focus(),
    bind: (el, { store }) => flagWhileBound(store, "labeled")
  }),
  trigger: slot({
    role: "combobox",
    focus: "native",
    // With `virtualFocus`, the open list's keys too, since focus stays here.
    keys: (state) => state.virtualFocus ? [...listStepKeys, "Home", "End", "Enter", " ", "Tab", "typeahead"] : ["ArrowDown", "ArrowUp", "Home", "End", "Enter", " ", "typeahead"],
    props: {
      disabled: "boolean",
      // Internal: passed by renderers. Select has no `field` slot, so no element attribute either.
      named: { kind: "boolean", from: "field" }
    },
    state: (state, { props }) => triggerState(state, props),
    attrs: (state, { id, props }) => {
      const { disabled, placeholder } = triggerState(state, props);
      return {
        id: `${id}-trigger`,
        type: "button",
        "aria-haspopup": "listbox",
        "aria-expanded": String(state.open),
        "aria-controls": state.mounted ? `${id}-${state.listed ? "list" : "content"}` : void 0,
        // Until a SelectLabel is known to be missing, it names the trigger, unless something else does.
        "aria-labelledby": state.labeled || state.labeled === null && !props.named ? `${id}-label` : void 0,
        "aria-readonly": state.readOnly ? "true" : void 0,
        "aria-required": state.required ? "true" : void 0,
        disabled: disabled ? "" : void 0,
        "data-placeholder": placeholder ? "" : void 0,
        ...openAttrs(state.open),
        ...formAttrs(state),
        "data-disabled": disabled ? "" : void 0
      };
    },
    // Settling that there's no label drops the reference without rendering the trigger again.
    direct: direct(["aria-labelledby"]),
    live: live((state, { api }) => ({
      "aria-activedescendant": state.virtualFocus && !state.searchable ? api.internal.activeDescendant(state) : void 0
    })),
    on: {
      keydown: (event, { api, el }) => api.internal.onTriggerKeyDown(event, el),
      pointerdown(event, { api, el, props, store }) {
        if (event.button !== 0 || event.pointerType === "touch" || props.disabled) {
          return;
        }
        if (isDisabled(store.get())) {
          return;
        }
        api.internal.pointerPress(el, event);
      },
      pointerenter: (event, { api }) => api.internal.prepare(),
      focusin: (event, { api }) => api.internal.prepare()
    },
    press({ api, props, store }, event) {
      if (props.disabled || api.internal.consumePressClick()) {
        return;
      }
      if (store.get().open) {
        api.internal.hide({ reason: "trigger-press", event });
      } else {
        api.internal.show({ event, reason: "trigger-press" });
      }
    },
    bind(el, { api, id, store }) {
      settleFlag(store, "labeled");
      bindPageLocale(el, (pageLocale2) => store.set({ pageLocale: pageLocale2 }));
      queueMicrotask(() => api.internal.needsList() && api.internal.prepare());
      if (dev) {
        warnIfUnnamed(
          el,
          "The trigger has no accessible name. Add a SelectLabel, a Field label or an aria-label.",
          { component: "select", id },
          () => !!store.get().labeled
        );
      }
    }
  }),
  value: slot({
    // `text` is internal: passed by renderers.
    props: {
      placeholder: "string",
      maxLabels: "number",
      getMoreLabel: "value",
      text: "boolean"
    },
    state: (state, { api, props }) => {
      const labels = api.internal.selection.labels();
      return {
        value: state.value,
        label: formatLabels(labels, props, localeOf(state)),
        labels,
        placeholder: labels.length === 0
      };
    },
    attrs: (state, { id }) => ({
      id: `${id}-value`,
      "data-placeholder": hasValue(state) ? void 0 : ""
    }),
    bind(el, { api, store, props }) {
      if (!props.text) {
        return;
      }
      const write = () => {
        const labels = api.internal.selection.labels();
        const text = labels.length ? formatLabels(labels, props, localeOf(store.get())) : props.placeholder ?? store.get().placeholder ?? "";
        if (el.textContent !== text) {
          el.textContent = text;
        }
      };
      write();
      return store.subscribe(write);
    }
  }),
  content: slot({
    props: {
      side: "string",
      align: "string",
      sideOffset: "number",
      alignOffset: "number",
      collisionPadding: "number",
      arrowPadding: "number",
      container: "value",
      anchor: "string",
      alignItemWithTrigger: "boolean",
      initialFocus: "string",
      finalFocus: "string",
      keepMounted: "boolean"
    },
    connect: registerPopupElement,
    state: contentState,
    present: (state, { props }) => state.mounted || !!props.keepMounted || state.prepared,
    role: (state) => state.listed ? void 0 : "listbox",
    roles: ["listbox"],
    // The search field keeps Home, End, Space and typed text for its own editing.
    keys: (state) => searching(state) ? [...listStepKeys, "Enter", "Tab"] : [...listStepKeys, "Home", "End", "Enter", " ", "Tab", "typeahead"],
    attrs: (state, { id, api }) => ({
      ...popupContentAttrs(state, id),
      "aria-multiselectable": !state.listed && state.multiple ? "true" : void 0,
      ...state.listed ? void 0 : listName(state, id, api),
      "aria-busy": !state.listed && state.status === "loading" ? "true" : void 0,
      "data-presentation": state.presentation
    }),
    on: {
      keydown(event, { api, el }) {
        if (ownsEvent(el, event)) {
          api.internal.onContentKeyDown(event);
        }
      }
    },
    bind(el, part) {
      const { internal } = part.api;
      return bindListContent(el, part.key, part.store, internal, {
        part,
        anchor: internal.triggerElement,
        // The selected item over the trigger, when the content asks and it fits.
        aligned: () => !!internal.contentProps(part.key).alignItemWithTrigger && internal.alignedAnchor(el)
      });
    }
  }),
  // The full-screen element a list presented as a sheet sits in. The
  // adapters render it around the content, which they render only while present.
  viewport: slot({ present: (state) => state.presentation === "sheet" }),
  item: slot({
    role: "option",
    focus: (state) => virtual(state) ? "active-descendant" : "roving",
    props: {
      label: "string",
      disabled: "boolean",
      index: "number",
      value: "key",
      // Internal: passed by renderers, from the group it's inside.
      group: { kind: "string", from: "group.id" }
    },
    selects: selects({
      highlighted: ({ key }) => [key],
      listing: ({ key }) => [key],
      ...unreadByItems
    }),
    state: (state, { key, props, api }) => itemState(state, key, props, api),
    attrs: (state, { id, key, props, api }) => {
      const { selected, disabled } = itemState(state, key, props, api);
      return {
        id: `${id}-option-${idPart(key)}`,
        tabindex: "-1",
        "aria-selected": String(selected),
        "aria-disabled": disabled ? "true" : void 0,
        ...positionAttrs(props.index, api.internal.listbox),
        hidden: api.internal.listbox.matches(key, props) ? void 0 : "",
        "data-selected": selected ? "" : void 0,
        "data-disabled": disabled ? "" : void 0
      };
    },
    // Typing hides options without rendering them.
    direct: direct(["hidden"]),
    live: live((state, { key }) => ({
      "data-highlighted": state.highlighted === key ? "" : void 0
    })),
    on: {
      pointermove: (event, { api, key }) => api.internal.hover(key, event),
      // Presses keep focus in the search field or on the trigger.
      pointerdown: (event, context) => virtual(context.store.get()) && holdFocus(event, context),
      mousedown: (event, context) => virtual(context.store.get()) && holdFocus(event, context)
    },
    press: ({ api, key }, event) => api.internal.choose(key, event),
    bind(el, context) {
      return bindItem(el, context);
    }
  }),
  group: slot(optionGroupPart()),
  "group-label": slot(groupLabelPart()),
  separator: slot(optionSeparatorPart()),
  "scroll-up-arrow": slot(scrollArrowPart(-1)),
  "scroll-down-arrow": slot(scrollArrowPart(1)),
  "form-input": slot(hiddenInputPart("form-input")),
  "value-input": slot(valueInputPart())
});
var selectSlot = (definition) => definition;
var selectSearch = /* @__PURE__ */ (() => ({
  slots: {
    list: selectSlot({
      role: "listbox",
      keys: { none: "The content around it handles them." },
      state: contentState,
      attrs: (state, { id, api }) => ({
        id: `${id}-list`,
        "aria-multiselectable": state.multiple ? "true" : void 0,
        ...listName(state, id, api),
        "aria-busy": state.status === "loading" ? "true" : void 0
      }),
      bind: (el, { store }) => flagWhileBound(store, "listed")
    }),
    // A search field inside the list: a combobox that filters it while focus
    // stays in it, as the APG's select-only combobox with a search box asks. The
    // trigger stays the select's button, holding one value.
    input: selectSlot({
      role: "combobox",
      focus: "native",
      keys: {
        none: "The content around it handles them as they bubble from the field."
      },
      state: (state) => ({ open: state.open, disabled: isDisabled(state) }),
      attrs: (state, { id }) => ({
        id: `${id}-input`,
        type: "text",
        value: state.query,
        autocomplete: "off",
        autocapitalize: "none",
        spellcheck: "false",
        "aria-autocomplete": "list",
        "aria-expanded": String(state.open),
        "aria-controls": `${id}-list`,
        disabled: isDisabled(state) ? "" : void 0
      }),
      live: live((state, { api }) => ({
        "aria-activedescendant": api.internal.activeDescendant(state)
      })),
      on: {
        keydown(event, { api, store }) {
          if (isComposing(event)) {
            return;
          }
          const { highlighted, multiple } = store.get();
          if (event.altKey && event.key === "ArrowUp") {
            event.preventDefault();
            if (highlighted !== null && !multiple) {
              api.internal.choose(highlighted, event);
            } else {
              api.internal.hide({ reason: "item-press", event });
            }
            return;
          }
          const step = selectStep(event, { field: true });
          if (step !== void 0) {
            event.preventDefault();
            api.internal.listbox.move(step, event);
            return;
          }
          switch (event.key) {
            case "Tab":
            case "Escape":
              return api.internal.popup.keydown(event);
            case "Enter":
              event.preventDefault();
              if (highlighted !== null) {
                activateOption(
                  api.internal.listbox,
                  highlighted,
                  api.internal.choose,
                  event
                );
              }
          }
        },
        input: (event, { api, store }) => api.internal.setQuery(
          event.target.value,
          "input-change",
          event,
          composingInput(store, event, api.internal.filterQuery)
        ),
        // Browsers differ on whether an `input` follows the end of a composition.
        compositionend: (event, { api, store }) => {
          const text = event.target.value;
          if (text === store.get().query) {
            endComposition(api.internal.context, store, "query", text, event);
            api.internal.highlightFirst(event);
          } else {
            api.internal.setQuery(text, "input-change", event);
          }
        }
      },
      bind(el, { api, id, store }) {
        store.set({ searchable: true });
        const input = el;
        let typing = false;
        const write = () => {
          if (!typing && input.value !== store.get().query) {
            input.value = store.get().query;
          }
        };
        const onInput = () => {
          typing = true;
          setTimeout(() => {
            typing = false;
          });
        };
        input.addEventListener("input", onInput, { capture: true });
        write();
        if (dev) {
          warnIfUnnamed(
            el,
            "The search field has no accessible name. Add an aria-label.",
            {
              component: "select",
              id
            }
          );
        }
        const unsubscribe = store.subscribe(write);
        return () => {
          unsubscribe();
          input.removeEventListener("input", onInput, { capture: true });
          queueMicrotask(
            () => !api.internal.searchElement() && store.set({ searchable: false })
          );
        };
      }
    })
  },
  extend(api) {
    const {
      store,
      listbox,
      hooks,
      context,
      options,
      filterQuery,
      highlightFirst
    } = api.internal;
    let placed;
    let settling = false;
    let highlighted = store.get().highlighted;
    let listed = { items: store.get().items, mounts: store.get().mounts };
    hooks.settling = (active2) => {
      settling = active2;
    };
    hooks.onHighlightFirst = (first) => {
      placed = first;
    };
    store.subscribe(() => {
      const state = store.get();
      if (!state.open || state.highlighted !== highlighted && state.highlighted && !settling) {
        placed = void 0;
      }
      highlighted = state.highlighted;
      if (state.items === listed.items && state.mounts === listed.mounts) {
        return;
      }
      listed = { items: state.items, mounts: state.mounts };
      queueMicrotask(() => {
        const { open, searchable, highlighted: highlighted2 } = store.get();
        if (!open || !searchable) {
          return;
        }
        const kept = highlighted2 !== null && listbox.entries().some((entry) => entry.key === highlighted2);
        if (highlighted2 === null ? placed !== void 0 : !kept || highlighted2 === placed) {
          highlightFirst();
        }
      });
    });
    announceResults({
      store,
      query: filterQuery,
      count: () => listbox.count(),
      loading: () => store.get().status === "loading",
      shown: () => store.get().open && store.get().searchable,
      silent: () => elements(context, "status").length > 0,
      empty: () => elements(context, "empty").length > 0,
      announcement: () => options().announcement
    });
  }
}))();
var selectItemText = /* @__PURE__ */ (() => ({
  slots: {
    "item-text": selectSlot(
      itemTextPart()
    )
  }
}))();
var selectItemIndicator = /* @__PURE__ */ (() => ({
  slots: {
    "item-indicator": selectSlot(
      itemIndicatorPart()
    )
  }
}))();
var selectEmpty = /* @__PURE__ */ (() => ({
  slots: {
    empty: selectSlot(emptyPart())
  }
}))();
var selectStatus = /* @__PURE__ */ (() => ({
  slots: {
    status: selectSlot(statusPart())
  }
}))();
var selectClear = /* @__PURE__ */ (() => ({
  slots: {
    clear: selectSlot({
      props: { keepMounted: "boolean" },
      present: (state, { props }) => !!props.keepMounted || hasValue(state) && !isLocked(state),
      state: (state) => ({ disabled: isLocked(state) }),
      attrs: (state) => ({
        type: "button",
        disabled: isDisabled(state) ? "" : void 0,
        "data-disabled": isLocked(state) ? "" : void 0
      }),
      press({ api }) {
        api.internal.focusTrigger({ preventScroll: true });
        api.clear({ reason: "clear-press" });
      }
    })
  }
}))();
var selectArrow = /* @__PURE__ */ (() => ({
  slots: {
    arrow: selectSlot(
      arrowPart()
    )
  }
}))();
var selectSelectAll = /* @__PURE__ */ selectAllFeature({ focus: "roving" });
var selectItemIcons = /* @__PURE__ */ (() => itemIconsFeature({
  component: "select",
  ...optionIcon,
  register: rememberIcon
}))();

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/popups/safe-area.js
function createSafeArea({ restTimeout = 100 } = {}) {
  let apex;
  let popup;
  let axis = "x";
  let last;
  let restTimer;
  let expired = false;
  return {
    // Call when the pointer leaves the trigger. `along` is the axis the popup
    // sits on from its trigger: "x" beside it, "y" above or below.
    start(point, target, along = "x") {
      apex = point;
      last = point;
      popup = target;
      axis = along;
      expired = false;
    },
    stop() {
      apex = popup = last = void 0;
      clearTimeout(restTimer);
    },
    active: () => !!apex && !expired,
    // True when the move should be ignored.
    // `onRest` runs if the pointer stops inside the area.
    contains(point, onRest) {
      if (!apex || !popup || expired) {
        return false;
      }
      const rect = popup.getBoundingClientRect();
      const near = axis === "x" ? rect.left >= apex.x ? rect.left : rect.right : rect.top >= apex.y ? rect.top : rect.bottom;
      const inside = axis === "x" ? inTriangle(
        point,
        apex,
        { x: near, y: rect.top - 8 },
        { x: near, y: rect.bottom + 8 }
      ) : inTriangle(
        point,
        apex,
        { x: rect.left - 8, y: near },
        { x: rect.right + 8, y: near }
      );
      const progressing = !last || Math.abs(near - point[axis]) <= Math.abs(near - last[axis]) + 1;
      last = point;
      clearTimeout(restTimer);
      if (!inside || !progressing) {
        return false;
      }
      restTimer = setTimeout(() => {
        expired = true;
        onRest();
      }, restTimeout);
      return true;
    }
  };
}
function inTriangle(p, a, b, c) {
  const sign = (p1, p2, p3) => (p1.x - p3.x) * (p2.y - p3.y) - (p2.x - p3.x) * (p1.y - p3.y);
  const d1 = sign(p, a, b);
  const d2 = sign(p, b, c);
  const d3 = sign(p, c, a);
  const negative = d1 < 0 || d2 < 0 || d3 < 0;
  const positive = d1 > 0 || d2 > 0 || d3 > 0;
  return !(negative && positive);
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/shortcuts/shortcut-order.js
function shortcutOrder(layer, find, persistent2 = () => false, inPopup = () => false) {
  if (!layer) {
    return 0;
  }
  const el = typeof layer === "function" ? layer() : layer;
  if (!el || !el.isConnected) {
    return null;
  }
  if (persistent2(el)) {
    return Infinity;
  }
  const open = find(el);
  if (open) {
    return open.order ?? 0;
  }
  return inPopup(el) ? null : 0;
}
function isShortcutAllowed(order, blocking) {
  if (order === null) {
    return false;
  }
  return blocking === void 0 || order >= blocking;
}
function isTypingIn(target) {
  if (!target || !target.tagName) {
    return false;
  }
  const el = target;
  if (el.isContentEditable) {
    return true;
  }
  if (el.tagName === "TEXTAREA" || el.tagName === "SELECT") {
    return true;
  }
  if (el.tagName !== "INPUT") {
    return false;
  }
  const type = el.type;
  return !/^(button|checkbox|radio|submit|reset|range|color|file|image)$/.test(
    type
  );
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/shortcuts/create-shortcuts.js
var claimants = /* @__PURE__ */ new WeakMap();
var documentOf2 = (layer) => (typeof layer === "function" ? layer() : layer)?.ownerDocument ?? document;
var keysOf = (entry) => (typeof entry.keys === "function" ? entry.keys() : entry.keys) || void 0;
function normalize2(keys) {
  return ariaKeyshortcuts(keys, true).split(" ").map((one) => one.split("+").sort().join("+"));
}
function createShortcuts() {
  const entries = [];
  const scopes = /* @__PURE__ */ new Set();
  let next = 0;
  const listening = /* @__PURE__ */ new Map();
  function topBlocking() {
    return activeLayers().filter((layer) => layer.blocking).at(-1)?.order;
  }
  function runnable(entry, blocking) {
    const { scope, when, layer } = entry.options;
    if (scope !== void 0 && !scopes.has(scope)) {
      return null;
    }
    if (when && !when()) {
      return null;
    }
    const order = shortcutOrder(
      layer,
      findLayer,
      inPersistentLayer,
      inPopupElement
    );
    return isShortcutAllowed(order, blocking) ? order : null;
  }
  function shortcutFor(event) {
    if (event.defaultPrevented || isComposing(event)) {
      return void 0;
    }
    let context;
    let best;
    const apple2 = isApple();
    const target = event.target;
    const from = target?.ownerDocument ?? target;
    for (const entry of entries) {
      if (from && entry.doc && entry.doc !== from) {
        continue;
      }
      const keys = keysOf(entry);
      const matched = keys && matchedShortcut(event, keys, apple2);
      if (!matched) {
        continue;
      }
      context ??= {
        typing: isTypingIn(event.composedPath()[0]),
        blocking: topBlocking()
      };
      const allow = entry.options.allowInInput ?? "modifier";
      if (context.typing && !(allow === "modifier" ? hasCommandModifier(matched) : allow)) {
        continue;
      }
      const order = runnable(entry, context.blocking);
      if (order === null) {
        continue;
      }
      if (!best || order > best.order || order === best.order && entry.id > best.entry.id) {
        best = { entry, order };
      }
    }
    if (!best || event.repeat && !best.entry.options.repeat || event.key === "Escape" && escapesLayerAbove(best.order, best.entry.doc)) {
      return void 0;
    }
    return best.entry;
  }
  function onKeydown(event) {
    const entry = shortcutFor(event);
    if (entry) {
      event.preventDefault();
      entry.handler(event);
    }
  }
  const shortcuts2 = {
    /**
     * Registers a shortcut, like `register("mod+k", openSearch)`. Keys are
     * `+`-separated: `mod` is Command on Apple platforms and Control elsewhere.
     * Returns a function that unregisters it.
     */
    register(keys, handler, options = {}) {
      const taken2 = dev && typeof keys === "string" && !options.when ? normalize2(keys).find(
        (key) => entries.some(
          (entry2) => typeof entry2.keys === "string" && normalize2(entry2.keys).includes(key) && entry2.options.scope === options.scope && entry2.options.layer === options.layer && !entry2.options.when
        )
      ) : void 0;
      if (dev && taken2) {
        warn(
          `The shortcut "${keys}" is registered twice in the same scope. The newest one wins.`
        );
      }
      const doc = isBrowser ? documentOf2(options.layer) : void 0;
      const entry = { keys, handler, options, id: next++, doc };
      entries.push(entry);
      if (doc && !listening.has(doc)) {
        listening.set(doc, on(doc, "keydown", onKeydown));
      }
      return () => {
        const index = entries.indexOf(entry);
        if (index !== -1) {
          entries.splice(index, 1);
        }
        if (doc && !entries.some((other) => other.doc === doc)) {
          listening.get(doc)?.();
          listening.delete(doc);
        }
      };
    },
    /** The shortcuts that would run now, oldest first, formatted for this platform. For a help screen. */
    list() {
      const blocking = isBrowser ? topBlocking() : void 0;
      const apple2 = isApple();
      return entries.filter(
        (entry) => !!keysOf(entry) && runnable(entry, blocking) !== null
      ).map((entry) => ({
        keys: keysOf(entry),
        hint: formatShortcut(keysOf(entry), apple2),
        ariaKeyshortcuts: ariaKeyshortcuts(keysOf(entry), apple2),
        description: entry.options.description,
        scope: entry.options.scope
      }));
    },
    /** Turns a named scope on or off. Shortcuts registered with that `scope` run only while it's on. */
    setScope(name, active2) {
      if (active2) {
        scopes.add(name);
      } else {
        scopes.delete(name);
      }
    },
    /** Whether a named scope is on. */
    isScopeActive: (name) => scopes.has(name),
    /** Unregisters every shortcut and stops listening. */
    destroy() {
      entries.length = 0;
      scopes.clear();
      listening.forEach((stop) => stop());
      listening.clear();
    }
  };
  claimants.set(shortcuts2, (event) => !!shortcutFor(event));
  return shortcuts2;
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/shortcuts/shortcuts.js
var shortcuts = globalThis[/* @__PURE__ */ Symbol.for("ui-sdk.shortcuts@1")] ??= createShortcuts();
if (dev) {
  exposeShortcuts(() => shortcuts.list());
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/components/menu/menu-api.js
var itemSelector = '[role="menuitem"],[role="menuitemcheckbox"],[role="menuitemradio"]';
function eachShortcut2(items, run) {
  for (const item of items) {
    if (typeof item === "string") {
      continue;
    }
    if ((item.type ?? "item") === "item" && "shortcut" in item && item.shortcut && !item.disabled) {
      run(item.value, item.shortcut);
    }
    if (item.type === "group" || item.type === "submenu" && !item.disabled) {
      eachShortcut2(item.items, run);
    }
  }
}
function wait(store, key, pending, done) {
  store.set({ pending: [...store.get().pending, key] });
  const settled = () => store.get().pending.filter((other) => other !== key);
  pending.then(
    () => {
      store.set({ pending: settled() });
      done();
    },
    (reason) => store.set({ pending: settled(), error: { key, reason } })
  );
}
function bindItemShortcuts(store, layer, run) {
  let bound;
  let offs;
  const sync = () => {
    const { shortcutItems } = store.get();
    if (shortcutItems === bound) {
      return;
    }
    bound = shortcutItems;
    if (offs) {
      offs.forEach((off) => off());
      offs = void 0;
    }
    if (!shortcutItems) {
      return;
    }
    const runShortcut = (value, event) => {
      const key = `shortcut:${value}`;
      if (store.get().pending.includes(key)) {
        return;
      }
      if (store.get().error?.key === key) {
        store.set({ error: null });
      }
      const result = run(value, changeSource("action", event));
      if (isPromise(result)) {
        wait(store, key, result, () => {
        });
      }
    };
    const registered2 = [];
    eachShortcut2(
      shortcutItems,
      (value, shortcut) => registered2.push(
        shortcuts.register(
          shortcut,
          (event) => runShortcut(value, event),
          { layer }
        )
      )
    );
    if (registered2.length) {
      offs = registered2;
    }
  };
  sync();
  const unsubscribe = store.subscribe(sync);
  return () => {
    unsubscribe();
    offs?.forEach((off) => off());
  };
}
function menuApiBody(context) {
  const { id, store, options, element: element2, props } = context;
  deriveOpen(
    context,
    ["highlighted"],
    (open) => open ? void 0 : { highlighted: null }
  );
  const parent = options().parent;
  const entries = createOrder();
  const byElement = /* @__PURE__ */ new WeakMap();
  const children = /* @__PURE__ */ new Set();
  const typeahead = createTypeahead();
  const safeArea = createSafeArea();
  let pendingFocus = "none";
  announcePending(
    { ...context, options: () => root().options() },
    () => store.get().pending.length > 0
  );
  let hoverTimer;
  let session = 0;
  let escapeAsked = false;
  let pointerX = NaN;
  let pointerY = NaN;
  const menubarOf = parent ? void 0 : options().menubar;
  const bar = () => menubarOf?.();
  function activeTrigger() {
    const key = store.get().trigger;
    if (key === null) {
      return {
        el: element2("trigger") ?? element2("context-trigger"),
        context: false
      };
    }
    const button = element2("trigger", key);
    if (button) {
      return { el: button, context: false };
    }
    return { el: element2("context-trigger", key), context: true };
  }
  const triggerElement2 = () => activeTrigger().el;
  const pressesTrigger = (target) => elements(context, "trigger").some(
    ({ el, props: props2 }) => el.contains(target) && !triggerDisabled(store.get(), props2)
  );
  const kit = createPopup(
    context,
    {
      preset: menuPreset,
      // The root closes the whole tree when the window loses focus.
      behavior: { blur: parent ? "never" : "always" },
      rules: () => ({
        trigger: triggerElement2,
        dismiss(reason, { event, focus, returnValue }) {
          if (reason === "focus-out") {
            root().focusTrigger();
            return root().hide({ reason, event, focus: false });
          }
          hide({
            reason,
            event,
            focus: reason === "outside-press" ? false : focus === true,
            returnValue
          });
        },
        // A context area counts as inside only for the secondary button, which
        // moves the open menu instead of closing it.
        contains(target, event) {
          if ([...children].some((child) => child.treeContains(target))) {
            return true;
          }
          if (bar()?.internal.onTrigger(target)) {
            return true;
          }
          if (event && pressesTrigger(target)) {
            return true;
          }
          const { el, context: context2 } = activeTrigger();
          if (!el?.contains(target)) {
            return false;
          }
          return !context2 || event?.button === 2;
        },
        // Submenus share their root's modality, and only the root hides the page.
        modal: () => ({
          ...modalTriple(root().modalSetting()),
          ...parent && { inertAndLock: false }
        }),
        // A modal menu in a menubar leaves the menubar usable, so another menu can take over.
        persistent: () => {
          const barElement = bar()?.internal.element();
          return barElement && root().modalSetting() === true ? [barElement] : [];
        },
        parent: parent && (() => parent.internal.layer()),
        // Submenus present like their root. A context menu and a menubar's menus stay popovers.
        presentation: () => parent ? parent.presentation() : bar() || activeTrigger().context ? "popover" : options().presentation,
        onOpenChange(open) {
          escapeAsked = false;
          children.forEach((child) => child.internal.forgetEscape());
          parent?.internal.childOpenChanged(id, open);
          bar()?.internal.openChanged(id, open);
          if (open) {
            return;
          }
          session++;
          clearTimeout(hoverTimer);
          safeArea.stop();
          typeahead.reset();
          children.forEach(
            (child) => child.hide({ reason: "parent-close", focus: false })
          );
          store.set({ highlighted: null });
        },
        // A submenu closes one level and focuses the item that opened it.
        onEscape: parent ? (event) => {
          hide({ reason: "escape-key", event, focus: false });
          focusTriggerItem();
        } : void 0,
        takesEscape: parent && (() => !escapeAsked && parent.isOpen()),
        // A sibling, or another menu of the menubar, that refuses to close stays the open one.
        open(request, open) {
          const { event } = request;
          const siblings = parent ? [...parent.internal.children] : [];
          if (!siblings.every(
            (sibling) => sibling === api || closes(sibling, "submenu-switch")
          )) {
            return;
          }
          if (bar()?.internal.opening(id, event) === false) {
            return;
          }
          pendingFocus = request.focus ?? "first";
          openedByHover = request.reason === "trigger-hover";
          open(request.by ?? openerOf(event));
        },
        // Another trigger takes the menu over where it's pressed, so an open
        // again only moves focus.
        reopen(request) {
          pendingFocus = request.focus ?? "first";
          runPendingFocus()?.focus({ preventScroll: true });
        },
        // Submenus close first, so one that refuses keeps its parent open. One
        // closing with its parent moves focus to its trigger item: a portalled
        // submenu isn't inside the parent, which then wouldn't return focus.
        close({ reason, event }, close) {
          const child = openChild();
          if (child && !withSource(
            changeSource(reason, event),
            () => closes(child, "parent-close")
          )) {
            return;
          }
          const el = popup.element();
          const active2 = el && activeElement(el.ownerDocument);
          const held2 = reason === "parent-close" && !!active2 && composedContains(el, active2);
          if (close() && held2) {
            focusTriggerItem();
          }
        }
      })
    }
  );
  const popup = kit.internal.popup;
  const presentation = kit.internal.presentation;
  const control = kit.internal.control;
  const { show } = control;
  function hide(request = {}) {
    const accepted = control.hide(request);
    escapeAsked ||= accepted && request.reason === "escape-key" && store.get().open;
    return accepted;
  }
  function root() {
    return parent ? parent.root() : api;
  }
  function entryFor(key) {
    const entry = key === null ? void 0 : entries.get(key);
    return entry?.el.isConnected ? entry : void 0;
  }
  const entryOf2 = (el) => byElement.get(el);
  function highlight(key, { focus = true, scroll = false } = {}) {
    const found2 = entryFor(key);
    const child = openChild();
    if (child && found2?.el !== child.triggerElement() && key !== null && !closes(child, "submenu-switch")) {
      return;
    }
    store.set({ highlighted: key });
    if (!focus) {
      return;
    }
    if (found2) {
      found2.el.focus({ preventScroll: true });
      if (scroll) {
        found2.el.scrollIntoView({ block: "nearest" });
      }
    } else {
      popup.element()?.focus({ preventScroll: true });
    }
  }
  function openChild() {
    return [...children].find((child) => child.isOpen());
  }
  function closes(menu, reason, event) {
    return !menu.isOpen() || menu.hide({ reason, event, focus: false });
  }
  function focusTrigger() {
    triggerElement2()?.focus({ preventScroll: true });
  }
  let lastHighlighted;
  store.subscribe(() => {
    const next = entryFor(store.get().highlighted)?.el;
    if (next === lastHighlighted) {
      return;
    }
    lastHighlighted?.removeAttribute("data-highlighted");
    next?.setAttribute("data-highlighted", "");
    lastHighlighted = next;
  });
  function focusTriggerItem() {
    const trigger = element2("trigger");
    const key = trigger && parent?.internal.entryOf(trigger)?.key;
    if (key !== void 0 && parent) {
      parent.internal.highlight(key);
    }
  }
  function checkboxValue(itemProps) {
    return itemProps.checked ?? store.get().values[itemProps.value] ?? itemProps.defaultChecked ?? false;
  }
  const places2 = /* @__PURE__ */ new Map();
  store.subscribe(() => {
    const content = props("content");
    if (places2.size && !store.get().mounted && !content?.keepMounted) {
      places2.clear();
    }
  });
  function placeKey(group, groupProps) {
    if (!groupProps?.unnamed || !store.get().mounted) {
      return;
    }
    let place2 = places2.get(group);
    if (place2 === void 0) {
      place2 = places2.size;
      places2.set(group, place2);
    }
    return `radio@${place2}`;
  }
  function forgetOtherPlace(group) {
    const place2 = placeKey(
      group,
      props("radio-group", group)
    );
    const { values } = store.get();
    const kept = place2 && values[place2];
    if (place2 && kept !== void 0 && values[`radio:${group}`] === void 0 && !entries.get(`${group}:${kept}`)) {
      const { [place2]: _, ...rest } = values;
      store.set({ values: rest });
    }
  }
  function radioValue(group) {
    const groupProps = props("radio-group", group);
    const place2 = placeKey(group, groupProps);
    if (groupProps?.value !== void 0) {
      return groupProps.value;
    }
    const { values } = store.get();
    const own = values[`radio:${group}`] ?? (place2 && values[place2]);
    return own ?? groupProps?.defaultValue ?? null;
  }
  function notifyCheckable(value, reason, event, own, extra, shared2) {
    const source = changeSource(reason, event);
    const ownDetails = createDetails({ reason, event }, source);
    own?.(value, ownDetails);
    if (ownDetails.canceled) {
      return false;
    }
    const sharedDetails = createDetails({ reason, event, ...extra }, source);
    shared2?.(value, sharedDetails);
    return !sharedDetails.canceled;
  }
  function setCheckbox(itemProps, event, reason = "item-press") {
    const next = !checkboxValue(itemProps);
    if (!notifyCheckable(
      next,
      reason,
      event,
      itemProps.onCheckedChange,
      { value: itemProps.value },
      root().options().onCheckedChange
    )) {
      return false;
    }
    if (itemProps.checked === void 0) {
      store.set({ values: { ...store.get().values, [itemProps.value]: next } });
    }
    return true;
  }
  function setRadio(group, value, event, reason = "item-press") {
    const groupProps = props("radio-group", group);
    if (radioValue(group) === value) {
      return false;
    }
    if (!notifyCheckable(
      value,
      reason,
      event,
      groupProps?.onValueChange,
      { group },
      root().options().onValueChange
    )) {
      return false;
    }
    if (groupProps?.value === void 0) {
      const place2 = placeKey(group, groupProps);
      store.set({
        values: {
          ...store.get().values,
          [`radio:${group}`]: value,
          ...place2 && { [place2]: value }
        }
      });
    }
    return true;
  }
  const api = {
    ...control.api,
    id,
    options,
    getPayload: () => store.get().payload,
    focus: () => focusTrigger(),
    show,
    hide,
    parentMenu: () => parent,
    popupElement: () => popup.element(),
    itemProps: (slot, key) => props(slot, key),
    triggerElement: triggerElement2,
    focusTriggerItem,
    checkboxValue,
    radioValue,
    forgetOtherPlace,
    setCheckbox,
    setRadio,
    root,
    treeContains,
    isMounted: () => store.get().mounted,
    // A sheet is modal unless the app says otherwise.
    modalSetting: () => sheetModal(
      store.get().presentation,
      options().modal ?? bar()?.internal.modal(),
      "pointer"
    ),
    menubar: bar,
    presentation: () => store.get().presentation,
    anchor: (el, setting) => control.anchor() ?? (el ? contentAnchor(el, setting, triggerElement2) : triggerElement2()),
    // Runs a plain item and closes the whole tree. Focus returns to the root
    // trigger, unless the item opened something that took it, like a dialog.
    action(value, event) {
      const top = root();
      if (value !== void 0) {
        top.runAction(value, event);
      }
      top.hide({ reason: "item-press", event, focus: "unless-moved" });
    },
    runAction: (value, event, source = changeSource("action", event)) => options().onAction?.(value, { event, source }),
    wait(key, pending, done) {
      const started = session;
      wait(store, key, pending, () => started === session && done());
    },
    isPending: (key) => store.get().pending.includes(key),
    clearError(key) {
      if (store.get().error?.key === key) {
        store.set({ error: null });
      }
    },
    focusTrigger,
    // Internal. Used by submenus and slots.
    internal: {
      findEntry,
      entryOf: entryOf2,
      children,
      safeArea,
      subscribe: store.subscribe,
      register(el, item) {
        const entry = { ...item, el };
        const remove = entries.add(entry);
        byElement.set(el, entry);
        return () => {
          remove();
          if (byElement.get(el) === entry) {
            byElement.delete(el);
          }
        };
      },
      highlight,
      childOpenChanged(childId, open) {
        if (open) {
          clearTimeout(hoverTimer);
          store.set({ openChild: childId });
        } else if (store.get().openChild === childId) {
          store.set({ openChild: null });
        }
      },
      hoverItem(el, event) {
        if (event.pointerType === "touch") {
          return;
        }
        const moved = pointerX !== event.clientX || pointerY !== event.clientY;
        pointerX = event.clientX;
        pointerY = event.clientY;
        if (!moved && store.get().highlighted !== null) {
          return;
        }
        hover(el, event);
      },
      cancelHoverOpen: () => clearTimeout(hoverTimer),
      forgetEscape() {
        escapeAsked = false;
      },
      trackPointer(event) {
        if (event.pointerType === "touch") {
          return;
        }
        pointerX = event.clientX;
        pointerY = event.clientY;
      },
      popup,
      arrowElement: () => element2("arrow"),
      presentation,
      firstTrigger: kit.internal.firstTrigger,
      layer: () => popup.layer(),
      barArrow,
      barKeydown,
      runPendingFocus,
      onKeyDown,
      pointerPress,
      takeOver: control.takeOver,
      contextOpen,
      consumePressClick() {
        const pressed = pressClick;
        pressClick = false;
        return pressed;
      }
    }
  };
  function hover(el, event) {
    const entry = entryOf2(el);
    if (!entry) {
      return;
    }
    const child = openChild();
    if (child && child.triggerElement() !== el) {
      if (safeArea.contains(
        { x: event.clientX, y: event.clientY },
        () => hover(el, event)
      )) {
        return;
      }
      safeArea.stop();
      if (!closes(child, "submenu-switch", event)) {
        return;
      }
    }
    if (store.get().highlighted !== entry.key || document.activeElement !== el) {
      highlight(entry.key);
    }
    clearTimeout(hoverTimer);
    if (entry.openSubmenu && !entry.disabled() && store.get().presentation !== "sheet") {
      hoverTimer = setTimeout(
        () => !entry.disabled() && entry.openSubmenu("none", "trigger-hover", event),
        options().delay ?? 100
      );
    }
  }
  let pressClick = false;
  let openedByHover = false;
  function barArrow(by, event) {
    const result = bar()?.internal.menuArrow(id, by, event);
    if (result === "close") {
      hide({ reason: "escape-key", event });
    }
    return !!result;
  }
  function barKeydown(event, el, key, props2) {
    const focus = bar().internal.triggerKeydown(
      event,
      id,
      el,
      triggerDisabled(store.get(), props2)
    );
    if (focus) {
      show({ focus, event, trigger: key, payload: props2.payload });
    }
  }
  function pointerPress(trigger, event, key, payload) {
    pressClick = true;
    const { open, trigger: active2 } = store.get();
    const opening = !open || active2 !== null && active2 !== key;
    if (!open) {
      show({ focus: "popup", event, trigger: key, payload });
    } else if (opening) {
      control.takeOver({
        trigger: key,
        payload,
        reason: "trigger-press",
        event
      });
    } else if (!openedByHover) {
      hide({ reason: "trigger-press", event });
    } else {
      requestAnimationFrame(() => {
        const active22 = activeElement(trigger.ownerDocument);
        if (store.get().open && active22 && composedContains(trigger, active22)) {
          highlight(store.get().highlighted);
        }
      });
    }
    openedByHover = false;
    const start = { x: event.clientX, y: event.clientY };
    const off = on(trigger.ownerDocument, "pointerup", (up) => {
      off();
      const target = up.composedPath()[0];
      if (!composedContains(trigger, target)) {
        pressClick = false;
      }
      if (!opening) {
        return;
      }
      const held2 = up.timeStamp - event.timeStamp >= 200;
      const moved = Math.hypot(up.clientX - start.x, up.clientY - start.y) > 4;
      if (!held2 || !moved && composedContains(trigger, target)) {
        return;
      }
      const item = composedClosest(target, itemSelector);
      const entry = item && findEntry(item);
      if (entry && !entry.entry.disabled() && !entry.entry.openSubmenu) {
        entry.entry.activate(up);
      } else if (!item && !composedContains(trigger, target) && !root().treeContains(target)) {
        hide({ reason: "trigger-release", event: up, focus: false });
      }
    });
  }
  function contextOpen(at, {
    event,
    by,
    key,
    payload
  }) {
    if (store.get().open) {
      control.takeOver({
        trigger: key,
        payload,
        anchor: at,
        reason: "trigger-press",
        event
      });
      if (by === "keyboard") {
        show({ focus: "first", event });
      }
      return;
    }
    show({
      focus: by === "keyboard" ? "first" : "popup",
      event,
      by,
      anchor: at,
      trigger: key,
      payload
    });
  }
  function findEntry(el) {
    const entry = entryOf2(el);
    if (entry) {
      return { entry };
    }
    for (const child of children) {
      const found2 = child.internal.findEntry(el);
      if (found2) {
        return found2;
      }
    }
  }
  function treeContains(target) {
    const el = popup.element() ?? element2("content");
    if (el && composedContains(el, target)) {
      return true;
    }
    return [...children].some((child) => child.treeContains(target));
  }
  function shownEntries() {
    const list = entries.list();
    const el = popup.element();
    return el && rendered(el) ? list.filter((entry) => rendered(entry.el)) : list;
  }
  function runPendingFocus() {
    const focus = pendingFocus;
    pendingFocus = "none";
    const list = shownEntries();
    if (focus === "first" && list.length) {
      highlight(list[0].key, { scroll: true });
    } else if (focus === "last" && list.length) {
      highlight(list.at(-1).key, { scroll: true });
    } else if (focus === "popup") {
      return popup.element();
    }
  }
  function onKeyDown(event) {
    const target = event.target;
    if (target.closest('[role="menu"]') !== popup.element()) {
      return;
    }
    const list = shownEntries();
    const focused = entryOf2(document.activeElement);
    const currentKey = focused?.key ?? store.get().highlighted;
    const index = list.findIndex((entry) => entry.key === currentKey);
    const current = list[index];
    const loop = options().loop ?? true;
    const move = (next) => {
      event.preventDefault();
      if (!list.length) {
        return;
      }
      const clamped = loop ? (next + list.length) % list.length : Math.max(0, Math.min(list.length - 1, next));
      highlight(list[clamped].key, { scroll: true });
    };
    const rtl = isRTL(popup.element());
    const key = rtl && event.key === "ArrowRight" ? "ArrowLeft" : rtl && event.key === "ArrowLeft" ? "ArrowRight" : event.key;
    switch (key) {
      case "ArrowDown":
        return move(index === -1 ? 0 : index + 1);
      case "ArrowUp":
        return move(index === -1 ? list.length - 1 : index - 1);
      case "Home":
      case "PageUp":
        return move(0);
      case "End":
      case "PageDown":
        return move(list.length - 1);
      case "ArrowRight":
        if (current?.openSubmenu && !current.disabled()) {
          event.preventDefault();
          current.openSubmenu("first", "trigger-press", event);
        } else if (root().internal.barArrow(1, event)) {
          event.preventDefault();
        }
        return;
      case "ArrowLeft":
        if (parent) {
          event.preventDefault();
          hide({ reason: "escape-key", event, focus: false });
          focusTriggerItem();
        } else if (barArrow(-1, event)) {
          event.preventDefault();
        }
        return;
      case "Escape": {
        const child = openChild();
        const layer = child ? child.internal.layer() : popup.layer();
        if (escapesLayerAbove(layer?.order ?? 0, target.ownerDocument)) {
          return;
        }
        if (child && child.internal.layer()?.takesEscape?.() !== false) {
          event.preventDefault();
          child.hide({ reason: "escape-key", event, focus: false });
          return;
        }
        if (popup.layer()?.takesEscape?.() === false) {
          return;
        }
        event.preventDefault();
        if (parent) {
          hide({ reason: "escape-key", event, focus: false });
          focusTriggerItem();
        } else {
          hide({ reason: "escape-key", event });
        }
        return;
      }
      case "Tab":
        return popup.keydown(event);
      case "Enter":
      case " ": {
        if (event.key === " " && typeahead.active()) {
          const found2 = typeahead(
            " ",
            list.map((entry) => entry.label()),
            index
          );
          if (found2 !== -1) {
            event.preventDefault();
            highlight(list[found2].key, { scroll: true });
            return;
          }
          typeahead.reset();
        }
        event.preventDefault();
        if (!current || current.disabled()) {
          return;
        }
        if (current.openSubmenu) {
          current.openSubmenu("first", "trigger-press", event);
          return;
        }
        withSource(sourceOf(event), () => current.el.click());
        return;
      }
    }
    if (event.key.length === 1 && !event.ctrlKey && !event.metaKey && !event.altKey) {
      const found2 = typeahead(
        event.key,
        list.map((entry) => entry.label()),
        index
      );
      if (found2 !== -1) {
        event.preventDefault();
        highlight(list[found2].key, { scroll: true });
      }
    }
  }
  return api;
}
var rendered = (el) => !el.closest("[inert]") && (el.checkVisibility?.({ visibilityProperty: true }) ?? !el.closest("[hidden]"));
var menuApi = menuApiBody;
var triggerDisabled = (state, props) => !!props.disabled || state.barDisabled;

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/direct-manipulation/hold.js
function bindHold(el, options = {}) {
  const doc = el.ownerDocument;
  const view = doc.defaultView ?? window;
  const { delay = 500, tolerance = 10, keys = [" ", "Enter"] } = options;
  let press2;
  el.style.setProperty("--hold-delay", `${delay}ms`);
  el.style.setProperty("-webkit-touch-callout", "none");
  function start(details, extra, listen3) {
    if (press2 || options.disabled?.() || options.onPress?.(details) === false) {
      return false;
    }
    let count2 = 0;
    const tick = () => {
      const current = press2;
      if (!current || options.disabled?.()) {
        return;
      }
      current.held = true;
      el.setAttribute("data-held", "");
      const repeats = options.onHold?.({ ...details, count: ++count2 }) !== false;
      if (repeats && options.repeat && press2 === current) {
        current.timer = view.setTimeout(tick, options.repeat);
      }
    };
    const listeners2 = listen3();
    press2 = {
      input: details.input,
      ...extra,
      held: false,
      timer: view.setTimeout(tick, delay),
      unlisten: () => listeners2.forEach((remove) => remove())
    };
    el.setAttribute("data-holding", "");
    return true;
  }
  function stop() {
    const current = press2;
    press2 = void 0;
    if (!current) {
      return;
    }
    view.clearTimeout(current.timer);
    current.unlisten();
    el.removeAttribute("data-holding");
    el.removeAttribute("data-held");
    return current;
  }
  function end(event, canceled) {
    const current = stop();
    if (!current) {
      return;
    }
    const { input, pointerId, key, held: held2 } = current;
    if (pointerId !== void 0 && (held2 || canceled) && event.type !== "pointercancel") {
      const released = event.type === "pointerup";
      swallowNextClick(doc, !released, released ? void 0 : pointerId);
    }
    if (key !== void 0 && canceled && doc.activeElement === el) {
      swallowKey(key);
    }
    options.onEnd?.({ event, input, held: held2, canceled });
    if (key !== void 0 && !held2 && !canceled) {
      el.click();
    }
  }
  function swallowKey(key) {
    const listeners2 = [
      on(el, "keydown", (down) => down.key === key && down.preventDefault()),
      on(el, "keyup", (up) => {
        if (up.key !== key) {
          return;
        }
        up.preventDefault();
        listeners2.forEach((remove) => remove());
      }),
      on(el, "blur", () => listeners2.forEach((remove) => remove()))
    ];
  }
  const cancels = () => [
    on(
      doc,
      "keydown",
      (event) => {
        if (event.key !== "Escape") {
          return;
        }
        event.preventDefault();
        event.stopPropagation();
        end(event, true);
      },
      { capture: true }
    ),
    on(el, "blur", (blur) => end(blur, true)),
    on(view, "blur", (blur) => end(blur, true))
  ];
  const onPointerDown = (event) => {
    const secondary = !event.isPrimary && event.pointerType !== "mouse";
    if (event.button !== 0 || secondary || event.defaultPrevented) {
      return;
    }
    const input = event.pointerType || "mouse";
    const ours = (move) => move.pointerId === event.pointerId;
    start({ event, input }, { pointerId: event.pointerId }, () => [
      on(doc, "pointermove", (move) => {
        if (!ours(move)) {
          return;
        }
        if (move.pointerType === "mouse" && move.buttons === 0) {
          return end(move, false);
        }
        const distance = Math.hypot(
          move.clientX - event.clientX,
          move.clientY - event.clientY
        );
        if (!press2?.held && distance > tolerance) {
          end(move, true);
        }
      }),
      on(doc, "pointerup", (up) => ours(up) && end(up, false)),
      on(doc, "pointercancel", (cancel) => ours(cancel) && end(cancel, true)),
      on(
        doc,
        "contextmenu",
        (menu) => input !== "mouse" && menu.preventDefault()
      ),
      ...cancels()
    ]);
  };
  const onKeyDown = (event) => {
    if (event.target !== el || !keys.includes(event.key)) {
      return;
    }
    if (press2?.input === "keyboard") {
      return event.preventDefault();
    }
    if (event.repeat || event.defaultPrevented || event.altKey || event.ctrlKey || event.metaKey) {
      return;
    }
    const started = start(
      { event, input: "keyboard" },
      { key: event.key },
      () => [
        on(el, "keyup", (up) => {
          if (up.key !== event.key) {
            return;
          }
          up.preventDefault();
          end(up, false);
        }),
        ...cancels()
      ]
    );
    if (started) {
      event.preventDefault();
    }
  };
  const listeners = [
    on(el, "pointerdown", onPointerDown),
    on(el, "keydown", onKeyDown)
  ];
  return () => {
    stop();
    listeners.forEach((remove) => remove());
    el.style.removeProperty("--hold-delay");
    el.style.removeProperty("-webkit-touch-callout");
  };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/platform/button.js
function buttonElement(el) {
  if (el.tagName === "BUTTON") {
    return "button";
  }
  if (el.matches("a[href], [role=link]")) {
    return "link";
  }
  return "other";
}
function buttonElementAttrs(element2, options) {
  const native = element2 === "button";
  const unknown = element2 === "unknown";
  const mayBeNative = native || unknown;
  const unfocusable = options.disabled && !options.focusable;
  const leavesTabOrder = unfocusable && !mayBeNative;
  const defaultTabindex = leavesTabOrder ? "-1" : element2 === "other" ? "0" : void 0;
  return {
    // The kernel leaves it off once the part binds to an element that doesn't
    // take one (`takesButtonType`).
    type: options.type,
    disabled: mayBeNative && unfocusable ? "" : void 0,
    "aria-disabled": options.disabled && (unknown || !(native && unfocusable)) ? "true" : void 0,
    tabindex: options.tabindex ?? defaultTabindex
  };
}
function opensElsewhere(event, el) {
  if (!event || !el || !(event instanceof MouseEvent) || !el.matches("a[href]")) {
    return false;
  }
  const target = el.getAttribute("target");
  return event.metaKey || event.ctrlKey || event.shiftKey || event.altKey || event.button !== 0 || el.hasAttribute("download") || !!target && target !== "_self";
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/shortcuts/shortcut-slot.js
function adoptPlatform(store) {
  queueMicrotask(
    () => store.get().apple !== isApple() && store.set({ apple: isApple() })
  );
}
function bindPartShortcut(keys, handler, options, onProps2, store) {
  let current;
  let off;
  const update = () => {
    const next = keys() || void 0;
    if (next === current) {
      return;
    }
    off?.();
    current = next;
    if (next) {
      if (store) {
        adoptPlatform(store);
      }
      off = shortcuts.register(next, handler, options);
    } else {
      off = void 0;
    }
  };
  update();
  const unwatch = onProps2(update);
  return () => {
    unwatch();
    off?.();
  };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/components/menu/menu-parts.js
var menuGroupLabelledBy = (state, id, group) => state.groupLabels.includes(group) ? `${id}-label-${idPart(group)}` : void 0;
var inMenubar = (state, part) => state.barred ? part.api.menubar() : void 0;
var firstTrigger = (state, part) => state.trigger === null ? firstAsleep(part, "trigger") ?? part.api.internal.firstTrigger() : void 0;
var namedByTrigger = (state, nested) => !state.named && (nested || (state.trigger === null ? state.triggers.length > 0 : state.triggers.includes(state.trigger)));
var triggerElement = (state, key) => state.triggerElements[key] ?? "button";
var menuKeys = Object.keys({
  nested: 0,
  barred: 0,
  open: 0,
  mounted: 0,
  highlighted: 0,
  values: 0,
  presentation: 0,
  openChild: 0,
  apple: 0,
  trigger: 0,
  payload: 0,
  barStop: 0,
  barDisabled: 0,
  groupLabels: 0,
  triggers: 0,
  triggerElements: 0,
  shortcutItems: 0,
  pending: 0,
  error: 0,
  named: 0
});
var unreadBesides = (...read) => Object.fromEntries(
  menuKeys.filter((key) => !read.includes(key)).map((key) => [key, []])
);
var unreadByItems2 = /* @__PURE__ */ unreadBesides(
  "nested",
  "barred",
  "highlighted",
  "values",
  "apple",
  "pending",
  "error"
);
var isAriaDisabled = (el) => el.getAttribute("aria-disabled") === "true";
var hoverItem = {
  pointermove: (event, { api, el }) => api.internal.hoverItem(el, event)
};
var menuSlots = (slot) => ({
  trigger: slot({
    props: {
      id: "id",
      disabled: "boolean",
      focusableWhenDisabled: "boolean",
      payload: "value",
      shortcut: "string"
    },
    selects: selects({
      values: [],
      presentation: [],
      openChild: [],
      payload: [],
      groupLabels: [],
      triggers: [],
      shortcutItems: [],
      apple: ({ props }) => props.shortcut ? [true, false] : [],
      triggerElements: ({ key }) => [key]
    }),
    // A submenu's trigger is an item of its parent menu, and a menubar's an item
    // of the menubar. Any other is a button, whatever it's rendered as.
    role: (state, part) => {
      if (state.nested || inMenubar(state, part)) {
        return "menuitem";
      }
      return triggerElement(state, part.key) === "other" ? "button" : void 0;
    },
    roles: ["menuitem", "button"],
    focus: "roving",
    state: (state, { key, props }) => ({
      open: state.open && (state.nested || state.trigger === null || state.trigger === key),
      disabled: triggerDisabled(state, props)
    }),
    attrs: (state, part) => {
      const { id, key, props } = part;
      if (state.nested) {
        return {
          ...popupTriggerAttrs({ ...state, trigger: null }, id, "menu"),
          tabindex: "-1",
          "aria-disabled": props.disabled ? "true" : void 0,
          "data-disabled": props.disabled ? "" : void 0
        };
      }
      const menubar = inMenubar(state, part);
      if (menubar) {
        const disabled = triggerDisabled(state, props);
        const stop = state.barStop ?? menubar.internal.isStop(id, !disabled);
        return {
          ...popupTriggerAttrs(
            state,
            id,
            "menu",
            key,
            firstTrigger(state, part)
          ),
          type: "button",
          tabindex: stop ? "0" : "-1",
          "aria-disabled": disabled ? "true" : void 0,
          "data-disabled": disabled ? "" : void 0,
          "aria-keyshortcuts": props.shortcut ? ariaKeyshortcuts(props.shortcut, state.apple) : void 0
        };
      }
      return {
        ...popupTriggerAttrs(state, id, "menu", key, firstTrigger(state, part)),
        ...buttonElementAttrs(triggerElement(state, key), {
          type: "button",
          disabled: !!props.disabled,
          focusable: !!props.focusableWhenDisabled
        }),
        "data-disabled": props.disabled ? "" : void 0,
        "aria-keyshortcuts": props.shortcut ? ariaKeyshortcuts(props.shortcut, state.apple) : void 0
      };
    },
    on: {
      keydown(event, { api, el, key, props }) {
        if (api.root() !== api) {
          return;
        }
        if (api.menubar()) {
          return api.internal.barKeydown(event, el, key, props);
        }
        if (props.disabled) {
          return;
        }
        const payload = props.payload;
        if (event.key === "ArrowDown") {
          event.preventDefault();
          api.show({ focus: "first", event, trigger: key, payload });
        } else if (event.key === "ArrowUp") {
          event.preventDefault();
          api.show({ focus: "last", event, trigger: key, payload });
        }
      },
      pointerdown(event, { api, el, key, props, store }) {
        if (api.root() !== api || event.button !== 0 || event.pointerType === "touch") {
          return;
        }
        if (triggerDisabled(store.get(), props)) {
          return;
        }
        api.internal.pointerPress(el, event, key, props.payload);
      },
      pointermove(event, context) {
        if (isAsleep(context)) {
          return;
        }
        const { api, el, id } = context;
        api.parentMenu()?.internal.hoverItem(el, event);
        api.menubar()?.internal.hoverMove(id, event);
      },
      pointerenter(event, context) {
        if (isAsleep(context)) {
          return;
        }
        context.api.menubar()?.internal.hover(context.id, event);
      },
      pointerleave(event, context) {
        if (isAsleep(context) || event.pointerType === "touch") {
          return;
        }
        const { api, id } = context;
        const popup = api.popupElement();
        api.menubar()?.internal.leave(id, event, popup);
        if (api.isOpen() && popup) {
          api.parentMenu()?.internal.safeArea.start(
            { x: event.clientX, y: event.clientY },
            popup
          );
        } else {
          api.parentMenu()?.internal.cancelHoverOpen();
        }
      }
    },
    press({ api, key, props, el, store }, event) {
      if (api.root() !== api) {
        if (props.disabled || el && isAriaDisabled(el)) {
          return;
        }
        if (!api.isOpen()) {
          api.show({
            focus: event?.detail === 0 ? "first" : "none",
            event,
            reason: "trigger-press"
          });
          return;
        }
        if (api.presentation() !== "sheet") {
          return;
        }
        api.hide({ reason: "trigger-press", event, focus: false });
        api.focusTriggerItem();
        return;
      }
      if (triggerDisabled(store.get(), props) || api.internal.consumePressClick()) {
        return;
      }
      const active2 = store.get().trigger;
      if (api.isOpen() && active2 !== null && active2 !== key) {
        return api.internal.takeOver({
          trigger: key,
          payload: props.payload,
          reason: "trigger-press",
          event
        });
      }
      if (api.isOpen()) {
        api.hide({ reason: "trigger-press", event });
      } else {
        api.show({
          focus: "first",
          event,
          reason: "trigger-press",
          trigger: key,
          payload: props.payload
        });
      }
    },
    // A root trigger's own state and shortcuts are in place while its menu sleeps.
    asleep(el, part) {
      const { store, key, id } = part;
      if (dev) {
        checkName(el, "The trigger", { component: "menu", id });
      }
      trackInput();
      const state = store.get();
      if (state.nested) {
        return;
      }
      const change = {};
      if (state.trigger === null) {
        change.trigger = key;
      }
      const element2 = buttonElement(el);
      if (!inMenubar(state, part) && triggerElement(state, key) !== element2) {
        change.triggerElements = { ...state.triggerElements, [key]: element2 };
      }
      if (change.trigger !== void 0 || change.triggerElements) {
        store.set(change);
      }
      if (store.get().trigger === key && !el.hasAttribute("id")) {
        el.id = `${id}-trigger`;
      }
      const cleanups = [
        keyWhileBound(store, "triggers", key),
        // A root trigger's shortcut opens the menu with its first item focused, or closes it.
        bindPartShortcut(
          () => part.props.shortcut,
          (event) => {
            if (triggerDisabled(store.get(), part.props)) {
              return;
            }
            const api = awake(part);
            if (api.isOpen()) {
              api.hide({ reason: "shortcut", event });
            } else {
              api.show({
                focus: "first",
                event,
                trigger: key,
                payload: part.props.payload,
                reason: "shortcut"
              });
            }
          },
          { layer: el },
          (listener) => onProps(part, listener),
          store
        ),
        // Data menus run their items' shortcuts while closed.
        bindItemShortcuts(
          store,
          el,
          (value, source) => awake(part).runAction(value, void 0, source)
        ),
        () => {
          if (store.get().trigger === key && !store.get().open) {
            store.set({ trigger: null });
          }
          setTimeout(() => {
            const api = part.api;
            if (store.get().trigger === key && api?.isOpen() && api.popupElement() && !api.triggerElement()) {
              api.hide({ reason: "imperative" });
            }
          });
        }
      ];
      return () => cleanups.forEach((cleanup) => cleanup());
    },
    bind(el, { api, store, key, id }) {
      const parentMenu = api.parentMenu();
      if (parentMenu) {
        return parentMenu.internal.register(el, {
          key: el.id,
          kind: "submenu",
          label: () => labelOf(el),
          disabled: () => !!api.itemProps("trigger", key)?.disabled || isAriaDisabled(el),
          activate: (event) => api.show({ focus: "first", event, reason: "trigger-press" }),
          openSubmenu: (focus, reason, event) => api.show({ focus, reason, event })
        });
      }
      const menubar = api.menubar();
      if (!menubar) {
        return;
      }
      const latest = () => api.itemProps("trigger", key) ?? {};
      const follow = () => {
        const stop = menubar.internal.stop();
        store.set({
          barStop: stop === null ? store.get().barStop : stop === id,
          barDisabled: menubar.internal.disabled()
        });
      };
      const cleanups = [
        menubar.internal.join(id, el, {
          isOpen: api.isOpen,
          disabled: () => triggerDisabled(store.get(), latest()),
          open: (options) => api.show({ ...options, trigger: key, payload: latest().payload }),
          close: (options) => api.hide(options)
        }),
        menubar.internal.subscribe(follow)
      ];
      follow();
      return () => cleanups.forEach((cleanup) => cleanup());
    }
  }),
  // An area that opens the menu at the pointer on a right-click or a long
  // press, and at the focused element on Shift+F10 or the context menu key.
  content: slot({
    props: {
      side: "string",
      align: "string",
      sideOffset: "number",
      alignOffset: "number",
      collisionPadding: "number",
      arrowPadding: "number",
      container: "value",
      anchor: "string",
      finalFocus: "string",
      keepMounted: "boolean"
    },
    selects: selects(
      unreadBesides(
        "open",
        "mounted",
        "nested",
        "presentation",
        "payload",
        "trigger",
        "triggers",
        "named"
      )
    ),
    connect: registerPopupElement,
    role: "menu",
    keys: [
      "ArrowDown",
      "ArrowUp",
      "ArrowRight",
      "ArrowLeft",
      "Home",
      "End",
      "PageUp",
      "PageDown",
      "Enter",
      " ",
      "Escape",
      "Tab",
      "typeahead"
    ],
    state: (state, part) => ({
      open: state.open,
      nested: state.nested,
      presentation: state.presentation,
      // Submenus show the payload their root menu opened with.
      payload: state.nested ? part.api.root().getPayload() : state.payload
    }),
    present: (state, { props }) => state.mounted || !!props.keepMounted,
    attrs: (state, { id }) => ({
      ...popupContentAttrs(state, id),
      "aria-labelledby": namedByTrigger(state, state.nested) ? `${id}-trigger` : void 0,
      "data-presentation": state.presentation,
      "data-nested": state.nested ? "" : void 0
    }),
    on: {
      keydown: (event, { api }) => api.internal.onKeyDown(event),
      focusin(event, { api, store }) {
        const entry = api.internal.entryOf(event.target);
        if (entry && store.get().highlighted !== entry.key) {
          store.set({ highlighted: entry.key });
        }
      },
      // Moves over separators and gaps count, so coming back to the same item reads as a move.
      pointermove: (event, { api }) => api.internal.trackPointer(event),
      pointerenter(event, { api }) {
        api.parentMenu()?.internal.safeArea.stop();
        api.menubar()?.internal.enterMenu();
      },
      pointerleave(event, { api, store, el }) {
        if (event.pointerType === "touch") {
          return;
        }
        const target = event.relatedTarget;
        if (target && el.contains(target)) {
          return;
        }
        if (api.internal.children.size && [...api.internal.children].some((child) => child.isOpen())) {
          return;
        }
        if (store.get().highlighted !== null) {
          api.internal.highlight(null);
        }
      }
    },
    bind(el, part) {
      const { api, key, props: initial, store } = part;
      adoptPlatform(store);
      const parentMenu = api.parentMenu();
      const props = () => api.itemProps("content", key) ?? initial;
      let firstItem;
      const name = () => {
        const named2 = el.hasAttribute("aria-label");
        if (named2 !== !!store.get().named) {
          later(store, (draft) => {
            draft.named = named2;
          });
        }
      };
      name();
      const observer = new MutationObserver(name);
      observer.observe(el, { attributeFilter: ["aria-label"] });
      const unbind = api.internal.presentation.bind(el, {
        anchor: () => api.anchor(el, props().anchor),
        position: () => {
          const trigger = api.triggerElement();
          firstItem ??= parentMenu ? firstItemOffset(el) : 0;
          const latest = props();
          return placementOptions(
            latest,
            {
              // Submenus and the menus of a vertical menubar open to the side.
              side: latest.side ?? (parentMenu || api.menubar()?.internal.orientation() === "vertical" ? isRTL(trigger) ? "left" : "right" : "bottom"),
              align: "start",
              sideOffset: parentMenu ? 0 : 4,
              alignOffset: -firstItem
            },
            api.internal.arrowElement()
          );
        },
        rendered: (listener) => onProps(part, listener),
        initialFocus: api.internal.runPendingFocus,
        // In a sheet, a submenu shows in its parent's place, under its trigger.
        drillIn: parentMenu && (() => [parentMenu.popupElement(), api.triggerElement()])
      });
      return () => {
        observer.disconnect();
        unbind?.();
      };
    }
  }),
  // The full-screen element a root menu presented as a sheet sits in. The
  // adapters render it around the content, which they render only while present.
  viewport: slot({
    selects: selects(unreadBesides("presentation", "nested")),
    present: (state) => state.presentation === "sheet" && !state.nested
  }),
  item: slot({
    props: {
      id: "id",
      value: "string",
      label: "string",
      disabled: "boolean",
      destructive: "boolean",
      shortcut: "string",
      closeOnSelect: "boolean",
      onSelect: "action"
    },
    selects: selects({
      ...unreadByItems2,
      highlighted: ({ key }) => [key],
      pending: ({ key }) => [key],
      values: []
    }),
    role: "menuitem",
    focus: "roving",
    state: (state, { key, props }) => ({
      highlighted: state.highlighted === key,
      disabled: !!props.disabled,
      pending: state.pending.includes(key),
      error: state.error?.key === key ? state.error.reason : void 0
    }),
    attrs: (state, { id, key, props }) => ({
      id: `${id}-item-${idPart(key)}`,
      tabindex: "-1",
      "aria-disabled": props.disabled || state.pending.includes(key) ? "true" : void 0,
      "aria-busy": state.pending.includes(key) ? "true" : void 0,
      "data-disabled": props.disabled ? "" : void 0,
      "data-pending": state.pending.includes(key) ? "" : void 0,
      "data-destructive": props.destructive ? "" : void 0,
      "aria-keyshortcuts": props.shortcut ? ariaKeyshortcuts(props.shortcut, state.apple) : void 0
    }),
    on: hoverItem,
    press: ({ api, key, props }, event) => activateItem(api, key, props, event),
    bind(el, { api, key, props, id }) {
      if (dev && !props.label && !labelOf(el).trim()) {
        warn("An item has no text. Pass a label so typeahead can find it.", {
          component: "menu",
          id
        });
      }
      const current = () => api.itemProps("item", key) ?? props;
      const cleanups = [
        on(el, "click", (event) => linkClick(api, key, current, el, event)),
        api.internal.register(el, {
          key,
          kind: "item",
          label: () => current().label ?? labelOf(el),
          disabled: () => isAriaDisabled(el),
          activate: (event) => activateItem(api, key, current(), event)
        })
      ];
      return () => cleanups.forEach((cleanup) => cleanup());
    }
  }),
  group: slot({
    props: { id: "id" },
    selects: selects(unreadBesides("groupLabels")),
    role: "group",
    attrs: (state, { id, key }) => ({
      "aria-labelledby": menuGroupLabelledBy(state, id, key)
    })
  }),
  // `group` is the id of the group or the name of the radio group it labels.
  "group-label": slot({
    // Internal: passed by renderers, the group's `id` or the radio group's `name`.
    props: { group: "string" },
    selects: selects(unreadBesides()),
    attrs: (state, { id, props }) => ({
      id: `${id}-label-${idPart(props.group ?? "")}`
    }),
    bind: (el, { store, props }) => keyWhileBound(store, "groupLabels", props.group)
  }),
  separator: slot({
    selects: selects(unreadBesides()),
    role: "separator",
    attrs: () => ({ "aria-orientation": "horizontal" })
  }),
  shortcut: slot({
    selects: selects({ values: [] }),
    attrs: () => ({ "aria-hidden": "true", translate: "no" })
  })
});
var menuSlot = (definition) => definition;
var menuContextTrigger = /* @__PURE__ */ (() => ({
  slots: {
    "context-trigger": menuSlot({
      props: { id: "id", disabled: "boolean", payload: "value" },
      selects: selects({ values: [] }),
      state: (state, { key, props }) => ({
        open: state.open && state.trigger === key,
        disabled: !!props.disabled
      }),
      attrs: (state, { key, props }) => ({
        ...openAttrs(state.open && state.trigger === key),
        "data-disabled": props.disabled ? "" : void 0
      }),
      on: {
        contextmenu(event, { api, key, props }) {
          if (props.disabled) {
            return;
          }
          event.preventDefault();
          const pointer = event.pointerType;
          const keyboard = event.button !== 2 && !event.ctrlKey && pointer !== "touch" && pointer !== "pen";
          const target = event.target;
          api.internal.contextOpen(
            keyboard ? target : { x: event.clientX, y: event.clientY },
            {
              event,
              by: keyboard ? "keyboard" : pointer === "touch" ? "touch" : "pointer",
              key,
              payload: props.payload
            }
          );
        }
      },
      // iOS fires no context menu event, so a long press opens it.
      bind(el, part) {
        const { api, store, key } = part;
        adoptPlatform(store);
        if (store.get().trigger === null) {
          store.set({ trigger: key });
        }
        return bindHold(el, {
          keys: [],
          disabled: () => !!part.props.disabled,
          onPress: ({ input }) => input === "touch",
          onHold: ({ event }) => {
            const { clientX: x, clientY: y } = event;
            api.internal.contextOpen(
              { x, y },
              { event, by: "touch", key, payload: part.props.payload }
            );
          }
        });
      }
    })
  }
}))();
var checkableAttrs = (id, checked, disabled) => ({
  id,
  tabindex: "-1",
  "aria-checked": String(checked),
  "aria-disabled": disabled ? "true" : void 0,
  "data-disabled": disabled ? "" : void 0,
  ...checkedAttrs(checked)
});
function registerCheckable(el, api, slot, key, entryKey, kind, props, activate) {
  const latest = () => api.itemProps(slot, key) ?? props;
  return api.internal.register(el, {
    key: entryKey,
    kind,
    label: () => latest().label ?? labelOf(el),
    disabled: () => isAriaDisabled(el),
    activate: (event) => activate(api, latest(), event)
  });
}
var menuCheckable = /* @__PURE__ */ (() => ({
  slots: {
    "checkbox-item": menuSlot({
      props: {
        value: "string",
        label: "string",
        disabled: "boolean",
        checked: "boolean",
        defaultChecked: "boolean",
        onCheckedChange: "callback",
        closeOnSelect: "boolean"
      },
      selects: selects({
        ...unreadByItems2,
        highlighted: ({ key }) => [key],
        values: ({ props }) => [props.value]
      }),
      role: "menuitemcheckbox",
      focus: "roving",
      state: (state, { key, props, api }) => ({
        highlighted: state.highlighted === key,
        disabled: !!props.disabled,
        checked: api.checkboxValue(props)
      }),
      attrs: (_state, { id, key, props, api }) => checkableAttrs(
        `${id}-item-${idPart(key)}`,
        api.checkboxValue(props),
        props.disabled
      ),
      on: hoverItem,
      press: ({ api, props }, event) => toggleCheckbox(api, props, event),
      bind: (el, { api, key, props }) => registerCheckable(
        el,
        api,
        "checkbox-item",
        key,
        key,
        "checkbox",
        props,
        toggleCheckbox
      )
    }),
    "radio-group": menuSlot({
      props: {
        name: "id",
        unnamed: "boolean",
        value: "string",
        defaultValue: "string",
        onValueChange: "callback"
      },
      selects: selects({
        ...unreadBesides("groupLabels"),
        values: ({ props }) => [`radio:${props.name}`]
      }),
      role: "group",
      state: (state, { props, api }) => ({ value: api.radioValue(props.name) }),
      attrs: (state, { id, props }) => ({
        "aria-labelledby": menuGroupLabelledBy(state, id, props.name)
      }),
      // After the group's items bind.
      bind(el, { api, props }) {
        queueMicrotask(() => api.forgetOtherPlace(props.name));
      }
    }),
    "radio-item": menuSlot({
      props: {
        // The radio group's `name`. Renderers fill it from the group around the item.
        group: { kind: "string", from: "radio-group.name" },
        value: "string",
        label: "string",
        disabled: "boolean",
        closeOnSelect: "boolean"
      },
      // Registered under its group too, since radio groups may share values.
      selects: selects({
        ...unreadByItems2,
        highlighted: ({ key, props }) => [`${props.group}:${key}`],
        values: ({ props }) => [`radio:${props.group}`]
      }),
      role: "menuitemradio",
      focus: "roving",
      state: (state, { key, props, api }) => ({
        highlighted: state.highlighted === `${props.group}:${key}`,
        disabled: !!props.disabled,
        checked: api.radioValue(props.group) === props.value
      }),
      attrs: (_state, { id, key, props, api }) => checkableAttrs(
        `${id}-item-${idPart(props.group ?? "")}-${idPart(key)}`,
        api.radioValue(props.group) === props.value,
        props.disabled
      ),
      on: hoverItem,
      press: ({ api, props }, event) => selectRadio(api, props, event),
      bind: (el, { api, key, props }) => registerCheckable(
        el,
        api,
        "radio-item",
        key,
        `${props.group}:${key}`,
        "radio",
        props,
        selectRadio
      )
    }),
    // The check or dot inside a checkbox or radio item.
    "item-indicator": menuSlot({
      props: {
        id: "id",
        // Internal: passed by renderers, from the checkbox or radio item it's in.
        item: "string",
        itemKey: "string",
        group: "string",
        keepMounted: "boolean"
      },
      selects: selects({
        ...unreadBesides(),
        values: ({ props, api }) => [indicatorEntry(api, props)]
      }),
      present: (state, { props, api }) => !!props.keepMounted || indicatorState(api, props).checked,
      state: (state, { props, api }) => indicatorState(api, props),
      attrs: (state, { props, api }) => {
        const { checked, disabled } = indicatorState(api, props);
        return {
          "aria-hidden": "true",
          ...checkedAttrs(checked),
          "data-disabled": disabled ? "" : void 0
        };
      },
      // Animates in when its item becomes checked.
      bind: (el, { api, props }) => indicatorState(api, props).checked ? animateEntering(el) : void 0
    })
  }
}))();
var menuItemIcons = /* @__PURE__ */ (() => ({
  slots: {
    // An icon inside any item or submenu trigger, or a menubar's trigger.
    "item-icon": menuSlot({
      ...itemIconPart({
        component: "menu",
        item: itemSelector,
        // A closed menu's content can be in the page without its role yet.
        list: '[role="menu"], [data-slot="menu-content"], [role="menubar"]',
        subscribe: (api) => api.parentMenu()?.internal.subscribe
      }),
      selects: selects({ values: [] })
    })
  }
}))();
var menuArrow = /* @__PURE__ */ (() => ({
  slots: {
    arrow: menuSlot({
      ...arrowPart(),
      selects: selects(unreadBesides("open", "presentation"))
    })
  }
}))();
function indicatorEntry(api, props) {
  if (props.item === "checkbox-item") {
    return props.itemKey;
  }
  const item = api.itemProps(props.item, props.itemKey);
  return `radio:${props.group ?? item?.group}`;
}
function indicatorState(api, props) {
  const item = api.itemProps(props.item, props.itemKey);
  if (!item) {
    return { checked: false, disabled: false };
  }
  const checked = props.item === "checkbox-item" ? api.checkboxValue(item) : api.radioValue(props.group ?? item.group) === item.value;
  return { checked, disabled: !!item.disabled };
}
function firstItemOffset(el) {
  const style = getComputedStyle(el);
  return (parseFloat(style.paddingTop) || 0) + (parseFloat(style.borderTopWidth) || 0);
}
var taken = /* @__PURE__ */ new WeakSet();
function activateItem(api, key, props, event, selection = event ?? selectEvent()) {
  if (props.disabled || api.isPending(key)) {
    return;
  }
  if (event) {
    taken.add(event);
  }
  api.clearError(key);
  const source = changeSource("action", event);
  const results = [props.onSelect?.(selection, { source })];
  const prevented = selection.defaultPrevented;
  if (!prevented && props.value !== void 0) {
    results.push(api.root().runAction(props.value, event, source));
  }
  const closes = !prevented && props.closeOnSelect !== false;
  const pending = results.filter(isPromise);
  if (pending.length) {
    api.wait(
      key,
      Promise.all(pending),
      () => closes && api.action(void 0, event)
    );
  } else if (closes) {
    api.action(void 0, event);
  }
}
function linkClick(api, key, props, el, event) {
  if (!el.matches("a[href]") || opensElsewhere(event, el)) {
    return;
  }
  const done = (last) => {
    if (last === event && event.defaultPrevented && !taken.has(event)) {
      activateItem(api, key, props(), event, selectEvent());
    }
  };
  el.ownerDocument.defaultView?.addEventListener("click", done, { once: true });
}
function toggleCheckbox(api, props, event) {
  if (props.disabled) {
    return;
  }
  if (api.setCheckbox(props, event) && props.closeOnSelect) {
    api.action(void 0, event);
  }
}
function selectRadio(api, props, event) {
  if (props.disabled) {
    return;
  }
  const group = props.group;
  const chosen = api.radioValue(group) === props.value || api.setRadio(group, props.value, event);
  if (chosen && props.closeOnSelect) {
    api.action(void 0, event);
  }
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/forms/form-internals.js
var callbacksOf = /* @__PURE__ */ new WeakMap();
var customMessages = /* @__PURE__ */ new WeakMap();
function formCallback(el, type, ...args) {
  if (type === "customValidity") {
    customMessages.set(el, args[0]);
  }
  const callback = callbacksOf.get(el)?.[type];
  callback?.(...args);
  return !!callback;
}
function bindElementInternals(el, internals, options) {
  let reported = "";
  const sync = () => {
    const value = options.value();
    if (value instanceof FormData) {
      internals.setFormValue(value, options.state());
    } else if (Array.isArray(value)) {
      const data = new FormData();
      const name = options.name?.();
      if (name) {
        for (const item of value) {
          data.append(name, item);
        }
      }
      internals.setFormValue(data, options.state());
    } else {
      internals.setFormValue(value, options.state());
    }
    const missing = options.valueMissing();
    const custom = customMessages.get(el);
    const invalid = options.invalid?.();
    if (custom) {
      internals.setValidity(
        { customError: true },
        custom,
        options.anchor?.() ?? el
      );
    } else if (invalid) {
      internals.setValidity(
        invalid.flags,
        invalid.message,
        invalid.anchor ?? options.anchor?.() ?? el
      );
    } else if (missing) {
      internals.setValidity(
        { valueMissing: true },
        options.message(),
        options.anchor?.() ?? el
      );
    } else {
      internals.setValidity({});
    }
    if ((invalid?.message ?? "") === reported) {
      return;
    }
    reported = invalid?.message ?? "";
    validityChanged(el);
  };
  sync();
  const unsubscribe = options.subscribe(sync);
  const unfocus = options.focus ? focusWith(el, options.focus) : () => {
  };
  if (fieldsetDisabled(el)) {
    options.disabled(true);
  }
  callbacksOf.set(el, {
    reset: () => {
      options.reset();
      sync();
    },
    disabled: (disabled) => options.disabled(disabled),
    restore: (state) => {
      if (typeof state === "string") {
        options.restore(state);
      }
    },
    customValidity: sync
  });
  const unlabel = labelledBy(el, () => labelsOf2(el));
  const onInvalid = () => {
    if (options.focus) {
      claimInvalidFocus(el, internals.form);
    }
  };
  el.addEventListener("invalid", onInvalid);
  return () => {
    el.removeEventListener("invalid", onInvalid);
    unsubscribe();
    unlabel();
    callbacksOf.delete(el);
    unfocus();
  };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/render-attrs.js
var stateSets = [
  ["data-open", "data-closed"],
  ["data-checked", "data-unchecked", "data-indeterminate"]
];
function dropOtherHalf(el, attrs2, channel, channels) {
  let others;
  for (const names3 of stateSets) {
    const named2 = names3.filter((name) => name in attrs2);
    if (named2.length < 2 || named2.every((name) => attrs2[name] === void 0)) {
      continue;
    }
    for (const name of named2) {
      if (attrs2[name] !== void 0 || !el.hasAttribute(name)) {
        continue;
      }
      others ??= Object.values(channels ?? {});
      if (!others.some((written) => written.has(name))) {
        keepFound(el, channel, name, el.getAttribute(name));
        el.removeAttribute(name);
      }
    }
  }
}
function applyRenderAttrs(el, attrs2, channel = "render") {
  writeAttrs(el, attrs2, channel, false, dropOtherHalf);
}

// ../../../js/node_modules/.pnpm/@ui-sdk+web@0.1.0-beta.25_@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/web/dist/action.js
function waitList() {
  const waiting = [];
  let dispatching = true;
  const waitUntil = (promise) => {
    if (!dispatching) {
      throw new DOMException(
        "waitUntil() can only be called while the event dispatches.",
        "InvalidStateError"
      );
    }
    waiting.push(promise);
  };
  const done = () => {
    dispatching = false;
    return waiting;
  };
  return { waitUntil, done };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+web@0.1.0-beta.25_@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/web/dist/define-element.js
var autoIds = /* @__PURE__ */ new WeakMap();
var count = 0;
var claimed = /* @__PURE__ */ new Set();
function claimTag(tagName) {
  if (typeof customElements === "undefined" || claimed.has(tagName)) {
    return false;
  }
  if (customElements.get(tagName)) {
    warn(
      `<${tagName}> is already defined by another library or another copy of ui-sdk. This one is skipped.`
    );
    return false;
  }
  claimed.add(tagName);
  return true;
}
function autoId(el) {
  if (!autoIds.has(el)) {
    autoIds.set(el, `auto-${++count}`);
  }
  return autoIds.get(el);
}
var inDragPreview = (el) => !!el.closest("[data-drag-preview]");
function wrappedButton(el) {
  return el.querySelector(
    ":scope > button, :scope > a, :scope > ui-button > button, :scope > ui-button > a"
  ) ?? el.firstElementChild;
}
var wrappedChild = (selector) => (el) => el.querySelector(`:scope > ${selector}`) ?? el.firstElementChild;
var deepTargets = /* @__PURE__ */ new WeakSet();
function boundElement(el, target) {
  if (target) {
    return target(el);
  }
  return el.hasAttribute("as-child") ? el.firstElementChild : el;
}
var rekeyed = (previous, next) => previous.id !== next.id || previous.value !== next.value;
var kebab = (name) => name.replace(/[A-Z]/g, (char) => `-${char.toLowerCase()}`);
var semantics = ["role", "aria-disabled"];
function parseAttribute(type, value) {
  if (value === null) {
    return void 0;
  }
  if (typeof type === "function") {
    return type(value);
  }
  if (type === "boolean") {
    return value !== "false";
  }
  if (type === "number") {
    const number = Number(value);
    return value.trim() === "" || Number.isNaN(number) ? void 0 : number;
  }
  if (type === "list") {
    return value.split(",").map((item) => item.trim()).filter(Boolean);
  }
  return value;
}
var presence = /* @__PURE__ */ new Set(["disabled", "required"]);
function compileSchema(schema) {
  return Object.entries(schema).map(
    ([name, type]) => [
      name,
      kebab(name),
      type,
      type === "boolean" && presence.has(name)
    ]
  );
}
function readCompiledAttribute(el, attr, type, isPresence) {
  const value = el.getAttribute(attr);
  if (isPresence) {
    return value === null ? void 0 : true;
  }
  return parseAttribute(type, value);
}
var held = /* @__PURE__ */ new WeakMap();
function readAttribute(el, name, type) {
  const own = held.get(el);
  if (own && name in own) {
    return own[name];
  }
  return readCompiledAttribute(
    el,
    kebab(name),
    type,
    type === "boolean" && presence.has(name)
  );
}
function readAttributes(el, entries) {
  const result = {};
  const own = held.get(el);
  if (!entries.length || !own && !el.hasAttributes()) {
    return result;
  }
  for (const [name, attr, type, isPresence] of entries) {
    const value = own && name in own ? own[name] : readCompiledAttribute(el, attr, type, isPresence);
    if (value !== void 0) {
      result[name] = value;
    }
  }
  return result;
}
var defaultOn = (el, value) => typeof value === "function" ? value(el) : value;
function reflectAttributes(proto, schema, defaults = {}, inherited = []) {
  for (const [name, type] of Object.entries(schema)) {
    if (name in proto) {
      continue;
    }
    const attribute = kebab(name);
    Object.defineProperty(proto, name, {
      configurable: true,
      get() {
        return readAttribute(this, name, type) ?? defaultOn(this, defaults[name]) ?? (type === "boolean" ? false : void 0);
      },
      set(value) {
        const own = held.get(this);
        const before = this.getAttribute(attribute);
        if (typeof type === "function" && typeof value === "object" && value !== null) {
          held.set(this, { ...own, [name]: value });
          if (before === null) {
            changed(this, attribute);
          } else {
            this.removeAttribute(attribute);
          }
          return;
        }
        const dropped = !!own && name in own;
        if (dropped) {
          delete own[name];
        }
        const removes = value === false && type === "boolean" && !inherited.includes(name) && !defaultOn(this, defaults[name]);
        if (value == null || removes) {
          this.removeAttribute(attribute);
        } else {
          this.setAttribute(
            attribute,
            value === true ? "" : Array.isArray(value) ? value.join(",") : String(value)
          );
        }
        if (dropped && this.getAttribute(attribute) === before) {
          changed(this, attribute);
        }
      }
    });
  }
}
var changed = (el, attribute) => el.attributeChangedCallback?.(attribute, null, null);
function upgradeProperties(el, names3) {
  for (const name of names3) {
    if (!Object.prototype.hasOwnProperty.call(el, name)) {
      continue;
    }
    const value = el[name];
    delete el[name];
    el[name] = value;
  }
}
var quiet = /* @__PURE__ */ new Set();
function restoreQuietly(el, state, mode) {
  quiet.add(el);
  try {
    return formCallback(el, "restore", state, mode);
  } finally {
    quiet.delete(el);
  }
}
var pendingRestores = /* @__PURE__ */ new Map();
function wroteFromScript(el) {
  for (const waiting of pendingRestores.keys()) {
    if (waiting.contains(el)) {
      pendingRestores.delete(waiting);
    }
  }
}
function restoreOnceBound(el, state, mode) {
  const token = {};
  pendingRestores.set(el, token);
  queueMicrotask(() => {
    if (pendingRestores.get(el) !== token) {
      return;
    }
    pendingRestores.delete(el);
    restoreQuietly(el, state, mode);
  });
}
function quietNow(el) {
  const owner = partOwners.get(el);
  if (quiet.has(el) || !!owner && quiet.has(owner)) {
    return true;
  }
  for (const inside of quiet) {
    if (el.contains(inside)) {
      return true;
    }
  }
  return false;
}
function detailsOnly(value, details) {
  return details === void 0 && !!value && typeof value === "object" && "reason" in value && !(typeof Event !== "undefined" && value instanceof Event);
}
var emptyList = [];
var emptyNames = {};
function withEvents(el, target, silent = emptyList, actions = emptyList, names3 = emptyNames) {
  let handlers2;
  return new Proxy(target, {
    get(target2, key) {
      if (key in target2 || typeof key !== "string" || !/^on[A-Z]/.test(key)) {
        return target2[key];
      }
      if (silent.length && silent.includes(key)) {
        return void 0;
      }
      if (handlers2 && key in handlers2) {
        return handlers2[key];
      }
      const eventName = names3[key] ?? key.slice(2).toLowerCase();
      const complete = key.endsWith("ChangeComplete");
      const isAction = actions.length > 0 && actions.includes(key);
      const handler = (value, details) => {
        if (quietNow(el) && !complete) {
          return;
        }
        const only = detailsOnly(value, details);
        const { cancel, canceled, ...rest } = (only ? value : details) ?? {};
        const detail = only ? rest : { ...rest, value };
        const wait2 = isAction ? waitList() : void 0;
        if (wait2) {
          detail.waitUntil = wait2.waitUntil;
        }
        const event = new CustomEvent(eventName, {
          detail,
          bubbles: false,
          // Only a change with details or an event to cancel is cancelable.
          cancelable: typeof cancel === "function" || typeof value?.preventDefault === "function",
          composed: true
        });
        const proceed = el.dispatchEvent(event);
        const waiting = wait2?.done() ?? [];
        if (!proceed) {
          if (typeof cancel === "function") {
            cancel();
          } else if (value && typeof value.preventDefault === "function") {
            ;
            value.preventDefault();
          }
        }
        return waiting.length > 1 ? Promise.all(waiting).then((values) => values.at(-1)) : waiting[0];
      };
      (handlers2 ??= {})[key] = handler;
      return handler;
    }
  });
}
var instances = /* @__PURE__ */ new WeakMap();
function instanceOf(el) {
  return el ? instances.get(el) : void 0;
}
var reads = /^(?:get|is|can)[A-Z]|^focus$/;
function controllerView(el, api, methods) {
  const view = {};
  for (const name of methods) {
    const method = api[name];
    if (typeof method === "function") {
      view[name] = (...args) => {
        if (!reads.test(name)) {
          wroteFromScript(el);
        }
        return method.apply(api, args);
      };
    }
  }
  return Object.freeze(view);
}
var display = /* @__PURE__ */ new Map();
var aligned = /* @__PURE__ */ new Set();
var styleId;
function documentStyle() {
  if (styleId) {
    return styleId;
  }
  const copies = globalThis;
  const key = /* @__PURE__ */ Symbol.for("ui-sdk.web-styles@1");
  copies[key] = (copies[key] ?? 0) + 1;
  return styleId = `ui-sdk-web-${copies[key]}`;
}
var css = "";
var rulesVersion = 0;
var constructed = /* @__PURE__ */ new WeakMap();
function setDisplay(selector, value, align = false) {
  if (align) {
    aligned.add(selector);
  }
  if (!value && !align) {
    return;
  }
  if (value) {
    display.set(selector, value);
  }
  css = rules();
  writeStyle(document, documentStyle(), css);
  rulesVersion++;
}
function rules() {
  return [
    "@layer ui-sdk {",
    // Parts that aren't shown stay hidden whatever display a class gives them.
    '  :where([data-slot][hidden]:not([hidden="until-found"])) { display: none !important }',
    // Content hidden until found is only hidden inside a box, so those keep theirs.
    ...[...display].map(
      ([selector, value]) => `  :where(${selector}:not([hidden]), ${selector}[hidden="until-found"]) { display: ${value} }`
    ),
    ...[...aligned].map(
      (tag) => `  :where(${tag}[align]) { text-align: inherit }`
    ),
    // A part with as-child hands its role to its child, so it has no box of its own.
    "  :where([as-child]) { display: contents }",
    "}"
  ].join("\n");
}
function adoptStyles(el) {
  const root = el.getRootNode();
  if (!isShadowRoot(root)) {
    return copyStyles(el.ownerDocument);
  }
  const shared2 = sharedSheet(root.ownerDocument);
  if (!shared2 || root.adoptedStyleSheets.includes(shared2)) {
    return;
  }
  root.adoptedStyleSheets = [shared2, ...root.adoptedStyleSheets];
}
var isShadowRoot = (node) => node.nodeType === 11 && "host" in node;
function sharedSheet(doc) {
  const view = doc.defaultView;
  if (!view) {
    return;
  }
  let entry = constructed.get(doc);
  if (!entry) {
    constructed.set(
      doc,
      entry = { sheet: new view.CSSStyleSheet(), version: -1 }
    );
  }
  if (entry.version !== rulesVersion) {
    entry.sheet.replaceSync(rules());
    entry.version = rulesVersion;
  }
  return entry.sheet;
}
var copiedStyles = /* @__PURE__ */ new WeakMap();
function copyStyles(doc) {
  if (!css) {
    return;
  }
  const entry = copiedStyles.get(doc);
  if (entry && entry.version === rulesVersion && entry.el?.isConnected) {
    return;
  }
  const id = documentStyle();
  writeStyle(doc, id, css);
  copiedStyles.set(doc, {
    el: doc.getElementById(id),
    version: rulesVersion
  });
}
var giving;
var givers = /* @__PURE__ */ new Set();
function sameAttrs(a, b) {
  if (!a) {
    return false;
  }
  let countA = 0;
  for (const key in a) {
    if (a[key] === void 0) {
      continue;
    }
    countA++;
    if (b[key] !== a[key]) {
      return false;
    }
  }
  let countB = 0;
  for (const key in b) {
    if (b[key] === void 0) {
      continue;
    }
    countB++;
  }
  return countA === countB;
}
function readAuthored(el, attrs2) {
  let authored;
  yieldToAuthor(attrs2, (name) => {
    ;
    (authored ??= []).push([name, el.getAttribute(name)]);
    return false;
  });
  return authored;
}
function sameAuthored(part) {
  if (!part.authored) {
    return true;
  }
  for (const [name, value] of part.authored) {
    if (part.el.getAttribute(name) !== value) {
      return false;
    }
  }
  return true;
}
var dependents = /* @__PURE__ */ new Set();
function reconfigureInside(el) {
  for (const dependent of dependents) {
    if (dependent !== el && el.contains(dependent)) {
      dependent.reconfigure();
    }
  }
}
var portals = /* @__PURE__ */ new WeakMap();
var passedOn = /* @__PURE__ */ new WeakMap();
function passPortalOn(container, to) {
  passedOn.set(container, to);
}
function inheritedPortal(el) {
  for (let node = el.parentElement; node; node = node.parentElement) {
    const target = portals.get(node);
    if (target) {
      return passedOn.has(target) ? passedOn.get(target) : target;
    }
  }
  return null;
}
var partOwners = /* @__PURE__ */ new WeakMap();
var isPartOf = (el, owner) => partOwners.get(el) === owner;
var slotParts = /* @__PURE__ */ new WeakMap();
function innerPart(part, owner) {
  for (let node = part.el; node && node !== owner; node = node.parentElement) {
    const other = slotParts.get(node);
    if (other === part) {
      return;
    }
    if (other?.el === part.el && registered.has(other)) {
      return other;
    }
  }
}
function handOver(part) {
  part.dataSlot = void 0;
  const sharing = [];
  for (let node = part.el; node; node = node.parentElement) {
    const other = slotParts.get(node);
    if (other && other !== part && other.el === part.el && registered.has(other)) {
      sharing.push(other);
    }
  }
  if (!sharing.length) {
    return;
  }
  part.el.removeAttribute("data-slot");
  markAuthored(part.el, "data-slot");
  for (const other of sharing) {
    other.lastAttrs = void 0;
    other.sync?.();
  }
}
var registered = /* @__PURE__ */ new WeakSet();
var flushes = [];
var binds;
function runEach(runs) {
  for (const run of runs) {
    try {
      run();
    } catch (error) {
      queueMicrotask(() => {
        throw error;
      });
    }
  }
}
function queueFlush(flush) {
  if (!flushes.length) {
    queueMicrotask(() => {
      const waiting = binds = [];
      runEach(flushes.splice(0));
      binds = void 0;
      runEach(waiting);
    });
  }
  flushes.push(flush);
}
var findOwnerAgain = /* @__PURE__ */ new WeakMap();
var hasRichValue = (props) => props.value !== void 0 && typeof props.value !== "string";
function propsAround(el, slot, owner) {
  for (let node = el.parentElement; node; node = node.parentElement) {
    const part = slotParts.get(node);
    if (part?.slot !== slot || partOwners.get(node) !== owner) {
      continue;
    }
    return part.keyed && hasRichValue(part.props) ? { ...part.props, value: part.props.id } : part.props;
  }
}
var ownerMatchers = /* @__PURE__ */ new Map();
var simpleTag = /^[a-z][a-z0-9-]*$/;
function matcherFor(selector) {
  let match = ownerMatchers.get(selector);
  if (match) {
    return match;
  }
  const parts = selector.split(",").map((part) => part.trim());
  if (parts.every((part) => simpleTag.test(part))) {
    if (parts.length === 1) {
      const tag = parts[0];
      match = (node) => node.localName === tag;
    } else {
      const tags = new Set(parts);
      match = (node) => tags.has(node.localName);
    }
  } else {
    match = (node) => node.matches(selector);
  }
  ownerMatchers.set(selector, match);
  return match;
}
function findOwner(el, selector) {
  const match = matcherFor(selector);
  const target = el.getAttribute("for");
  if (target) {
    const root = el.getRootNode();
    const owner = "getElementById" in root ? root.getElementById(target) : null;
    if (owner && match(owner)) {
      return owner;
    }
  }
  for (let node = el.parentElement; node; node = node.parentElement) {
    if (match(node)) {
      return node;
    }
    const owner = partOwners.get(node);
    if (owner && match(owner)) {
      return owner;
    }
  }
}
var unmatched2 = /* @__PURE__ */ new WeakMap();
function findContainer(el, selector) {
  for (let root = el.getRootNode(); ; root = root.host.getRootNode()) {
    const container = root.querySelector(selector);
    if (container) {
      return container;
    }
    if (!isShadowRoot(root)) {
      break;
    }
  }
  if (unmatched2.get(el) !== selector) {
    warn(
      `<${el.localName}> container="${selector}" matches no element yet, so it renders in place. A container rendered later is used from its next open.`
    );
  }
  unmatched2.set(el, selector);
  return null;
}
function whenGone(el, run) {
  queueMicrotask(() => {
    if (!el.isConnected) {
      run();
    }
  });
}
var formStates = /* @__PURE__ */ new WeakMap();
var bindInternals2 = (el, internals, options) => {
  formStates.set(el, options.state);
  return bindElementInternals(el, internals, options);
};
function formAssociated(Base) {
  return class extends Base {
    static formAssociated = true;
    #internals;
    constructor() {
      super();
      this.#internals = this.attachInternals();
      attachFormInternals(this, this.#internals, bindInternals2);
    }
    get form() {
      return this.#internals.form;
    }
    get labels() {
      return this.#internals.labels;
    }
    get name() {
      return this.getAttribute("name") ?? "";
    }
    set name(value) {
      this.setAttribute("name", value);
    }
    get validity() {
      return this.#internals.validity;
    }
    get validationMessage() {
      return this.#internals.validationMessage;
    }
    get willValidate() {
      return this.#internals.willValidate;
    }
    checkValidity() {
      return this.#internals.checkValidity();
    }
    reportValidity() {
      return this.#internals.reportValidity();
    }
    setCustomValidity(message) {
      if (!formCallback(this, "customValidity", message)) {
        this.#internals.setValidity(
          message ? { customError: true } : {},
          message
        );
      }
    }
    formResetCallback() {
      pendingRestores.delete(this);
      formCallback(this, "reset");
    }
    formDisabledCallback(disabled) {
      formCallback(this, "disabled", disabled);
    }
    formStateRestoreCallback(state, mode) {
      pendingRestores.delete(this);
      if (!restoreQuietly(this, state, mode)) {
        restoreOnceBound(this, state, mode);
      }
    }
  };
}
var defaultOf = (name) => `default${name[0].toUpperCase()}${name.slice(1)}`;
function defineRootElement(tagName, primitive, config) {
  if (!claimTag(tagName)) {
    return;
  }
  const schema = {
    debug: "boolean",
    ...config.attributes
  };
  const schemaEntries = compileSchema(schema);
  setDisplay(tagName, config.display, "align" in schema);
  const state = config.state ?? {};
  const stateEntries = Object.entries(state);
  const stateKeys = stateEntries.map(([name]) => name);
  const stateDefaults = stateKeys.map(defaultOf);
  const hostEntries = Object.entries(config.host ?? {});
  const childEntries = Object.entries(config.children ?? {});
  const upgradeKeys = [
    ...stateKeys,
    ...config.properties ?? [],
    ...schemaEntries.map(([name]) => name)
  ];
  const ownPrefix = `ui-sdk-${tagName.replace(/^ui-/, "")}-`;
  const hasSurroundingOptions = !!config.options && config.options.length > 0;
  const optionsOf = (el, properties, rendered2) => {
    const options = readAttributes(el, schemaEntries);
    if (rendered2.size) {
      for (const name of rendered2) {
        delete options[name];
      }
    }
    for (const name in properties) {
      const value = properties[name];
      if (value !== void 0) {
        options[name] = value;
      }
    }
    for (let i = 0; i < stateKeys.length; i++) {
      const name = stateKeys[i];
      if (!(name in options)) {
        continue;
      }
      const fallback = stateDefaults[i];
      if (!(fallback in options)) {
        options[fallback] = options[name];
      }
      delete options[name];
    }
    const extra = config.options?.(el);
    if (extra) {
      Object.assign(options, extra);
    }
    return options;
  };
  customElements.define(
    tagName,
    class Owner extends (config.formAssociated ? formAssociated(HTMLElement) : HTMLElement) {
      static observedAttributes = [
        ...schemaEntries.map(([, attr]) => attr),
        ...semantics
      ];
      #view;
      // Kept for the element, so one put back on the page keeps the id its
      // controls already point at, like a label whose `target` holds the id.
      #ownId;
      get #instance() {
        return instances.get(this);
      }
      // The controller's methods. Internals stay out of reach.
      get api() {
        if (!this.#instance) {
          return void 0;
        }
        return this.#view ??= controllerView(
          this,
          this.#instance.api,
          config.api ?? []
        );
      }
      #parts = /* @__PURE__ */ new Set();
      #pending = /* @__PURE__ */ new Set();
      #connected = false;
      #rendering = false;
      #rendered = /* @__PURE__ */ new Set();
      #applying = /* @__PURE__ */ new Set();
      #stale = /* @__PURE__ */ new Set();
      // Left the page and destroyed its instance, which a reconnect replaces.
      #gone = false;
      #properties = {};
      // State properties set while there's no live instance, like before the
      // element connects, where the next instance starts.
      #state = {};
      // What a form-associated element reported to its form when it left,
      // which it restores when it's back.
      #saved;
      static {
        for (const [name, { get, set }] of stateEntries) {
          Object.defineProperty(Owner.prototype, name, {
            get() {
              if (name in this.#state) {
                return this.#state[name];
              }
              return this.#instance ? get(this.#instance.api) : void 0;
            },
            set(given) {
              wroteFromScript(this);
              const value = typeof given === "string" && schema[name] === "list" ? parseAttribute("list", given) : given;
              if (this.#instance && !this.#gone) {
                this.#quietly(() => set(this.#instance.api, value));
              } else {
                this.#state[name] = value;
              }
            }
          });
        }
        for (const name of config.properties ?? []) {
          Object.defineProperty(Owner.prototype, name, {
            get() {
              return this.#properties[name];
            },
            set(value) {
              if (Object.is(this.#properties[name], value)) {
                return;
              }
              this.#properties[name] = value;
              if (!this.#connected) {
                return;
              }
              this.#configure();
              this.#render();
            }
          });
        }
        reflectAttributes(
          Owner.prototype,
          schema,
          config.defaults
        );
      }
      // Options come from attributes and properties, with `defaults` over them.
      // Re-read them into the instance.
      #configure(defaults) {
        this.#instance?.setOptions(
          withEvents(
            this,
            {
              ...optionsOf(this, this.#properties, this.#rendered),
              ...defaults,
              id: this.#instance.id
            },
            config.silent,
            config.actions,
            config.events
          )
        );
      }
      attributeChangedCallback(name, previous, value) {
        markAuthored(this, name);
        if (semantics.includes(name)) {
          return;
        }
        const key = name.replace(
          /-(\w)/g,
          (_, char) => char.toUpperCase()
        );
        if (key in state && value !== previous && !this.#rendering) {
          wroteFromScript(this);
        }
        if (!this.#rendering || value === null) {
          this.#rendered.delete(key);
        } else if (previous === null) {
          this.#rendered.add(key);
        }
        if (!this.#connected) {
          return;
        }
        this.#configure();
        reconfigureInside(this);
        if (!(key in state) || value === previous) {
          return;
        }
        const type = schema[key];
        const cleared = type === "boolean" ? false : type === "list" ? [] : null;
        this.#quietly(
          () => state[key].set(
            this.#instance.api,
            value === null ? cleared : parseAttribute(type, value)
          )
        );
      }
      // State set from script commits without events, like a native input's
      // `value`, so a page that renders the state back never hears its own write.
      #quietly(write) {
        const nested = quiet.has(this);
        quiet.add(this);
        try {
          writeFromScript(this, write);
        } finally {
          if (!nested) {
            quiet.delete(this);
            validityChanged(this);
          }
        }
      }
      connectedCallback() {
        adoptStyles(this);
        if (inDragPreview(this)) {
          return;
        }
        if (this.#connected) {
          for (const part of this.#parts) {
            elementMoved(part.el);
            part.given = void 0;
          }
          if (giving) {
            this.#giveAll();
          }
          if (config.options) {
            this.#configure();
          }
          return;
        }
        upgradeProperties(this, upgradeKeys);
        for (const [name, value] of hostEntries) {
          if (!this.hasAttribute(name)) {
            this.setAttribute(name, value);
          }
        }
        const hasPendingState = Object.keys(this.#state).length > 0;
        const restore = this.#gone && !hasPendingState ? this.#saved : void 0;
        const starts = {};
        let hasStarts = false;
        if (this.#gone && restore === void 0) {
          for (const [name, { get }] of stateEntries) {
            starts[name] = get(this.#instance.api);
            hasStarts = true;
          }
        }
        if (hasPendingState) {
          Object.assign(starts, this.#state);
          this.#state = {};
          hasStarts = true;
        }
        if (this.#gone) {
          instances.delete(this);
          this.#view = void 0;
          this.#gone = false;
          this.#saved = void 0;
        }
        let instance = this.#instance;
        if (instance) {
          this.#configure();
        } else {
          const initialOptions = optionsOf(
            this,
            this.#properties,
            this.#rendered
          );
          if (hasStarts) {
            for (const name in starts) {
              ;
              initialOptions[defaultOf(name)] = starts[name];
            }
          }
          ;
          initialOptions.id = this.id || (this.#ownId ??= `${ownPrefix}${++count}`);
          instance = primitive(
            withEvents(
              this,
              initialOptions,
              config.silent,
              config.actions,
              config.events
            )
          );
          instances.set(this, instance);
        }
        if (config.formAssociated && hasStarts) {
          const base = instance.startState(
            optionsOf(this, this.#properties, this.#rendered)
          );
          const defaults = {};
          for (const name in starts) {
            defaults[defaultOf(name)] = base[name];
          }
          this.#configure(defaults);
        }
        this.#connected = true;
        givers.add(this.#giveAll);
        if (hasSurroundingOptions) {
          dependents.add(this);
        }
        if (config.self) {
          const el = boundElement(this, config.target);
          if (el) {
            this.#registerSelf(el);
          } else {
            warn(`<${tagName}> needs an element inside it.`);
          }
        }
        for (const [slot, find] of childEntries) {
          const child = find(this);
          if (child) {
            this.#registerChild(slot, child);
          } else if (!config.optionalChildren?.includes(slot)) {
            warn(
              `<${tagName}> needs its native element inside it for "${slot}".`
            );
          }
        }
        if (config.children || config.target) {
          this.#childObserver = new MutationObserver(() => {
            this.#syncChildren();
            this.#syncSelf();
          });
          this.#childObserver.observe(this, { childList: true });
        }
        this.#render();
        if (this.id) {
          const root = this.getRootNode();
          for (const el of root.querySelectorAll(
            `[for="${CSS.escape(this.id)}"]`
          )) {
            findOwnerAgain.get(el)?.();
          }
        }
        if (restore !== void 0) {
          restoreOnceBound(this, restore, "restore");
        }
      }
      #renderCleanup;
      // Runs only while connected, when the instance exists.
      #render() {
        this.#renderCleanup?.();
        this.#renderCleanup = config.render?.(this, this.#instance) || void 0;
      }
      reconfigure() {
        if (this.#connected) {
          this.#configure();
        }
      }
      #childParts = /* @__PURE__ */ new Map();
      #childObserver;
      #selfPart;
      // An own slot on a wrapped element, like a Button's <button>, shares it
      // with the parts around it, so it's found as the inner one.
      #registerSelf(el) {
        this.#selfPart = { slot: config.self, el, props: {} };
        if (el !== this) {
          slotParts.set(this, this.#selfPart);
        }
        this.register(this.#selfPart);
      }
      // The element the own slot binds was replaced: the new one binds instead.
      #syncSelf() {
        if (!config.self || !config.target) {
          return;
        }
        const el = boundElement(this, config.target);
        if (el === this.#selfPart?.el) {
          return;
        }
        if (this.#selfPart) {
          this.unregister(this.#selfPart);
        }
        this.#selfPart = void 0;
        this.#configure();
        if (el) {
          this.#registerSelf(el);
        }
      }
      #registerChild(slot, el) {
        const part = {
          slot,
          el,
          props: config.childProps?.read?.(el) ?? {}
        };
        if (config.childProps) {
          part.observer = new MutationObserver(() => {
            part.props = config.childProps.read?.(el) ?? {};
            this.#configure();
            this.update(part, false);
          });
          part.observer.observe(el, {
            attributeFilter: config.childProps.attributes
          });
        }
        this.#childParts.set(slot, part);
        this.register(part);
      }
      #syncChildren() {
        for (const [slot, find] of Object.entries(config.children ?? {})) {
          const child = find(this);
          const current = this.#childParts.get(slot);
          if (current?.el === child) {
            continue;
          }
          if (current) {
            this.unregister(current);
            this.#childParts.delete(slot);
          }
          if (child) {
            this.#registerChild(slot, child);
          }
        }
      }
      disconnectedCallback() {
        whenGone(this, () => {
          this.#saved = formStates.get(this)?.();
          this.#renderCleanup?.();
          this.#renderCleanup = void 0;
          this.#childObserver?.disconnect();
          this.#childObserver = void 0;
          this.#childParts.clear();
          this.#selfPart = void 0;
          this.#connected = false;
          dependents.delete(this);
          givers.delete(this.#giveAll);
          for (const part of this.#parts) {
            this.unregister(part);
          }
          this.#instance?.destroy();
          this.#gone = true;
        });
      }
      // Parts register as they upgrade, in no useful order. They sync together a
      // microtask later in DOM order, so a trigger binds before an open popup.
      register(part) {
        this.#parts.add(part);
        registered.add(part);
        part.sync = () => this.#pending.has(part) || this.#sync(part);
        if (!this.#pending.size) {
          queueFlush(() => this.#flush());
        }
        this.#pending.add(part);
      }
      #flush() {
        const parts = this.#pending.size > 1 ? inDocumentOrder([...this.#pending]) : [...this.#pending];
        this.#pending.clear();
        for (const part of parts) {
          if (!this.#parts.has(part)) {
            continue;
          }
          if (part.reread) {
            part.props = part.reread();
          }
          if (part.feature) {
            this.#instance.use(part.feature);
          }
          this.#watch(part);
          this.#sync(part);
        }
      }
      // Syncs a part again when a change can affect it, so a highlight change
      // reaches the two items it moves between, not every part. Live state is
      // written by the core, so only changes to state that affects rendering
      // apply attributes again. A part that selects on a live key, like an
      // item on the highlight, hears that key alone, and has nothing to apply.
      #watch(part) {
        const instance = this.#instance;
        part.unwatch?.();
        const record = instance.part(part.slot, part.props);
        part.record = record;
        part.selected = selectedKeys(record);
        part.version = renderVersion(instance);
        part.unwatch = subscribe(record, (liveOnly) => {
          if (present(record) !== part.shown) {
            part.version = renderVersion(instance);
            return this.#sync(part);
          }
          if (liveOnly) {
            return;
          }
          const version = renderVersion(instance);
          if (version === part.version) {
            return;
          }
          part.version = version;
          this.#sync(part);
        });
      }
      unregister(part) {
        this.#parts.delete(part);
        part.unwatch?.();
        part.unwatch = void 0;
        part.observer?.disconnect();
        part.observer = void 0;
        this.#unbind(part);
        releaseAttrs(part.el, this.#channel, part.el.isConnected ? [] : ["src"]);
        giving?.release(part, `${this.#channel}:given`);
        part.record = void 0;
        part.lastAttrs = void 0;
        part.disconnect?.();
        part.disconnect = void 0;
        this.#restore(part);
        registered.delete(part);
        this.#pending.delete(part);
        handOver(part);
      }
      // Binds every bound part again, in DOM order, for what they found when
      // they bound, like the menubar a menu joins, which may upgrade later.
      rebind() {
        const parts = inDocumentOrder(
          [...this.#parts].filter((part) => !this.#pending.has(part))
        );
        for (const part of parts) {
          this.#unbind(part);
          part.record = void 0;
          part.lastAttrs = void 0;
        }
        for (const part of parts) {
          this.#sync(part);
        }
      }
      // Props changed. A new key needs a new binding. Other parts can depend on
      // this one's props, like radio items on their group's value, or on its
      // attributes, like toolbar items on their group's `disabled`, so they
      // read their props again and sync too.
      update(part, rebind) {
        if (this.#pending.has(part) || !this.#parts.has(part)) {
          return;
        }
        this.#rewatch(part, rebind);
        this.#sync(part);
        for (const other of this.#parts) {
          if (other === part || this.#pending.has(other)) {
            continue;
          }
          if (other.reread) {
            const previous = other.props;
            other.props = other.reread();
            this.#rewatch(other, rekeyed(previous, other.props));
          }
          this.#sync(other);
        }
        reconfigureInside(part.el);
      }
      #rewatch(part, rebind) {
        if (rebind) {
          this.#unbind(part);
          part.lastAttrs = void 0;
        }
        const record = this.#instance.part(part.slot, part.props);
        const changed2 = record !== part.record || selectedKeys(record) !== part.selected;
        part.record = record;
        if (changed2) {
          this.#watch(part);
        }
      }
      #sync(part) {
        if (this.#applying.has(part)) {
          return void this.#stale.add(part);
        }
        adoptStyles(part.el);
        const instance = this.#instance;
        const record = instance.part(part.slot, part.props);
        part.record = record;
        part.disconnect ??= connect(record, part.el);
        part.shown = present(record);
        if (part.shown) {
          const target = this.#portalTarget(part);
          if (target !== void 0 && this.#moves(part, target)) {
            this.#unbind(part);
            this.#move(part, target);
          }
          const attrs2 = attrs(record);
          if (attrs2.hidden === void 0 && (conditional(record) || "hidden" in attrs2)) {
            part.el.removeAttribute("hidden");
          }
          this.#apply(part, attrs2);
          if (binds) {
            binds.push(() => {
              if (!part.unbind && part.shown && this.#parts.has(part)) {
                this.#bind(
                  part,
                  part.record ?? this.#instance.part(part.slot, part.props)
                );
              }
            });
          } else if (!part.unbind) {
            this.#bind(part, record);
          }
        } else {
          if (part.unbind) {
            this.#apply(part, attrs(record));
            this.#unbind(part);
          }
          part.lastAttrs = void 0;
          if (!part.el.hasAttribute("hidden")) {
            part.el.setAttribute("hidden", "");
          }
          if (!part.el.hasAttribute("data-slot")) {
            part.el.setAttribute(
              "data-slot",
              part.slot === "root" ? instance.name : `${instance.name}-${part.slot}`
            );
          }
          this.#restore(part);
        }
      }
      // Binding and unbinding can change state, which syncs parts again. The part
      // counts as bound from the start, so a nested sync never binds it twice,
      // and as unbound from the start, so it never unbinds twice.
      #bind(part, record) {
        let cleanup;
        let unbound = false;
        part.unbind = () => {
          unbound = true;
          cleanup?.();
        };
        cleanup = bind(record, part.el);
        if (unbound) {
          cleanup();
        }
      }
      #unbind(part) {
        const unbind = part.unbind;
        part.unbind = void 0;
        unbind?.();
      }
      // Where a portaled slot's part belongs: a container, or null for in
      // place. Undefined for slots that never move.
      #portalTarget(part) {
        if (!config.portal?.slots.includes(part.slot)) {
          return void 0;
        }
        return portalTarget(config.portal.container(this, part));
      }
      #moves(part, target) {
        return target ? part.el.parentNode !== target : !!part.placeholder;
      }
      // Moves a part into its container, or back in place for null.
      #move(part, target) {
        this.#restore(part);
        if (!target) {
          return;
        }
        part.placeholder = document.createComment(`${tagName} ${part.slot}`);
        part.el.replaceWith(part.placeholder);
        target.appendChild(part.el);
        portals.set(part.el, target);
        renderedAt(part.el, () => part.placeholder);
      }
      // The attributes given from around the root, found from the root, so a
      // part moved into a container keeps them. Written again with the part's
      // own, so a class a framework wrote over comes back.
      #give(part) {
        giving?.give(this, primitive, part, `${this.#channel}:given`);
      }
      #giveAll = () => {
        for (const part of this.#parts) {
          this.#give(part);
        }
      };
      // An attribute the owner writes on itself is state, not an option, like a
      // grouped checkbox's `disabled` from its group, so it never disables it for good.
      #apply(part, attrs2) {
        const inner = innerPart(part, this);
        if (inner?.dataSlot) {
          attrs2 = { ...attrs2, "data-slot": inner.dataSlot };
        }
        if (giving) {
          this.#give(part);
        }
        if (sameAttrs(part.lastAttrs, attrs2) && sameAuthored(part)) {
          return;
        }
        part.lastAttrs = attrs2;
        part.dataSlot = attrs2["data-slot"];
        const rendering = this.#rendering;
        this.#rendering = part.el === this;
        this.#applying.add(part);
        try {
          applyRenderAttrs(part.el, attrs2, this.#channel);
          part.authored = readAuthored(part.el, attrs2);
        } finally {
          this.#rendering = rendering;
          this.#applying.delete(part);
        }
        if (this.#stale.delete(part)) {
          this.#sync(part);
        }
      }
      // What the owner writes on its parts' elements. By host, not instance, so
      // one put back on the page replaces what its last instance wrote, like its parts' ids.
      get #channel() {
        return `render:${autoId(this)}`;
      }
      #restore(part) {
        if (!part.placeholder) {
          return;
        }
        part.placeholder.replaceWith(part.el);
        part.placeholder = void 0;
        portals.delete(part.el);
      }
    }
  );
}
var stringAttributes = /* @__PURE__ */ new Set(["payload"]);
function definePartElement(tagName, config) {
  if (!claimTag(tagName)) {
    return;
  }
  const schema = config.props ?? {};
  const schemaEntries = compileSchema(schema);
  const properties = config.properties ?? [];
  const fromAttribute = properties.filter((name) => stringAttributes.has(name));
  const fromAttributeSet = new Set(fromAttribute);
  const fromEntries = Object.entries(config.from ?? {});
  const ids = config.ids ?? [];
  const upgradeKeys = [...properties, ...schemaEntries.map(([name]) => name)];
  setDisplay(tagName, config.display, "align" in schema);
  customElements.define(
    tagName,
    class PartElement extends (config.formAssociated ? formAssociated(HTMLElement) : HTMLElement) {
      static observedAttributes = [
        ...schemaEntries.map(([, attr]) => attr),
        ...fromAttribute,
        "for",
        ...semantics
      ];
      #owner;
      #part;
      #properties;
      static {
        for (const name of properties) {
          const fromAttr = fromAttributeSet.has(name);
          Object.defineProperty(PartElement.prototype, name, {
            get() {
              const value = this.#properties?.[name];
              if (fromAttr) {
                return value !== void 0 ? value : this.getAttribute(name) ?? void 0;
              }
              return value ?? (schema[name] && readAttribute(this, name, schema[name]));
            },
            set(value) {
              ;
              (this.#properties ??= {})[name] = value;
              this.attributeChangedCallback("");
            }
          });
        }
        reflectAttributes(
          PartElement.prototype,
          schema,
          config.defaults,
          fromEntries.map(([name]) => name)
        );
      }
      // What the element says itself, its attributes and properties, wins
      // over what its surroundings give it.
      #props() {
        const props = readAttributes(this, schemaEntries);
        if (config.context) {
          const ctx = config.context(this);
          for (const key in ctx) {
            if (!(key in props)) {
              props[key] = ctx[key];
            }
          }
        }
        for (const name of properties) {
          const value = this.#properties?.[name];
          if (value !== void 0) {
            props[name] = value;
          } else if (fromAttributeSet.has(name) && this.hasAttribute(name)) {
            props[name] = this.getAttribute(name);
          }
        }
        for (const [name, { slot, prop }] of fromEntries) {
          props[name] ??= propsAround(this, slot, this.#owner)?.[prop];
        }
        for (const name of ids) {
          props[name] ??= autoId(this);
        }
        if (props.value === void 0 && props.id === void 0) {
          props.id = autoId(this);
        }
        if (config.keyed && hasRichValue(props)) {
          props.id ??= instanceOf(this.#owner)?.api.internal.keyOf(
            props.value
          );
        }
        return withEvents(this, props, emptyList, config.actions);
      }
      // Watches the children for the element the part binds, which can come
      // later or be replaced, like a framework's conditional content.
      #children;
      #undefinedTags = /* @__PURE__ */ new Set();
      connectedCallback() {
        if (inDragPreview(this)) {
          return;
        }
        upgradeProperties(this, upgradeKeys);
        adoptStyles(this);
        if ((config.target || this.hasAttribute("as-child")) && !this.#children) {
          this.#children = new MutationObserver(() => this.#retarget());
          this.#children.observe(this, { childList: true });
        }
        if (config.target && deepTargets.has(config.target)) {
          this.#retargetOnceDefined();
        }
        const owner = findOwner(this, config.owner) ?? this.#owner;
        if (!owner) {
          return queueMicrotask(() => this.#findOwnerLater());
        }
        if (!("register" in owner)) {
          customElements.whenDefined(owner.localName).then(() => this.isConnected && this.connectedCallback());
          return;
        }
        if (owner === this.#owner && this.#part && registered.has(this.#part)) {
          return;
        }
        if (this.#owner && this.#part) {
          this.#owner.unregister(this.#part);
        }
        const el = boundElement(this, config.target);
        if (!el) {
          return queueMicrotask(() => {
            if (this.isConnected && !this.#part && !boundElement(this, config.target)) {
              warn(`<${tagName}> needs an element inside it.`);
            }
          });
        }
        if (!this.#part) {
          config.render?.(this);
          if (this.#part) {
            return;
          }
        }
        this.#owner = owner;
        const hasReread = Boolean(config.context || config.from);
        this.#part = {
          slot: config.slot,
          feature: config.feature,
          el,
          props: hasReread ? {} : this.#props(),
          reread: hasReread ? () => this.#props() : void 0,
          keyed: config.keyed
        };
        partOwners.set(this, owner);
        slotParts.set(this, this.#part);
        owner.register(this.#part);
      }
      // Put back on the page, a part can connect before what leads to its owner
      // does, like an item in a list its owner renders again. Warned only when
      // the owner is still missing once the task's other elements connected.
      #findOwnerLater() {
        if (!this.isConnected || this.#owner) {
          return;
        }
        if (findOwner(this, config.owner)) {
          this.connectedCallback();
        } else if (config.alone) {
          config.alone(boundElement(this, config.target) ?? this, this);
        } else if (!this.hasAttribute("for")) {
          warn(`<${tagName}> must be inside ${config.owner}.`);
        }
      }
      // A component inside, defined after this part, may bind the element
      // `target` picked, like a nested popover's trigger button.
      #retargetOnceDefined() {
        for (const inner of this.querySelectorAll(":not(:defined)")) {
          const tag = inner.localName;
          if (!this.#undefinedTags.has(tag)) {
            this.#undefinedTags.add(tag);
            const ref2 = new WeakRef(this);
            customElements.whenDefined(tag).then(() => {
              const part = ref2.deref();
              if (part) {
                part.#undefinedTags.delete(tag);
                part.#retarget();
              }
            });
          }
        }
      }
      // The element the part binds came, left or was replaced: the part lets go
      // of the old one and registers again with what's there now. One the owner
      // moved into a portal, like an input a sheet puts in its header, stays bound.
      #retarget() {
        const old = this.#part?.el;
        if (!this.isConnected || old && portals.has(old)) {
          return;
        }
        const el = boundElement(this, config.target);
        if (el === (old ?? null)) {
          return;
        }
        if (this.#owner && this.#part) {
          this.#owner.unregister(this.#part);
        }
        this.#owner = void 0;
        this.#part = void 0;
        if (el) {
          this.connectedCallback();
        }
      }
      disconnectedCallback() {
        whenGone(this, () => {
          this.#children?.disconnect();
          this.#children = void 0;
          if (this.#owner && this.#part) {
            this.#owner.unregister(this.#part);
          }
          partOwners.delete(this);
          slotParts.delete(this);
          this.#owner = void 0;
          this.#part = void 0;
        });
      }
      attributeChangedCallback(name) {
        markAuthored(this, name);
        if (semantics.includes(name)) {
          return;
        }
        if (name === "for") {
          if (this.hasAttribute("for") && !findOwnerAgain.has(this)) {
            findOwnerAgain.set(this, () => {
              if (this.isConnected) {
                this.connectedCallback();
              }
            });
          }
          if (!this.isConnected) {
            return;
          }
          if (!findOwner(this, config.owner) && this.#owner && this.#part) {
            this.#owner.unregister(this.#part);
            this.#owner = void 0;
            partOwners.delete(this);
          }
          this.connectedCallback();
          return;
        }
        if (!this.#owner || !this.#part) {
          if (config.alone && this.isConnected && !findOwner(this, config.owner)) {
            config.alone(boundElement(this, config.target) ?? this, this);
          }
          return;
        }
        const previous = this.#part.props;
        this.#part.props = this.#props();
        const next = this.#part.props;
        const rebind = rekeyed(previous, next) || !!config.rebind?.some((name2) => previous[name2] !== next[name2]);
        this.#owner.update(this.#part, rebind);
        config.changed?.(this);
      }
    }
  );
}
var rootTags = /* @__PURE__ */ new WeakMap();
var rootTargets = /* @__PURE__ */ new Map();
function elementProps(props, schema, kinds = {}, own = false) {
  const attributes = {};
  const properties = [];
  const ids = [];
  const actions = [];
  let keyed = false;
  const from = {};
  for (const [name, spec] of Object.entries({ ...props, ...kinds })) {
    if (!spec) {
      continue;
    }
    if (typeof spec === "object") {
      const [slot, prop = name] = spec.from.split(".");
      if (slot in schema.slots) {
        from[name] = { slot, prop };
      }
      if (!(own && slot in schema.slots) && !(name in kinds)) {
        continue;
      }
    }
    const kind = typeof spec === "object" ? spec.kind : spec;
    if (kind === "value") {
      properties.push(name);
    } else if (kind === "action") {
      actions.push(name);
    } else if (kind === "id") {
      ids.push(name);
    } else if (kind === "key") {
      keyed = true;
    }
    if (kind === "value" || kind === "action" || kind === "callback") {
      continue;
    }
    if (name !== "id" || name in kinds) {
      attributes[name] = kind === "id" || kind === "key" ? "string" : kind;
    }
  }
  return {
    attributes,
    properties,
    ids,
    actions,
    keyed,
    from: Object.keys(from).length ? from : void 0
  };
}
var popupTargets = ["anchor", "initialFocus", "finalFocus"];
var tagOf = (tagOrOptions) => typeof tagOrOptions === "string" ? { tag: tagOrOptions } : tagOrOptions;
function partElement(primitive, key, tagOrOptions, root, own = false) {
  const schema = schemaOf(primitive);
  if (key === "root") {
    const {
      tag: tag2,
      self,
      kinds: kinds2,
      properties: properties2 = [],
      ...options2
    } = tagOf(tagOrOptions);
    rootTags.set(primitive, [
      .../* @__PURE__ */ new Set([...rootTags.get(primitive) ?? [], tag2])
    ]);
    rootTargets.set(tag2, options2.target);
    const { debug: _debug, ...optionSchema } = schema.options;
    const props2 = elementProps(optionSchema, schema, kinds2);
    const config2 = {
      ...options2,
      self: self ?? ("root" in schema.slots && !options2.children?.root ? "root" : void 0),
      attributes: props2.attributes,
      // Live state has its own property.
      properties: [.../* @__PURE__ */ new Set([...props2.properties, ...properties2])].filter(
        (name) => !options2.state?.[name]
      ),
      actions: props2.actions
    };
    return { kind: "owner", key, tagName: tag2, config: config2 };
  }
  const {
    tag,
    slot = key,
    owners = [],
    kinds,
    properties = [],
    ...options
  } = tagOf(tagOrOptions);
  const roots2 = rootTags.get(primitive);
  if (!roots2) {
    throw new Error(
      `<${tag}> is a part of ${primitive.name}: define its root first.`
    );
  }
  const slotSchema = schema.slots[slot] ?? (options.feature?.slots[slot] && (options.feature.slots[slot].props ?? {}));
  if (!slotSchema) {
    throw new Error(`<${tag}>: ${primitive.name} has no ${slot} slot.`);
  }
  const { attributes, ...props } = elementProps(slotSchema, schema, kinds, own);
  const config = {
    ...options,
    slot,
    owner: [.../* @__PURE__ */ new Set([...root ? [root] : [], ...roots2, ...owners])].join(
      ", "
    ),
    props: attributes,
    ...props,
    // A popup content's `anchor`, `initialFocus` and `finalFocus` are selector
    // attributes, or an element (or a point, or a function) set as the property.
    properties: [
      .../* @__PURE__ */ new Set([
        ...props.properties,
        ...properties,
        ...popupTargets.filter((name) => name in slotSchema)
      ])
    ]
  };
  return { kind: "part", key, tagName: tag, config };
}
function partElements(primitive, tags, own = false) {
  const { root, ...parts } = tags;
  const owner = partElement(primitive, "root", root, void 0, own);
  return [
    owner,
    ...Object.entries(
      parts
    ).flatMap(
      ([key, tag]) => tag ? [partElement(primitive, key, tag, owner.tagName, own)] : []
    )
  ];
}
function defineElement(primitive, element2) {
  if (element2.kind === "owner") {
    defineRootElement(element2.tagName, primitive, element2.config);
  } else {
    definePartElement(element2.tagName, element2.config);
  }
}
var pascal = (name) => name.replace(/(^|-)(\w)/g, (_, _dash, char) => char.toUpperCase());
function createParts(primitive, tags, own = false) {
  const parts = {};
  for (const element2 of partElements(primitive, tags, own)) {
    defineElement(primitive, element2);
    parts[pascal(element2.key)] = typeof customElements === "undefined" ? void 0 : customElements.get(element2.tagName);
  }
  return parts;
}
function definePart(primitive, slot, tagOrOptions) {
  defineElement(primitive, partElement(primitive, slot, tagOrOptions));
}

// ../../../js/node_modules/.pnpm/@ui-sdk+web@0.1.0-beta.25_@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/web/dist/popup.js
var popupPortal = {
  slots: ["content"],
  container: (el, part) => {
    const own = part?.slot === "content" ? part.el?.getAttribute("container") ?? null : null;
    const selector = own ?? el.getAttribute("container");
    return selector ? findContainer(el, selector) : inheritedPortal(el);
  }
};
var viewports = /* @__PURE__ */ new WeakMap();
var sheetViewports = /* @__PURE__ */ new WeakSet();
var isSheetViewport = (el) => sheetViewports.has(el);
function sheetPortal(viewportTag, slots = popupPortal.slots) {
  return {
    slots,
    container(el, part) {
      const holder = part.slot === "content" ? part.el?.parentElement : null;
      const around = holder?.closest(viewportTag);
      if (holder && around && isPartOf(around, el) && !isSheetViewport(around)) {
        return holder;
      }
      const target = popupPortal.container(el, part);
      const instance = instanceOf(el);
      if (!instance || part.slot === "viewport" || attrs(instance.part(part.slot, part.props))["data-presentation"] !== "sheet") {
        return target;
      }
      let viewport = viewports.get(el);
      if (!viewport) {
        const created = el.ownerDocument.createElement(viewportTag);
        created.setAttribute(
          "data-slot",
          attrs(instance.part("viewport", {}))["data-slot"] ?? ""
        );
        new MutationObserver(
          () => created.hasChildNodes() || created.remove()
        ).observe(created, {
          childList: true
        });
        viewports.set(el, created);
        sheetViewports.add(created);
        viewport = created;
      }
      const container = portalTarget(target);
      const parent = container ?? el;
      if (viewport.parentNode !== parent) {
        parent.append(viewport);
      }
      passPortalOn(viewport, container);
      return viewport;
    }
  };
}
var popupKinds = { container: "string" };
var popupApi = ["isOpen", "setOpen", "open", "close", "toggle", "getPayload", "focus"];
var popupState = {
  open: {
    get: (api) => api.isOpen(),
    set: (api, open) => api.setOpen(!!open)
  }
};

// ../../../js/node_modules/.pnpm/@ui-sdk+web@0.1.0-beta.25_@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/web/dist/list.js
var templateOf = (el) => el?.querySelector(":scope > template") ?? null;
function copy(template, tagName, deep = true) {
  const model = template?.content.querySelector(tagName);
  return model ? model.cloneNode(deep) : document.createElement(tagName);
}
function element(tagName, attributes = {}, text, template) {
  const el = copy(template, tagName);
  for (const [name, value] of Object.entries(attributes)) {
    if (value === void 0 || value === false) {
      continue;
    }
    el.setAttribute(name, value === true ? "" : value);
  }
  if (text) {
    const slot = el.querySelector(`${tagName}-text`);
    if (slot) {
      slot.textContent = text;
    } else {
      el.prepend(text);
    }
  }
  return el;
}
function listAttribute(value) {
  return value.split(",").map((item) => item.trim()).filter(Boolean);
}
var itemText = {
  context: (el) => ({
    text: el.textContent || (el.parentElement?.closest(el.localName.replace(/-text$/, ""))?.getAttribute("label") ?? ""),
    write: true
  }),
  kinds: { text: null, write: null }
};
var stashedEmpty = {
  display: "block",
  context: () => ({ stash: true }),
  kinds: { stash: null }
};
function renderListItems(prefix, items, toKey = (value) => String(value), template) {
  return items.map((entry) => {
    if (typeof entry === "string") {
      return element(
        `${prefix}-item`,
        { value: entry, label: entry },
        entry,
        template
      );
    }
    if ("type" in entry && entry.type === "separator") {
      return element(`${prefix}-separator`, {}, "", template);
    }
    if ("type" in entry && entry.type === "group") {
      const group = copy(template, `${prefix}-group`, false);
      if (entry.label) {
        group.append(
          element(`${prefix}-group-label`, {}, entry.label, template)
        );
      }
      group.append(...renderListItems(prefix, entry.items, toKey, template));
      return group;
    }
    const data = entry;
    const el = element(
      `${prefix}-item`,
      { value: toKey(data.value), label: data.label, disabled: data.disabled },
      data.label,
      template
    );
    if (data.keywords) {
      el.setAttribute("keywords", data.keywords.join(","));
    }
    if (data.shortcut) {
      el.setAttribute("shortcut", data.shortcut);
    }
    return el;
  });
}
function valuesOf(keys, items, itemToValue) {
  if (!items) {
    return keys;
  }
  const byKey = new Map(
    flattenData(items, (value) => itemKey(value, itemToValue)).map((entry) => [
      entry.key,
      entry
    ])
  );
  return keys.map((key) => byKey.get(key)?.value ?? key);
}
function adoptDefaultValue(el, items, api) {
  const start = el.getAttribute("default-value") ?? el.getAttribute("value");
  if (start === null || !items || !api) {
    return;
  }
  const multiple = el.hasAttribute("multiple") && el.getAttribute("multiple") !== "false";
  const keys = multiple ? listAttribute(start) : [start];
  const current = api.getValue();
  const named2 = multiple ? Array.isArray(current) && current.length === keys.length && current.every((value, index) => value === keys[index]) : current === keys[0];
  if (!named2) {
    return;
  }
  const values = valuesOf(keys, items, api.internal.options().itemToValue);
  if (values.every((value, index) => value === keys[index])) {
    return;
  }
  api.internal.adoptValue(multiple ? values : values[0]);
}
var generatedItems = /* @__PURE__ */ new WeakSet();
var renderedData = /* @__PURE__ */ new WeakMap();
var isGenerated = (el) => generatedItems.has(el);
function renderData(list, prefix, visible, template, toKey) {
  const own = Array.from(list.querySelectorAll(`${prefix}-item`)).some(
    (item) => !generatedItems.has(item)
  );
  if (!own && renderedData.get(list) === visible) {
    return;
  }
  if (own) {
    for (const child of Array.from(list.children)) {
      if (generatedItems.has(child)) {
        child.remove();
      }
    }
    renderedData.delete(list);
    return;
  }
  renderedData.set(list, visible);
  const fresh = renderListItems(prefix, visible, toKey, template);
  for (const el of fresh) {
    generatedItems.add(el);
    el.querySelectorAll(`${prefix}-item`).forEach(
      (item) => generatedItems.add(item)
    );
  }
  placeItems(list, fresh, isGenerated, `${prefix}-select-all`);
}
var madeFrom = /* @__PURE__ */ new WeakMap();
function placeItems(list, fresh, owned, selectAll) {
  const kept = /* @__PURE__ */ new Map();
  for (const child of list.children) {
    const made = madeFrom.get(child);
    if (made !== void 0 && owned(child) && !kept.has(made)) {
      kept.set(made, child);
    }
  }
  const items = fresh.map((el) => {
    const made = el.outerHTML;
    const old = kept.get(made);
    if (old) {
      kept.delete(made);
      return old;
    }
    madeFrom.set(el, made);
    return el;
  });
  const wanted = new Set(items);
  for (const child of Array.from(list.children)) {
    if (owned(child) && !wanted.has(child)) {
      child.remove();
    }
  }
  const current = Array.from(list.children).filter(owned);
  const end = Array.from(list.children).find(
    (child) => !owned(child) && child.localName !== selectAll
  ) ?? null;
  const placed = /* @__PURE__ */ new Set();
  let at = 0;
  for (const el of items) {
    while (current[at] && placed.has(current[at])) {
      at++;
    }
    if (current[at] === el) {
      at++;
    } else {
      list.insertBefore(el, current[at] ?? end);
    }
    placed.add(el);
  }
}

export {
  createController,
  initialApple,
  formatShortcut,
  definePrimitive,
  createPopupController,
  pointerModalAttribute,
  filterAttribute,
  selectAllKey,
  initialSelectState,
  syncSelectState,
  selectApi,
  selectSlots,
  selectSearch,
  selectItemText,
  selectItemIndicator,
  selectEmpty,
  selectStatus,
  selectClear,
  selectArrow,
  selectSelectAll,
  selectItemIcons,
  menuApi,
  menuSlots,
  menuContextTrigger,
  menuCheckable,
  menuItemIcons,
  menuArrow,
  autoId,
  wrappedButton,
  wrappedChild,
  instanceOf,
  findOwner,
  createParts,
  definePart,
  sheetPortal,
  popupKinds,
  popupApi,
  popupState,
  templateOf,
  copy,
  element,
  listAttribute,
  itemText,
  stashedEmpty,
  renderListItems,
  valuesOf,
  adoptDefaultValue,
  renderData
};
