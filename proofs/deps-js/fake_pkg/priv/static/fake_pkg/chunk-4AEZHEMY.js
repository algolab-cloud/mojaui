import {
  isComposing,
  on
} from "./chunk-HATBNPJ6.js";
import {
  enforceHidden,
  entering
} from "./chunk-67NUGLQ6.js";

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/after-bind.js
var pending = /* @__PURE__ */ new Set();
var scheduled = false;
function afterBind(write) {
  pending.add(write);
  if (!scheduled) {
    scheduled = true;
    queueMicrotask(runBindWrites);
  }
}
function runBindWrites() {
  scheduled = false;
  try {
    for (const write of pending) {
      pending.delete(write);
      write();
    }
  } finally {
    if (pending.size && !scheduled) {
      scheduled = true;
      queueMicrotask(runBindWrites);
    }
  }
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/details.js
var dismissReasons = [
  "escape-key",
  "outside-press",
  "focus-out",
  "window-blur",
  "back",
  "swipe"
];
function isDismissal(reason) {
  return dismissReasons.includes(reason);
}
var programmaticReasons = /* @__PURE__ */ new Set([
  "image-load",
  "image-error",
  "imperative",
  "item-removed",
  "unmount",
  "reset",
  "restore",
  "timeout",
  "resize",
  "page-hide"
]);
var cause;
var actingFor;
function resolveSource(reason, eventSource) {
  if (cause === "agent") {
    return actingFor ?? cause;
  }
  if (programmaticReasons.has(reason)) {
    return "programmatic";
  }
  if (eventSource) {
    const source = eventSource();
    return source === "programmatic" && cause ? cause : source;
  }
  return cause ?? "programmatic";
}
function withSource(source, run) {
  const outer = cause;
  cause = source;
  try {
    return run();
  } finally {
    cause = outer;
  }
}
function createDetails(given, source, cancelable = true) {
  if (!cancelable) {
    return { ...given, source };
  }
  let canceled = false;
  return {
    ...given,
    source,
    cancel: () => {
      canceled = true;
    },
    get canceled() {
      return canceled;
    }
  };
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/trusted.js
var trusted = (event) => event.isTrusted;

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/button-keys.js
var isField = (el) => ["INPUT", "TEXTAREA", "SELECT"].includes(el.tagName) || !!el.isContentEditable;
var pressesItself = (el, key) => el.tagName === "BUTTON" || isField(el) || el.matches("a[href]") && (key === "Enter" || el.getAttribute("role") !== "button");
function keyClick(event, el) {
  const click = () => typeof el.click === "function" ? el.click() : el.dispatchEvent(
    new MouseEvent("click", { bubbles: true, cancelable: true })
  );
  if (trusted(event)) {
    withSource("keyboard", click);
  } else {
    click();
  }
}
function buttonKeydown(event, el) {
  if (event.target !== el || pressesItself(el, event.key)) {
    return;
  }
  if (event.key === "Enter") {
    event.preventDefault();
    if (!event.repeat) {
      keyClick(event, el);
    }
  } else if (event.key === " ") {
    event.preventDefault();
  }
}
function buttonKeyup(event, el) {
  if (event.target === el && event.key === " " && !pressesItself(el, " ")) {
    keyClick(event, el);
  }
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/button-type.js
function isButtonType(type) {
  return type === "button" || type === "submit" || type === "reset";
}
function takesButtonType(localName) {
  return localName === "button" || localName === "input" || localName.includes("-");
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/dev-stub.js
var dev = false;
function emit(_event) {
}
function warn(_message, _from, _detail) {
}
function warnMissing(slots, _from) {
  return slots;
}
function exposeShortcuts(_list) {
}
function checkRoles(_slots, _from) {
}
function checkRole(_definition, _slot, _own, _role, _from, _live) {
}
function checkFocus(_focus, _slot, _el, _from) {
}
function expectControlled(_instance, _info, _current) {
}
function forgetControlled(_instance) {
}
function heardControlled(_instance, _options) {
}
function measured(read) {
  read();
}
var isMeasuring = () => false;
function checkEvent(_reason, _event, _from) {
}
function checkPrevented(_name, _prevented, _details, _from) {
}
function checkControlled(_from, _keys, _options, _paired) {
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/store.js
var changedInPlace = /* @__PURE__ */ new WeakSet();
function sameValue(a, b) {
  if (Object.is(a, b)) {
    return true;
  }
  if (!Array.isArray(a) || !Array.isArray(b) || a.length !== b.length) {
    return false;
  }
  if (changedInPlace.has(a) || changedInPlace.has(b)) {
    return false;
  }
  return a.every((item, index) => Object.is(item, b[index]));
}
var isPlainObject = (value) => {
  if (typeof value !== "object" || value === null) {
    return false;
  }
  const prototype = Object.getPrototypeOf(value);
  return prototype === Object.prototype || prototype === null;
};
function sameSlotState(a, b) {
  return sameWithin(a, b, void 0);
}
function sameWithin(a, b, open) {
  if (Object.is(a, b)) {
    return true;
  }
  const arrays = Array.isArray(a) && Array.isArray(b);
  if (!arrays && !(isPlainObject(a) && isPlainObject(b))) {
    return false;
  }
  if (open) {
    for (let index = 0; index < open.length; index += 2) {
      if (open[index] === a && open[index + 1] === b) {
        return true;
      }
    }
  }
  const within = open ?? [];
  within.push(a, b);
  try {
    if (arrays) {
      const left2 = a;
      const right2 = b;
      if (left2.length !== right2.length || changedInPlace.has(left2) || changedInPlace.has(right2)) {
        return false;
      }
      for (let index = 0; index < left2.length; index++) {
        if (!sameWithin(left2[index], right2[index], within)) {
          return false;
        }
      }
      return true;
    }
    const left = a;
    const right = b;
    const keys = Object.keys(left);
    if (keys.length !== Object.keys(right).length) {
      return false;
    }
    for (const key of keys) {
      if (!(key in right) || !sameWithin(left[key], right[key], within)) {
        return false;
      }
    }
    return true;
  } finally {
    within.length -= 2;
  }
}
function createStore(initial, live) {
  let state = initial;
  let followed;
  let merged;
  let reading = false;
  let viewed2;
  const listeners = /* @__PURE__ */ new Set();
  const skipping = /* @__PURE__ */ new Map();
  let fanout;
  const meta = {
    state: initial,
    renders: 0,
    writes: 0,
    touch: () => notify([], state, false, false),
    skipping
  };
  const store = {
    get() {
      return viewed2 ?? withFollowed();
    },
    // `delivered` marks keys `follow` already delivers, which parts that read
    // them through the framework skip.
    set(patch, delivered = false) {
      if (followed && !delivered && !reading) {
        const over = withFollowed();
        if (over !== state) {
          const rest = { ...over };
          for (const key in patch) {
            delete rest[key];
          }
          store.set(rest, true);
        }
      }
      let changed;
      for (const key in patch) {
        if (!sameValue(state[key], patch[key])) {
          ;
          (changed ??= []).push(key);
        }
      }
      if (!changed) {
        return;
      }
      const previous = state;
      state = { ...state, ...patch };
      meta.state = state;
      let liveOnly = live.length > 0;
      if (liveOnly) {
        for (let index = 0; index < changed.length; index++) {
          if (!live.includes(changed[index])) {
            liveOnly = false;
            break;
          }
        }
      }
      notify(changed, previous, liveOnly, delivered);
    },
    subscribe(listener) {
      listeners.add(listener);
      return () => {
        listeners.delete(listener);
      };
    },
    // The listeners of parts that select values, which `kernel/selects.ts` installs once.
    setFanout(next) {
      fanout = next;
    },
    // Keys `get()` reads from `read` from now on, ahead of `set`, like a
    // framework's props it hands over from an effect. `read` gets the state
    // the store holds.
    follow(read) {
      followed = read;
    },
    // Runs `read` with `get()` returning `next`, for state derived from state
    // the store doesn't hold yet, like what the framework is rendering.
    view(next, read) {
      const before = viewed2;
      viewed2 = next;
      try {
        return read();
      } finally {
        viewed2 = before;
      }
    }
  };
  function withFollowed() {
    if (!followed || reading) {
      return state;
    }
    reading = true;
    let over;
    try {
      over = followed(state);
    } finally {
      reading = false;
    }
    if (!over) {
      return state;
    }
    if (merged?.state === state && merged.over === over) {
      return merged.result;
    }
    let result = state;
    for (const key in over) {
      if (!sameValue(state[key], over[key])) {
        result = { ...state, ...over };
        break;
      }
    }
    merged = { state, over, result };
    return result;
  }
  function notify(changed, previous, liveOnly, delivered) {
    if (!liveOnly) {
      meta.renders++;
    }
    if (!delivered) {
      meta.writes++;
    }
    for (const listener of listeners) {
      listener(liveOnly, delivered, changed);
    }
    for (const [skip, group] of skipping) {
      let notifyGroup = !changed.length;
      if (!notifyGroup) {
        for (let index = 0; index < changed.length; index++) {
          if (!Object.hasOwn(skip, changed[index])) {
            notifyGroup = true;
            break;
          }
        }
      }
      if (notifyGroup) {
        for (const listener of group) {
          listener(liveOnly, delivered, changed);
        }
      }
    }
    fanout?.(changed, previous, liveOnly, delivered);
  }
  held.set(store, meta);
  return store;
}
var held = /* @__PURE__ */ new WeakMap();
function subscribeSkipping(store, skip, listener) {
  return join(held.get(store).skipping, skip, listener);
}
function join(groups, group, listener) {
  let members = groups.get(group);
  if (!members) {
    groups.set(group, members = /* @__PURE__ */ new Set());
  }
  members.add(listener);
  return () => {
    members.delete(listener);
    if (!members.size && groups.get(group) === members) {
      groups.delete(group);
    }
  };
}
var heldState = (store) => held.get(store).state;
var renders = (store) => held.get(store).renders;
var standFor = (owner, store) => {
  held.set(owner, held.get(store));
};
var touch = (store) => held.get(store).touch();

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/selects.js
var isReader = (values) => typeof values === "object" && values !== null && !Array.isArray(values);
var narrowedStores = /* @__PURE__ */ new WeakMap();
function narrowedOf(store) {
  const found = narrowedStores.get(store);
  if (found) {
    return found;
  }
  const narrowed = {
    selectors: /* @__PURE__ */ new Map(),
    selecting: /* @__PURE__ */ new Map()
  };
  narrowedStores.set(store, narrowed);
  store.setFanout((changed, previous, liveOnly, delivered) => {
    const state = store.get();
    const keys = changed;
    let activeSelectors;
    const notify = (value) => {
      const selector = activeSelectors?.get(String(value));
      if (typeof selector === "function") {
        selector(liveOnly, delivered, keys);
      } else if (selector) {
        for (const listener of selector) {
          listener(liveOnly, delivered, keys);
        }
      }
    };
    for (let index = 0; index < changed.length; index++) {
      const key = changed[index];
      const movers = narrowed.selecting.get(key);
      if (!movers) {
        continue;
      }
      activeSelectors = narrowed.selectors.get(key);
      const before = previous[key];
      for (const [moved, { naming }] of movers) {
        if (moved(before, state[key], notify) === true) {
          for (const listener of naming) {
            listener(liveOnly, delivered, keys);
          }
        }
      }
    }
  });
  return narrowed;
}
function encodeSelected(value) {
  if (typeof value === "string") {
    return `s${value.length}:${value}`;
  }
  if (typeof value === "number") {
    return `n:${value}`;
  }
  if (typeof value === "boolean") {
    return value ? "t" : "f";
  }
  if (value === null) {
    return "0";
  }
  if (value === void 0) {
    return "u";
  }
  return `o:${String(value)}`;
}
function selects(reads) {
  const narrowing = Object.entries(reads).filter(
    ([, values]) => isReader(values) || typeof values === "function" || values.length > 0
  );
  const valuesOf = (values, partView) => isReader(values) ? values.values(partView) : typeof values === "function" ? values(partView) : values;
  const moverOf = (key) => {
    const reader = reads[key];
    return isReader(reader) ? reader.moved : eachMoved;
  };
  const formatValues = (values) => {
    let out = `${values.length}:`;
    for (let index = 0; index < values.length; index++) {
      if (index) {
        out += ",";
      }
      out += encodeSelected(values[index]);
    }
    return out;
  };
  const staticKey = !narrowing.length ? "" : narrowing.every(([, values]) => Array.isArray(values)) ? narrowing.map(
    ([key, values]) => `${String(key)}=${formatValues(values)}`
  ).join("|") : void 0;
  return {
    /**
     * The values a part reads `key` by, an empty list for a key it never
     * reads, or nothing for a key it reads whole: one it doesn't list, or one
     * read by name, since only its reader knows what a change reaches.
     */
    reading(part, props, key) {
      const values = Object.hasOwn(reads, key) ? reads[key] : void 0;
      if (values === void 0 || isReader(values)) {
        return void 0;
      }
      const list = typeof values === "function" ? values(view(part, props)) : values;
      return list;
    },
    /** The values a part selects on, which it subscribes again for when they change. */
    selection(part, props) {
      if (staticKey !== void 0) {
        return staticKey;
      }
      const partView = view(part, props);
      let out = "";
      for (let index = 0; index < narrowing.length; index++) {
        const [key, source] = narrowing[index];
        if (index) {
          out += "|";
        }
        out += `${String(key)}=${formatValues(valuesOf(source, partView))}`;
      }
      return out;
    },
    /**
     * Runs `listener` when a change can affect the part: a key it selects on
     * took or left one of its values, or any other key changed. Every part of
     * the slot skips the listed keys as one group.
     */
    subscribe(part, listener, props) {
      const { store } = part;
      const leaveSkipping = subscribeSkipping(store, reads, listener);
      if (!narrowing.length) {
        return leaveSkipping;
      }
      const narrowed = narrowedOf(store);
      const partView = view(part, props);
      const joined = [];
      for (let index = 0; index < narrowing.length; index++) {
        const [key, source] = narrowing[index];
        const values = valuesOf(source, partView);
        const moved = moverOf(key);
        joined.push([key, values, moved]);
        for (let i = 0; i < values.length; i++) {
          enter(narrowed, key, values[i], listener, moved);
        }
        if (moved !== eachMoved) {
          hold(narrowed, key, moved, listener);
        }
      }
      let subscribed = true;
      return () => {
        if (!subscribed) {
          return;
        }
        subscribed = false;
        leaveSkipping();
        for (let index = 0; index < joined.length; index++) {
          const [key, values, moved] = joined[index];
          for (let i = 0; i < values.length; i++) {
            leave(narrowed, key, values[i], listener, moved);
          }
          if (moved !== eachMoved) {
            release(narrowed, key, moved, listener);
          }
        }
      };
    }
  };
}
function enter(narrowed, key, value, listener, moved) {
  hold(narrowed, key, moved);
  let selectors = narrowed.selectors.get(key);
  if (!selectors) {
    narrowed.selectors.set(key, selectors = /* @__PURE__ */ new Map());
  }
  const name = String(value);
  const selector = selectors.get(name);
  if (!selector) {
    selectors.set(name, listener);
  } else if (typeof selector === "function") {
    if (selector !== listener) {
      selectors.set(name, /* @__PURE__ */ new Set([selector, listener]));
    }
  } else {
    selector.add(listener);
  }
}
function leave(narrowed, key, value, listener, moved) {
  const selectors = narrowed.selectors.get(key);
  const name = String(value);
  const selector = selectors?.get(name);
  if (selector === listener) {
    selectors.delete(name);
  } else if (typeof selector === "object") {
    selector.delete(listener);
    if (!selector.size) {
      selectors.delete(name);
    }
  }
  if (selectors && !selectors.size) {
    narrowed.selectors.delete(key);
  }
  release(narrowed, key, moved);
}
function hold({ selecting }, key, moved, reader) {
  let movers = selecting.get(key);
  if (!movers) {
    selecting.set(key, movers = /* @__PURE__ */ new Map());
  }
  let mover = movers.get(moved);
  if (!mover) {
    movers.set(moved, mover = { held: 0, naming: /* @__PURE__ */ new Set() });
  }
  mover.held++;
  if (reader) {
    mover.naming.add(reader);
  }
}
function release({ selecting }, key, moved, reader) {
  const movers = selecting.get(key);
  const mover = movers?.get(moved);
  if (!movers || !mover) {
    return;
  }
  if (reader) {
    mover.naming.delete(reader);
  }
  if (--mover.held) {
    return;
  }
  movers.delete(moved);
  if (!movers.size) {
    selecting.delete(key);
  }
}
function eachMoved(before, after, notify) {
  if (before == null) {
    before = emptyLike(after, before);
  } else if (after == null) {
    after = emptyLike(before, after);
  }
  if (isRecord(before) && isRecord(after)) {
    for (const name in before) {
      if (!Object.hasOwn(after, name) || !Object.is(before[name], after[name])) {
        notify(name);
      }
    }
    for (const name in after) {
      if (!Object.hasOwn(before, name)) {
        notify(name);
      }
    }
    return;
  }
  if (!Array.isArray(before) || !Array.isArray(after)) {
    notify(before);
    notify(after);
    return;
  }
  let start = 0;
  let end = 0;
  while (start < before.length && before[start] === after[start]) {
    start++;
  }
  while (end < before.length - start && end < after.length - start && before[before.length - 1 - end] === after[after.length - 1 - end]) {
    end++;
  }
  for (let index = start; index < before.length - end; index++) {
    notify(before[index]);
  }
  for (let index = start; index < after.length - end; index++) {
    notify(after[index]);
  }
}
var isRecord = (value) => !!value && Object.getPrototypeOf(value) === Object.prototype;
var noItems = [];
var noEntries = {};
var emptyLike = (other, missing) => Array.isArray(other) ? noItems : isRecord(other) ? noEntries : missing;

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/kernel/part.js
var emptyState = Object.freeze({});
var emptyAttrs = Object.freeze({});
var emptyHandlers = Object.freeze({});
var viewed = /* @__PURE__ */ Symbol();
var ownerOf = (part) => part.owner;
var definitionOf = (part) => ownerOf(part).slots[part.slot];
var AsleepPart = class {
  slot;
  key;
  mapKey;
  id;
  store;
  props;
  el = void 0;
  owner;
  leases = 0;
  constructor(slot, key, mapKey, id, store, props, owner) {
    this.slot = slot;
    this.key = key;
    this.mapKey = mapKey;
    this.id = id;
    this.store = store;
    this.props = props;
    this.owner = owner;
  }
  get api() {
    return this.owner.api;
  }
};
var AsleepView = class {
  id;
  key;
  props;
  [viewed];
  constructor(part, props) {
    this.id = part.id;
    this.key = part.key;
    this.props = props;
    this[viewed] = part;
  }
  get api() {
    return awake(this[viewed]);
  }
};
var AsleepContext = class {
  el;
  id;
  key;
  props;
  store;
  #part;
  constructor(part, props) {
    this.el = part.el;
    this.id = part.id;
    this.key = part.key;
    this.props = props;
    this.store = part.store;
    this.#part = part;
  }
  get api() {
    return awake(this.#part);
  }
};
var isAsleep = (value) => value instanceof AsleepContext;
function view(part, props) {
  const kept = part;
  if (kept.owner.sleeping) {
    return new AsleepView(kept, props);
  }
  const cached = kept.view;
  if (cached && cached.props === props && cached.api === part.api) {
    return cached;
  }
  const next = { id: part.id, key: part.key, props, api: part.api };
  if (props === part.props) {
    kept.view = next;
  }
  return next;
}
var context = (part, props = part.props) => ownerOf(part).sleeping ? new AsleepContext(part, props) : {
  el: part.el,
  id: part.id,
  key: part.key,
  props,
  store: part.store,
  api: part.api
};
function lease(part) {
  if (part.dropped && !part.owner.parts.has(part.mapKey)) {
    enlist(part);
    part.dropped = false;
  }
  part.leases++;
  let held22 = true;
  return () => {
    if (!held22) {
      return;
    }
    held22 = false;
    if (--part.leases) {
      return;
    }
    const { owner } = part;
    if (!owner.released) {
      owner.released = [part];
      queueMicrotask(() => sweep(owner));
    } else {
      owner.released.push(part);
    }
  };
}
function provisional(part) {
  const { owner } = part;
  if (!owner.released) {
    owner.released = [part];
    queueMicrotask(() => sweep(owner));
  } else {
    owner.released.push(part);
  }
}
function sweep(owner) {
  const released = owner.released;
  if (!released) {
    return;
  }
  owner.released = void 0;
  for (let index = 0; index < released.length; index++) {
    const part = released[index];
    if (!part.leases && owner.parts.get(part.mapKey) === part) {
      owner.parts.delete(part.mapKey);
      const slot = owner.keyed.get(part.slot);
      if (slot === part) {
        owner.keyed.delete(part.slot);
      } else if (slot instanceof Map && slot.get(part.key) === part) {
        slot.delete(part.key);
      }
      part.dropped = true;
    }
  }
}
function ordered(owner) {
  const { parts } = owner;
  if (owner.unordered) {
    owner.unordered = false;
    let last = 0;
    let sorted = true;
    for (const part of parts.values()) {
      if (part.rank < last) {
        sorted = false;
        break;
      }
      last = part.rank;
    }
    if (!sorted) {
      const all = [...parts.values()].sort((a, b) => a.rank - b.rank);
      parts.clear();
      for (const part of all) {
        parts.set(part.mapKey, part);
      }
    }
  }
  return parts;
}
function enlist(part) {
  const { owner } = part;
  const { parts, keyed } = owner;
  part.rank = ++owner.rank;
  parts.set(part.mapKey, part);
  const slot = keyed.get(part.slot);
  if (!slot) {
    keyed.set(part.slot, part);
  } else if (slot instanceof Map) {
    slot.set(part.key, part);
  } else if (slot.key === part.key) {
    keyed.set(part.slot, part);
  } else {
    const map = /* @__PURE__ */ new Map();
    map.set(slot.key, slot);
    map.set(part.key, part);
    keyed.set(part.slot, map);
  }
}
function attrs(part, props = part.props, state = part.store.get()) {
  const owner = ownerOf(part);
  const definition = owner.slots[part.slot];
  const declared = definition.role;
  const context2 = definition.attrs || typeof declared === "function" || dev && definition.live ? view(part, props) : void 0;
  const own = definition.attrs?.(state, context2);
  const role = typeof declared === "function" ? declared(state, context2) : declared;
  if (dev) {
    checkRole(
      definition,
      part.slot,
      own,
      role,
      { component: owner.label, id: part.id },
      definition.live?.read(state, context2)
    );
  }
  if (own) {
    const known = slotFlags.get(definition);
    if (known === void 0) {
      slotFlags.set(definition, flagsIn(own));
    } else {
      const flags = known | flagsIn(own);
      if (flags !== known) {
        slotFlags.set(definition, flags);
      }
    }
  }
  const authored = props.id;
  part.made = authored === void 0 || own?.id !== authored ? own?.id ?? null : void 0;
  const dataSlot = owner.slotNames[part.slot] ?? (owner.slotNames[part.slot] = part.slot === "root" ? owner.name : `${owner.name}-${part.slot}`);
  const result = declared === void 0 ? { "data-slot": dataSlot, ...own } : { "data-slot": dataSlot, role, ...own };
  if (declared !== void 0) {
    result.role = role;
  }
  if (part.el?.localName && isButtonType(result.type) && !takesButtonType(part.el.localName)) {
    result.type = void 0;
  }
  return aliased(part, result);
}
var authorOwned = /* @__PURE__ */ new Set([
  "aria-label",
  "aria-labelledby",
  "aria-description",
  "aria-roledescription",
  "aria-valuetext",
  "title",
  "autocomplete",
  "autocapitalize",
  "autocorrect",
  "spellcheck",
  "inputmode",
  "enterkeyhint"
]);
function yieldToAuthor(attrs2, given, valueOf) {
  let result;
  for (const name in attrs2) {
    if (attrs2[name] !== void 0 && authorOwned.has(name) && given(name)) {
      ;
      (result ??= { ...attrs2 })[name] = void 0;
    }
  }
  if (madeLabel(attrs2["aria-labelledby"]) && given("aria-label") && (!valueOf || names(valueOf("aria-label")))) {
    ;
    (result ??= { ...attrs2 })["aria-labelledby"] = void 0;
  }
  return result ?? attrs2;
}
var names = (label) => typeof label !== "string" || label.trim() !== "";
var madeLabel = (value) => typeof value === "string" && value.split(/\s+/).every((id) => id.startsWith("ui-sdk-"));
function present(part, props = part.props, state = part.store.get()) {
  const read = definitionOf(part).present;
  return read ? read(state, view(part, props)) : true;
}
function conditional(part) {
  return definitionOf(part).present !== void 0;
}
function liveAttrs(part, props = part.props) {
  const read = definitionOf(part).live;
  return read ? aliased(
    part,
    read.read(part.store.get(), view(part, props))
  ) : emptyAttrs;
}
var selectedKeys = (part, props = part.props) => definitionOf(part).selects?.selection(part, props) ?? "";
var skipNone = {};
function subscribe(part, listener, props = part.props) {
  const narrowed = definitionOf(part).selects;
  const unlease = lease(part);
  const unsubscribe = narrowed ? narrowed.subscribe(part, listener, props) : subscribeSkipping(part.store, skipNone, listener);
  return () => {
    unlease();
    unsubscribe();
  };
}
function handlers(part) {
  const kept = part;
  const definition = definitionOf(part);
  if (kept.handlersFor === definition && kept.handlers) {
    return kept.handlers;
  }
  const { on: events, press: activate } = definition;
  const button = canBeButton(definition);
  if (!events && typeof activate !== "function" && !button) {
    kept.handlersFor = definition;
    return kept.handlers = emptyHandlers;
  }
  const result = {};
  for (const type in events) {
    const handler = events[type];
    result[type] = (event) => {
      if (event.defaultPrevented || ignoredKey(event)) {
        return;
      }
      handler(event, context(part));
    };
  }
  if (typeof activate === "function") {
    result.click ??= (event) => {
      if (!event.defaultPrevented) {
        kept.owner.sleeping?.wake();
        activate(context(part), event);
      }
    };
  }
  if (button) {
    pressByKey(kept, result);
  }
  kept.handlersFor = definition;
  return kept.handlers = result;
}
var canBeButton = (definition) => definition.role === "button" || !!definition.roles?.includes("button") || definition.role === void 0 && typeof definition.press === "function";
function pressByKey(part, result) {
  const { keydown, keyup } = result;
  const role = () => {
    const declared = definitionOf(part).role;
    return typeof declared === "function" ? declared(part.store.get(), view(part, part.props)) : declared ?? part.el?.getAttribute("role");
  };
  const button = (event) => event.target === part.el && !ignoredKey(event) && role() === "button";
  let spaceDown = false;
  result.keydown = (event) => {
    keydown?.(event);
    const handled = event.defaultPrevented || !button(event);
    if (event.key === " ") {
      spaceDown = !handled;
    }
    if (!handled) {
      buttonKeydown(event, part.el);
    }
  };
  result.keyup = (event) => {
    keyup?.(event);
    if (event.key !== " " || !spaceDown) {
      return;
    }
    spaceDown = false;
    if (!event.defaultPrevented && button(event)) {
      buttonKeyup(event, part.el);
    }
  };
}
function firstAsleep(view2, slot) {
  const part = view2[viewed];
  if (!part) {
    return void 0;
  }
  let first;
  for (const other of ordered(part.owner).values()) {
    if (other.slot === slot) {
      if (other.el?.isConnected) {
        return other.key;
      }
      first ??= other.key;
    }
  }
  return first;
}
function propsRendered(part) {
  part.propsListeners?.forEach((listener) => listener());
}
function awake(part) {
  ownerOf(part).sleeping?.wake();
  return part.api;
}
function onProps(part, listener) {
  const listeners = part.propsListeners ??= /* @__PURE__ */ new Set();
  listeners.add(listener);
  return () => {
    listeners.delete(listener);
  };
}
var canHide = 1;
var canMakeId = 2;
var writesButtonType = 4;
var flagsIn = (own) => ("hidden" in own ? canHide : 0) | ("id" in own ? canMakeId : 0) | (isButtonType(own.type) ? writesButtonType : 0);
function settleButtonType(part, el, host) {
  if (!takesButtonType(el.localName)) {
    const own = el.type;
    if (own === void 0 || isButtonType(own)) {
      el.removeAttribute("type");
    }
  } else if (host.by === "framework" && !el.hasAttribute("type")) {
    const type = attrs(part).type;
    if (type) {
      el.setAttribute("type", String(type));
    }
  }
}
var slotFlags = /* @__PURE__ */ new WeakMap();
var attachedSets = /* @__PURE__ */ new WeakMap();
function attachedSet(list) {
  let set = attachedSets.get(list);
  if (!set) {
    set = new Set(list);
    attachedSets.set(list, set);
  }
  return set;
}
function flagsOf(part) {
  const definition = definitionOf(part);
  let flags = slotFlags.get(definition);
  if (flags === void 0) {
    const own = definition.attrs?.(part.store.get(), view(part, part.props));
    flags = own ? flagsIn(own) : 0;
    slotFlags.set(definition, flags);
  }
  return flags;
}
function bind(part, el, host = { by: "core" }) {
  const kept = part;
  const { owner } = kept;
  const listed = part.el ? kept : owner.parts.get(kept.mapKey);
  if (!listed) {
    enlist(kept);
  } else if (!part.el && listed === kept && kept.rank !== owner.rank) {
    kept.rank = ++owner.rank;
    owner.unordered = true;
  }
  const definition = definitionOf(part);
  if (dev) {
    checkShared(part, part.el, el);
    const { focus } = definition;
    checkFocus(
      typeof focus === "function" ? focus(part.store.get(), view(part, part.props)) : focus,
      part.slot,
      el,
      {
        component: owner.label,
        id: part.id
      }
    );
  }
  const binding = {};
  part.el = el;
  kept.binding = binding;
  const cleanups = [lease(kept)];
  const flags = flagsOf(part);
  if (flags & writesButtonType && el.localName) {
    settleButtonType(part, el, host);
  }
  if (flags & canHide) {
    enforceHidden(el.ownerDocument);
  }
  if ((host.by === "core" || host.attaches !== "all") && (definition.on || typeof definition.press === "function" || canBeButton(definition))) {
    const attached = host.by === "framework" && host.attaches !== "all" ? attachedSet(host.attaches) : void 0;
    let needsAttach = host.by === "core";
    if (attached) {
      for (const type in definition.on) {
        if (!attached.has(type)) {
          needsAttach = true;
          break;
        }
      }
      if (!needsAttach && (typeof definition.press === "function" && !attached.has("click") || canBeButton(definition) && !(attached.has("keydown") && attached.has("keyup")))) {
        needsAttach = true;
      }
    }
    if (needsAttach) {
      const boundHandlers = handlers(part);
      for (const type in boundHandlers) {
        if (!attached || !attached.has(type)) {
          cleanups.push(
            on(
              el,
              type,
              boundHandlers[type]
            )
          );
        }
      }
    }
  }
  if (definition.live) {
    cleanups.push(definition.live.attach(part, el));
  }
  if (host.by === "framework" && definition.direct) {
    cleanups.push(definition.direct.attach(part, el));
  }
  const early = definition.asleep?.(el, part);
  if (early) {
    cleanups.push(early);
  }
  const { sleeping } = owner;
  if (sleeping && definition.bind) {
    const late = () => {
      const cleanup = definition.bind?.(el, part);
      if (cleanup) {
        cleanups.push(cleanup);
      }
    };
    sleeping.binds.add(late);
    cleanups.push(() => sleeping.binds.delete(late));
  } else if (definition.bind) {
    const cleanup = definition.bind(el, part);
    if (cleanup) {
      cleanups.push(cleanup);
    }
  }
  if (flags & canMakeId && typeof MutationObserver !== "undefined") {
    cleanups.push(followId(kept, el));
  }
  return () => {
    for (let index = 0; index < cleanups.length; index++) {
      cleanups[index]();
    }
    if (kept.binding !== binding) {
      return;
    }
    part.el = kept.binding = void 0;
    if (kept.own !== void 0) {
      readIdLater(kept);
    }
  };
}
function checkShared(part, bound, el) {
  if (!part.key || !bound || bound === el) {
    return;
  }
  queueMicrotask(() => {
    if (part.el !== el || !bound.isConnected || !el.isConnected) {
      return;
    }
    const { parts, label } = ownerOf(part);
    for (const other of parts.values()) {
      if (other.el === bound) {
        return;
      }
    }
    warn(
      `two "${part.slot}" parts share the key "${part.key}". Give each an id or a unique value.`,
      {
        component: label,
        id: part.id
      }
    );
  });
}
var connect = (part, el) => definitionOf(part).connect?.(el) ?? (() => {
});
var references = [
  "aria-activedescendant",
  "aria-controls",
  "aria-describedby",
  "aria-details",
  "aria-errormessage",
  "aria-flowto",
  "aria-labelledby",
  "aria-owns",
  "for",
  "headers"
];
var madeId = (part) => definitionOf(part).attrs?.(
  part.store.get(),
  view(part, { ...part.props, id: void 0 })
).id;
function aliased(part, attrs2) {
  const { owner } = part;
  if (!owner.named?.size || !references.some((name) => attrs2[name])) {
    return attrs2;
  }
  const aliases = aliasesOf(owner, part.store);
  if (!aliases.size) {
    return attrs2;
  }
  const result = { ...attrs2 };
  for (const name of references) {
    const ids = result[name];
    if (ids) {
      result[name] = ids.split(" ").map((id) => aliases.get(id) ?? id).join(" ");
    }
  }
  return result;
}
function aliasesOf(owner, store) {
  const version = renders(store);
  if (owner.aliases?.version === version) {
    return owner.aliases.map;
  }
  const map = /* @__PURE__ */ new Map();
  for (const part of owner.named) {
    const made = madeId(part);
    if (made !== void 0 && made !== part.own) {
      map.set(made, part.own);
    }
  }
  owner.aliases = { version, map };
  return map;
}
function followId(part, el) {
  const id = idOf(el);
  if (part.own !== void 0 || id && id !== part.made) {
    readIdLater(part);
  }
  const existing = idParts.get(el);
  if (!existing) {
    idParts.set(el, part);
    watchIds().observe(el, idWatchOptions);
  } else if (existing instanceof Set) {
    existing.add(part);
  } else if (existing !== part) {
    idParts.set(el, /* @__PURE__ */ new Set([existing, part]));
  }
  idBound++;
  let active = true;
  return () => {
    if (!active) {
      return;
    }
    active = false;
    const current = idParts.get(el);
    if (current === part) {
      idParts.delete(el);
    } else if (current instanceof Set) {
      current.delete(part);
      if (!current.size) {
        idParts.delete(el);
      }
    }
    if (!--idBound && idWatcher) {
      idWatcher.disconnect();
      idWatcher = void 0;
    }
  };
}
var idWatchOptions = { attributeFilter: ["id"] };
var idParts = /* @__PURE__ */ new WeakMap();
var idWatcher;
var idBound = 0;
function watchIds() {
  if (!idWatcher) {
    idWatcher = new MutationObserver((records) => {
      for (const { target } of records) {
        const entry = idParts.get(target);
        if (entry instanceof Set) {
          for (const part of entry) {
            readIdLater(part);
          }
        } else if (entry) {
          readIdLater(entry);
        }
      }
    });
  }
  return idWatcher;
}
function readIdLater(part) {
  const { owner } = part;
  if (!owner.unread) {
    owner.unread = /* @__PURE__ */ new Set();
    afterBind(() => readIds(owner, part.store));
  }
  owner.unread.add(part);
}
function readIds(owner, store) {
  const parts = owner.unread;
  owner.unread = void 0;
  let renamed = owner.renamed === true;
  owner.renamed = void 0;
  for (const part of parts) {
    renamed = rename(part, part.el && idOf(part.el)) || renamed;
  }
  if (renamed) {
    touch(store);
  }
}
function idOf(el) {
  const id = el.id;
  return id && typeof id === "object" ? el.getAttribute("id") : id;
}
function rename(part, id) {
  const made = madeId(part);
  const own = id && id !== made ? id : void 0;
  if (own === part.own) {
    return false;
  }
  const { owner } = part;
  part.own = own;
  owner.named ??= /* @__PURE__ */ new Set();
  if (own === void 0) {
    owner.named.delete(part);
  } else {
    owner.named.add(part);
  }
  owner.aliases = void 0;
  return made !== void 0;
}
function ignoredKey(event) {
  return (event.type === "keydown" || event.type === "keyup") && (typeof event.key !== "string" || isComposing(event));
}

// ../../../js/node_modules/.pnpm/@ui-sdk+core@0.1.0-beta.25/node_modules/@ui-sdk/core/dist/foundation/motion/presence.js
var pendingResets = /* @__PURE__ */ new WeakMap();
var starting = /* @__PURE__ */ new Map();
var changes = [];
var watcher;
function animateIn(el, done) {
  pendingResets.get(el)?.();
  if (entering.delete(el)) {
    el.setAttribute("data-starting-style", "");
    queueStart(el);
  } else {
    const running = el.getAnimations?.({ subtree: true }).filter(isTransition);
    el.setAttribute("data-starting-style", "");
    if (running?.every((animation) => targetOf(animation) !== el)) {
      finishAll(
        el.getAnimations({ subtree: true }).filter(
          (animation) => isTransition(animation) && !running.some((moving) => continues(animation, moving))
        )
      );
    }
  }
  let stopWaiting;
  let timer;
  const frame = requestAnimationFrame(
    () => timer = setTimeout(() => {
      el.removeAttribute("data-starting-style");
      if (done) {
        stopWaiting = whenFinished(el, done);
      }
    })
  );
  return () => {
    starting.delete(el);
    cancelAnimationFrame(frame);
    clearTimeout(timer);
    stopWaiting?.();
    el.removeAttribute("data-starting-style");
  };
}
function queueStart(el) {
  const Observer = el.ownerDocument?.defaultView?.MutationObserver;
  if (!Observer) {
    return finishAll(startedIn(el, 0, /* @__PURE__ */ new Map()));
  }
  if (!starting.size) {
    queueMicrotask(jumpToStart);
  }
  watcher ??= new Observer((records) => changes.push(...records));
  record();
  watcher.observe(el, { attributes: true, childList: true, subtree: true });
  starting.set(el, changes.length);
}
function record() {
  changes.push(...watcher?.takeRecords() ?? []);
}
function changedAtNow() {
  record();
  const changedAt = /* @__PURE__ */ new Map();
  changes.forEach((change, index) => {
    const nodes = change.type === "attributes" ? [change.target] : change.addedNodes;
    nodes.forEach((node) => changedAt.set(node, index));
  });
  return changedAt;
}
function jumpToStart() {
  const changedAt = changedAtNow();
  watcher?.disconnect();
  watcher = void 0;
  const started = [...starting].map(
    ([el, since]) => startedIn(el, since, changedAt)
  );
  starting.clear();
  changes = [];
  started.forEach(finishAll);
}
function startedIn(el, since, changedAt) {
  return (el.getAnimations?.({ subtree: true }) ?? []).filter(
    (animation) => {
      let node = targetOf(animation);
      for (; node && node !== el; node = node.parentNode) {
        if ((changedAt.get(node) ?? -1) >= since) {
          return false;
        }
      }
      return isTransition(animation);
    }
  );
}
function finishAll(animations) {
  for (const animation of animations) {
    try {
      animation.finish();
    } catch {
    }
  }
}
function animateEntering(el, done) {
  entering.add(el);
  return animateIn(el, done);
}
var isTransition = (animation) => "transitionProperty" in animation;
var targetOf = (animation) => animation.effect?.target;
var continues = (animation, moving) => targetOf(animation) === targetOf(moving) && animation.transitionProperty === moving.transitionProperty;
function seconds(value) {
  return value.split(",").map((part) => {
    const number = parseFloat(part) || 0;
    return part.trim().endsWith("ms") ? number / 1e3 : number;
  });
}
function longest(el) {
  return Math.max(
    durationOf(getComputedStyle(el)),
    durationOf(getComputedStyle(el, "::backdrop"))
  );
}
function durationOf(style) {
  const pairs = (durations, delays, iterations = "1") => {
    const d = seconds(durations);
    const l = seconds(delays);
    const n = iterations.split(",").map((part) => part.trim() === "infinite" ? 1 : parseFloat(part) || 1);
    return d.map(
      (duration, index) => (duration * (n[index % n.length] ?? 1) + (l[index % l.length] ?? 0)) * 1e3
    );
  };
  return Math.max(
    0,
    ...pairs(style.transitionDuration, style.transitionDelay),
    ...pairs(
      style.animationDuration,
      style.animationDelay,
      style.animationIterationCount
    )
  );
}
function remaining(animations) {
  let longestLeft = 0;
  for (const animation of animations) {
    const timing = animation.effect?.getComputedTiming();
    const end = Number(timing?.endTime);
    if (!timing || !Number.isFinite(end)) {
      continue;
    }
    const left = end - (Number(timing.localTime) || 0);
    longestLeft = Math.max(longestLeft, left + (isHeld(animation) ? held2 : 0));
  }
  return longestLeft;
}
var held2 = 1e3;
var isHeld = (animation) => animation.playState === "paused" && animation.startTime === null && !Number(animation.currentTime);
var onClock = (animation) => !animation.timeline || !("source" in animation.timeline);
var pausedBefore = (animation) => animation.playState === "paused" || animation.pending && Number(animation.currentTime) > 0;
var startsNow = (animation) => onClock(animation) && !pausedBefore(animation) && (animation.pending || typeof animation.startTime !== "number" || animation.startTime >= Number(animation.timeline?.currentTime ?? Infinity));
function whenFinished(el, done, holds = onClock) {
  let finished = false;
  const animations = el.getAnimations?.({ subtree: true }).filter(holds) ?? [];
  const finish = () => {
    if (finished) {
      return;
    }
    finished = true;
    clearTimeout(timer);
    done();
  };
  const timer = animations.length ? setTimeout(finish, Math.max(longest(el), remaining(animations)) + 50) : void 0;
  if (!animations.length) {
    if (dev) {
      measured(finish);
    } else {
      finish();
    }
  } else {
    Promise.allSettled(animations.map((animation) => animation.finished)).then(
      finish
    );
  }
  return () => {
    finished = true;
    clearTimeout(timer);
  };
}
function writeOpen(el, open) {
  el.toggleAttribute("data-open", open);
  el.toggleAttribute("data-closed", !open);
}
function animateOutTogether(els, done) {
  let left = els.length;
  let animated = false;
  const settles = [];
  const stops = els.map(
    (el) => exit(el, (settle, moved) => {
      settles.push(settle);
      animated ||= moved;
      if (--left > 0) {
        return;
      }
      settles.forEach((settle2) => settle2(animated));
      done();
    })
  );
  return () => stops.forEach((stop) => stop());
}
var exitAttrs = (exiting) => ({
  "data-ending-style": exiting ? "" : void 0
});
function exit(el, finished) {
  pendingResets.get(el)?.();
  const since = starting.get(el);
  if (since !== void 0) {
    starting.delete(el);
    finishAll(startedIn(el, since, changedAtNow()));
  }
  el.removeAttribute("data-starting-style");
  el.setAttribute("data-ending-style", "");
  const wasInert = el.hasAttribute("inert");
  if (!wasInert) {
    el.setAttribute("inert", "");
  }
  const Observer = el.ownerDocument?.defaultView?.MutationObserver;
  let written = false;
  const owner = Observer && new Observer(() => written = true);
  owner?.observe(el, { attributeFilter: ["inert"] });
  let frame = 0;
  const reset = () => {
    cancelAnimationFrame(frame);
    pendingResets.delete(el);
    el.removeAttribute("data-ending-style");
    written ||= !!owner?.takeRecords().length;
    owner?.disconnect();
    if (!written) {
      el.toggleAttribute("inert", wasInert);
    }
  };
  const settle = (animated) => {
    if (!animated) {
      return reset();
    }
    pendingResets.set(el, reset);
    frame = requestAnimationFrame(() => {
      frame = requestAnimationFrame(reset);
    });
  };
  let isAnimating = false;
  const stop = whenFinished(el, () => finished(settle, isAnimating), startsNow);
  isAnimating = true;
  return () => {
    stop();
    reset();
  };
}

export {
  dev,
  emit,
  warn,
  warnMissing,
  exposeShortcuts,
  checkRoles,
  expectControlled,
  forgetControlled,
  heardControlled,
  isMeasuring,
  checkEvent,
  checkPrevented,
  checkControlled,
  trusted,
  isDismissal,
  resolveSource,
  withSource,
  createDetails,
  afterBind,
  sameValue,
  sameSlotState,
  createStore,
  heldState,
  renders,
  standFor,
  selects,
  AsleepPart,
  isAsleep,
  provisional,
  ordered,
  enlist,
  attrs,
  authorOwned,
  yieldToAuthor,
  madeLabel,
  present,
  conditional,
  liveAttrs,
  selectedKeys,
  subscribe,
  firstAsleep,
  propsRendered,
  awake,
  onProps,
  bind,
  connect,
  references,
  animateIn,
  animateEntering,
  writeOpen,
  animateOutTogether,
  exitAttrs
};
