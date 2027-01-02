// What the browser changed on an element and an answer must not undo. A patch
// writes it into the server's copy of the element before the two are compared.
const kept = new WeakMap();

const of = (el) => {
  if (!kept.has(el))
    kept.set(el, {
      ignored: [], // names of attributes that are the browser's, "data-*" too
      attributes: new Map(), // name -> value, or null for a removed one
      classes: new Map(), // name -> whether it is on
      display: null,
    });
  return kept.get(el);
};

export const ignoreAttributes = (el, names) => {
  of(el).ignored = [names].flat();
};

export const setAttribute = (el, name, value) => {
  of(el).attributes.set(name, value);
  if (value === null) el.removeAttribute(name);
  else el.setAttribute(name, value);
};

export const setClass = (el, name, on) => {
  of(el).classes.set(name, on);
  el.classList.toggle(name, on);
};

export const setDisplay = (el, value) => {
  of(el).display = value;
  el.style.display = value;
};

const matches = (name, patterns) =>
  patterns.some((pattern) =>
    pattern.includes("*")
      ? name.startsWith(pattern.split("*")[0]) &&
        name.endsWith(pattern.split("*")[1])
      : name === pattern,
  );

export function keep(from, to) {
  const own = kept.get(from);
  if (!own) return;
  if (own.ignored.length) {
    for (const { name } of [...to.attributes])
      if (!from.hasAttribute(name) && matches(name, own.ignored))
        to.removeAttribute(name);
    for (const { name, value } of from.attributes)
      if (matches(name, own.ignored)) to.setAttribute(name, value);
  }
  for (const [name, value] of own.attributes)
    if (value === null) to.removeAttribute(name);
    else to.setAttribute(name, value);
  for (const [name, on] of own.classes) to.classList.toggle(name, on);
  if (own.display !== null) to.style.display = own.display;
}
