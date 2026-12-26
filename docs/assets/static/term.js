// Erlang's terms in the browser, for the code that MojaUIDocs.Static.Compiler writes.
// See the moduledoc there for what each kind of term is.

export class Atom {
  constructor(name) { this.name = name }
  toString() { return this.name }
}
const atoms = new Map()
export const A = (name) => {
  if (name === "true") return true
  if (name === "false") return false
  let atom = atoms.get(name)
  if (!atom) atoms.set(name, (atom = new Atom(name)))
  return atom
}
export const isAtom = (x) => x instanceof Atom || typeof x === "boolean"
export const atomName = (x) => (typeof x === "boolean" ? String(x) : x.name)

export class Cons {
  constructor(h, t) { this.h = h; this.t = t }
}
export const NIL = new (class Nil {})()
export const L = (x) => x instanceof Cons || x === NIL
// A list of an array, with another end than the empty list if there is one.
export const T = (items, end = NIL) => {
  for (let i = items.length - 1; i >= 0; i--) end = new Cons(items[i], end)
  return end
}
export const arr = (list) => {
  const out = []
  for (; list instanceof Cons; list = list.t) out.push(list.h)
  if (list !== NIL) throw err("badarg")
  return out
}
export const hd = (x) => { if (x instanceof Cons) return x.h; throw err("badarg") }
export const tl = (x) => { if (x instanceof Cons) return x.t; throw err("badarg") }
export const elem = (n, t) => { if (Array.isArray(t) && n >= 1 && n <= t.length) return t[n - 1]; throw err("badarg") }

export class Flt {
  constructor(v) { this.v = v }
}
export class Pid {
  static n = 100
  constructor() { this.id = Pid.n++ }
}
export class Ref {
  static n = 1000
  constructor() { this.id = Ref.n++ }
}
export const isPid = (x) => x instanceof Pid
export const isRef = (x) => x instanceof Ref
export const isInt = (x) => typeof x === "number" || typeof x === "bigint"
export const isNum = (x) => isInt(x) || x instanceof Flt
export const isMap = (x) => x instanceof EMap
export const isBits = (x) => typeof x === "string" || x instanceof Bits
export const isBin = (x) => typeof x === "string"
export const S = (x) => { if (typeof x === "string") return x; throw err("badarg") }
export const bool = (x) => { if (typeof x === "boolean") return x; throw err("badarg") }
export const not = (x) => !bool(x)

// --- numbers -------------------------------------------------------------------------------

export const big = (n) => {
  const small = Number(n)
  return Number.isSafeInteger(small) ? small : n
}
export const num = (x) => {
  if (typeof x === "number") return x
  if (x instanceof Flt) return x.v
  if (typeof x === "bigint") return Number(x)
  throw err("badarith")
}
export const flt = (v) => {
  if (!Number.isFinite(v)) throw err("badarith")
  return new Flt(v)
}
const slow = (a, b, f, g) => {
  if (!isNum(a) || !isNum(b)) throw err("badarith")
  return a instanceof Flt || b instanceof Flt ? flt(f(num(a), num(b))) : big(g(BigInt(a), BigInt(b)))
}
export const add = (a, b) => {
  if (typeof a === "number" && typeof b === "number") {
    const r = a + b
    if (Number.isSafeInteger(r)) return r
  }
  return slow(a, b, (x, y) => x + y, (x, y) => x + y)
}
export const sub = (a, b) => {
  if (typeof a === "number" && typeof b === "number") {
    const r = a - b
    if (Number.isSafeInteger(r)) return r
  }
  return slow(a, b, (x, y) => x - y, (x, y) => x - y)
}
export const mul = (a, b) => {
  if (typeof a === "number" && typeof b === "number") {
    const r = a * b
    if (Number.isSafeInteger(r)) return r + 0
  }
  return slow(a, b, (x, y) => x * y, (x, y) => x * y)
}
export const neg = (a) => (a instanceof Flt ? new Flt(-a.v) : sub(0, a))

// --- maps ----------------------------------------------------------------------------------

// What stands for a key in a JavaScript Map. Bytes are never above 255, so a text that
// starts higher is no binary.
const complex = new Map()
const id = (x) => {
  if (typeof x === "string") return JSON.stringify(x)
  if (typeof x === "number" || typeof x === "bigint" || typeof x === "boolean") return String(x)
  if (x instanceof Atom) return ":" + JSON.stringify(x.name)
  if (x instanceof Flt) return "f" + x.v
  if (x === NIL) return "[]"
  if (x instanceof Cons) {
    let out = "["
    for (; x instanceof Cons; x = x.t) out += id(x.h) + ","
    return out + (x === NIL ? "]" : "|" + id(x) + "]")
  }
  if (Array.isArray(x)) return "{" + x.map(id).join() + "}"
  if (x instanceof EMap) return "%{" + entries(x).map(([k, v]) => id(k) + "=>" + id(v)).join() + "}"
  if (x instanceof Pid) return "p" + x.id
  if (x instanceof Ref) return "r" + x.id
  if (typeof x === "function") return "&" + (x.uid ??= ++funs)
  throw new Error("no key: " + x)
}
let funs = 0
const rep = (k) => {
  if (k instanceof Flt || k instanceof Cons || Array.isArray(k) || k instanceof EMap) {
    const key = "\u0100" + id(k)
    if (!complex.has(key)) complex.set(key, k)
    return key
  }
  return k
}
const real = (key) => (typeof key === "string" && key.charCodeAt(0) === 256 ? complex.get(key) : key)

// A map never changes. A small one is copied for each change. Of a large one only the newest
// holds the entries, and the older ones know what to undo (Baker's trick).
export class EMap {
  constructor(d) { this.d = d; this.next = null; this.undo = null; this.sorted = null }
}
const data = (m) => {
  if (m.d) return m.d
  const chain = []
  let at = m
  while (!at.d) { chain.push(at); at = at.next }
  const d = at.d
  let newer = at
  for (let i = chain.length - 1; i >= 0; i--) {
    const older = chain[i]
    const [key, had, value] = older.undo
    newer.undo = [key, d.has(key), d.get(key)]
    newer.next = older
    newer.d = null
    if (had) d.set(key, value)
    else d.delete(key)
    older.d = d
    older.next = older.undo = null
    newer = older
  }
  return d
}
const change = (m, key, has, value) => {
  const d = data(m)
  if (d.size <= 24) {
    const copy = new Map(d)
    if (has) copy.set(key, value)
    else copy.delete(key)
    return new EMap(copy)
  }
  const out = new EMap(d)
  m.undo = [key, d.has(key), d.get(key)]
  m.next = out
  m.d = null
  if (has) d.set(key, value)
  else d.delete(key)
  return out
}
export const mnew = (flat) => {
  const d = new Map()
  for (let i = 0; i < flat.length; i += 2) d.set(rep(flat[i]), flat[i + 1])
  return new EMap(d)
}
export const mget = (m, k) => data(m).get(rep(k))
export const mhas = (m, k) => data(m).has(rep(k))
export const msize = (m) => data(m).size
export const mput = (m, k, v) => {
  if (!(m instanceof EMap)) throw err([A("badmap"), m])
  const key = rep(k)
  return data(m).get(key) === v ? m : change(m, key, true, v)
}
export const mupd = (m, k, v) => {
  if (!(m instanceof EMap)) throw err([A("badmap"), m])
  if (!mhas(m, k)) throw err([A("badkey"), k])
  return mput(m, k, v)
}
export const mdel = (m, k) => (mhas(m, k) ? change(m, rep(k), false) : m)
// The entries in the order of a small map in Erlang. A large one has no order to rely on.
export const entries = (m) => {
  if (!m.sorted) {
    m.sorted = Array.from(data(m), ([k, v]) => [real(k), v])
    m.sorted.sort((a, b) => cmp(a[0], b[0], true))
  }
  return m.sorted
}

// --- equality and order --------------------------------------------------------------------

export const eq = (a, b) => {
  if (a === b) return true
  if (typeof a !== "object" || typeof b !== "object") return false
  if (a instanceof Bits) return b instanceof Bits && a.size === b.size && a.s === b.s
  if (a instanceof Cons) {
    while (a instanceof Cons && b instanceof Cons) {
      if (a === b) return true
      if (!eq(a.h, b.h)) return false
      a = a.t
      b = b.t
    }
    return a instanceof Cons || b instanceof Cons ? false : eq(a, b)
  }
  if (Array.isArray(a)) {
    if (!Array.isArray(b) || a.length !== b.length) return false
    for (let i = 0; i < a.length; i++) if (!eq(a[i], b[i])) return false
    return true
  }
  if (a instanceof EMap) {
    if (!(b instanceof EMap) || msize(a) !== msize(b)) return false
    for (const [k, v] of entries(a)) {
      const other = mget(b, k)
      if (other === undefined || !eq(v, other)) return false
    }
    return true
  }
  return a instanceof Flt && b instanceof Flt && Object.is(a.v, b.v)
}
export const eqn = (a, b) => a === b || cmp(a, b) === 0

const rank = (x) => {
  if (isNum(x)) return 0
  if (isAtom(x)) return 1
  if (x instanceof Ref) return 2
  if (typeof x === "function") return 3
  if (x instanceof Pid) return 5
  if (Array.isArray(x)) return 6
  if (x instanceof EMap) return 7
  if (x === NIL) return 8
  if (x instanceof Cons) return 9
  return 10
}
const order = (a, b) => (a < b ? -1 : a > b ? 1 : 0)
// Erlang's order of all terms. `exact`: 1 comes before 1.0, as for the keys of a map.
export const cmp = (a, b, exact = false) => {
  if (a === b) return 0
  if (typeof a === "number" && typeof b === "number") return a < b ? -1 : 1
  if (typeof a === "string" && typeof b === "string") return a < b ? -1 : 1
  const ra = rank(a), rb = rank(b)
  if (ra !== rb) return ra < rb ? -1 : 1
  switch (ra) {
    case 0: {
      if (exact && a instanceof Flt !== b instanceof Flt) return a instanceof Flt ? 1 : -1
      return order(a instanceof Flt ? a.v : a, b instanceof Flt ? b.v : b)
    }
    case 1: return order(atomName(a), atomName(b))
    case 2: case 5: return order(a.id, b.id)
    case 3: return order((a.uid ??= ++funs), (b.uid ??= ++funs))
    case 6: {
      if (a.length !== b.length) return a.length < b.length ? -1 : 1
      for (let i = 0; i < a.length; i++) {
        const c = cmp(a[i], b[i], exact)
        if (c) return c
      }
      return 0
    }
    case 7: {
      const d = msize(a) - msize(b)
      if (d) return d < 0 ? -1 : 1
      const ea = entries(a), eb = entries(b)
      for (let i = 0; i < ea.length; i++) {
        const c = cmp(ea[i][0], eb[i][0], true)
        if (c) return c
      }
      for (let i = 0; i < ea.length; i++) {
        const c = cmp(ea[i][1], eb[i][1], exact)
        if (c) return c
      }
      return 0
    }
    case 9: {
      while (a instanceof Cons && b instanceof Cons) {
        const c = cmp(a.h, b.h, exact)
        if (c) return c
        a = a.t
        b = b.t
      }
      return cmp(a, b, exact)
    }
    default: return 0
  }
}

// --- errors --------------------------------------------------------------------------------

export class Thrown extends Error {
  constructor(kind, reason) {
    super()
    this.kind = kind
    this.reason = reason
  }
  get message() { return `${atomName(this.kind)}: ${show(this.reason)}` }
}
const ERROR = A("error"), THROW = A("throw"), EXIT = A("exit")
// `err("badarg")` or `err(term)`: an error to throw.
export const err = (reason) => new Thrown(ERROR, typeof reason === "string" ? A(reason) : reason)
err.of = (kind, reason) => new Thrown(kind, reason)
const thrown = (e) => {
  if (e instanceof Thrown) return e
  // A fault of the runtime itself, such as a function that is not there.
  const out = new Thrown(ERROR, [A("javascript"), utf8.from(String(e?.stack ?? e))])
  out.cause = e
  return out
}
// The error that a handler looks at. One that it raises in its place remembers the first.
let handled = null
err.parts = (e) => { const t = thrown(e); return [t.kind, t.reason, t] }
err.seen = (t) => { handled = t }
err.again = (kind, reason) => {
  const e = err.of(kind, reason)
  e.first = handled?.first ?? handled
  return e
}
err.first = (e) => e.first?.cause ?? e.first ?? e.cause ?? e
err.caught = (e) => {
  const t = thrown(e)
  if (t.kind === THROW) return t.reason
  return [A("EXIT"), t.kind === EXIT ? t.reason : [t.reason, NIL]]
}
// match_fail: the reason is a tuple such as {case_clause, value}.
export const fail = (reason) => {
  if (Array.isArray(reason) && atomName(reason[0]) === "function_clause") return err("function_clause")
  return err(reason)
}
export const raise = (trace, reason) =>
  trace instanceof Thrown ? (trace.reason === reason ? trace : err.again(trace.kind, reason)) : err(reason)
export const guard = (test) => { try { return test() } catch (e) { if (e instanceof Thrown) return false; throw e } }

// A term as a developer reads it, for messages.
export const show = (x, depth = 0) => {
  if (depth > 6) return "…"
  const more = (y) => show(y, depth + 1)
  if (typeof x === "string") return JSON.stringify(utf8.to(x))
  if (isAtom(x)) return ":" + atomName(x)
  if (x instanceof Flt) return String(x.v)
  if (x === NIL) return "[]"
  if (x instanceof Cons) {
    const out = []
    for (; x instanceof Cons && out.length < 30; x = x.t) out.push(more(x.h))
    return "[" + out.join(", ") + (x === NIL ? "]" : " | " + more(x) + "]")
  }
  if (Array.isArray(x)) return "{" + x.map(more).join(", ") + "}"
  if (x instanceof EMap) return "%{" + entries(x).slice(0, 30).map(([k, v]) => more(k) + " => " + more(v)).join(", ") + "}"
  if (typeof x === "function") return "#Function"
  if (x instanceof Pid) return `#PID<0.${x.id}.0>`
  if (x instanceof Ref) return `#Reference<${x.id}>`
  return String(x)
}

// --- text ----------------------------------------------------------------------------------

const encoder = new TextEncoder(), decoder = new TextDecoder("utf-8", { ignoreBOM: true })
const ascii = /^[\x00-\x7f]*$/
export const bytes = (s) => Uint8Array.from(s, (c) => c.charCodeAt(0))
export const unbytes = (b) => {
  let out = ""
  for (let i = 0; i < b.length; i += 8192) out += String.fromCharCode.apply(null, b.subarray(i, i + 8192))
  return out
}
export const utf8 = {
  // JavaScript's text from bytes, and bytes from JavaScript's text.
  to: (s) => (ascii.test(s) ? s : decoder.decode(bytes(s))),
  from: (s) => (ascii.test(s) ? s : unbytes(encoder.encode(s))),
  enc: (code) => {
    if (typeof code !== "number" || code < 0 || code > 0x10ffff || (code >= 0xd800 && code < 0xe000)) throw err("badarg")
    if (code < 0x80) return String.fromCharCode(code)
    if (code < 0x800) return String.fromCharCode(0xc0 | (code >> 6), 0x80 | (code & 63))
    if (code < 0x10000) return String.fromCharCode(0xe0 | (code >> 12), 0x80 | ((code >> 6) & 63), 0x80 | (code & 63))
    return String.fromCharCode(0xf0 | (code >> 18), 0x80 | ((code >> 12) & 63), 0x80 | ((code >> 6) & 63), 0x80 | (code & 63))
  },
  // The character at a place, with its length in bytes, or null.
  at: (s, i) => {
    if (i >= s.length) return null
    const a = s.charCodeAt(i)
    if (a < 0x80) return [a, 1]
    const n = a >= 0xf0 && a < 0xf8 ? 4 : a >= 0xe0 && a < 0xf0 ? 3 : a >= 0xc2 && a < 0xe0 ? 2 : 0
    if (!n || i + n > s.length) return null
    let code = a & (0xff >> (n + 1))
    for (let k = 1; k < n; k++) {
      const c = s.charCodeAt(i + k)
      if ((c & 0xc0) !== 0x80) return null
      code = (code << 6) | (c & 63)
    }
    if ((n === 3 && code < 0x800) || (n === 4 && (code < 0x10000 || code > 0x10ffff)) || (code >= 0xd800 && code < 0xe000)) return null
    return [code, n]
  },
  valid: (s) => {
    if (ascii.test(s)) return true
    for (let i = 0; i < s.length; ) {
      const c = utf8.at(s, i)
      if (!c) return false
      i += c[1]
    }
    return true
  },
  utf16: (code) => {
    const text = String.fromCodePoint(code)
    let out = ""
    for (let i = 0; i < text.length; i++) out += String.fromCharCode(text.charCodeAt(i) >> 8, text.charCodeAt(i) & 255)
    return out
  },
}

// --- bits ----------------------------------------------------------------------------------

// Bits that are no whole number of bytes: the bytes, the last one filled with zeros, and how
// many bits count. Every other binary is a string.
export class Bits {
  constructor(s, size) { this.s = s; this.size = size }
}
const cut = (s, p, size) => {
  if (p % 8 === 0 && size % 8 === 0) return s.substr(p / 8, size / 8)
  return bin([["integer", big(readBits(s, p, size)), size, 1, false]])
}
export const bsize = (n, unit) => (typeof n === "number" ? n * unit : -1)
export const u8at = (s, p) => {
  if (p % 8 === 0) return s.charCodeAt(p >> 3)
  return Number(readBits(s, p, 8))
}
const readBits = (s, p, n) => {
  let out = 0n
  for (let left = n; left > 0; ) {
    const byte = s.charCodeAt(Math.floor(p / 8)), at = p % 8
    const take = Math.min(8 - at, left)
    out = (out << BigInt(take)) | BigInt((byte >> (8 - at - take)) & ((1 << take) - 1))
    p += take
    left -= take
  }
  return out
}
export const tail = (s, p, size = s.length * 8) => (size % 8 === 0 && p % 8 === 0 ? (p === 0 ? s : s.slice(p >> 3)) : cut(s, p, size - p))
const swap = (n, size) => {
  let out = 0n
  for (let i = 0; i < size; i += 8) { out = (out << 8n) | (n & 255n); n >>= 8n }
  return out
}
export const bits = {
  integer: (s, p, size, little, signed) => {
    let n = readBits(s, p, size)
    if (little) n = swap(n, size)
    if (signed && size && n >> BigInt(size - 1)) n -= 1n << BigInt(size)
    return big(n)
  },
  float: (s, p, size, little) => {
    let n = readBits(s, p, size)
    if (little) n = swap(n, size)
    const view = new DataView(new ArrayBuffer(8))
    if (size === 64) view.setBigUint64(0, n)
    else view.setUint32(0, Number(n))
    const v = size === 64 ? view.getFloat64(0) : view.getFloat32(0)
    return Number.isFinite(v) ? new Flt(v) : undefined
  },
  binary: cut,
  // What a pattern of bits looks into, or null when the value has none.
  of: (x) => (typeof x === "string" ? new Bits(x, x.length * 8) : x instanceof Bits ? x : null),
}
// A binary from parts of any length in bits: ["integer", value, size, unit, little].
export const bin = (parts) => {
  let out = "", acc = 0n, n = 0
  const push = (value, size) => {
    acc = (acc << BigInt(size)) | value
    n += size
    while (n >= 8) {
      out += String.fromCharCode(Number((acc >> BigInt(n - 8)) & 255n))
      n -= 8
      acc &= (1n << BigInt(n)) - 1n
    }
  }
  for (const [type, value, count, unit, little] of parts) {
    if (type === "bits" || value instanceof Bits) {
      const all = bits.of(value)
      if (!all || (count !== null && count * unit > all.size)) throw err("badarg")
      const size = count === null ? all.size : count * unit
      if (n === 0 && size % 8 === 0) out += all.s.slice(0, size / 8)
      else push(readBits(all.s, 0, size), size)
    } else if (type === "binary") {
      const part = unit ? S(value).slice(0, (count * unit) >> 3) : S(value)
      if (unit && part.length * 8 !== count * unit) throw err("badarg")
      if (n === 0) out += part
      else for (let i = 0; i < part.length; i++) push(BigInt(part.charCodeAt(i)), 8)
    } else {
      const size = count * unit
      let v
      if (type === "float") {
        const view = new DataView(new ArrayBuffer(8))
        if (size === 64) { view.setFloat64(0, num(value)); v = view.getBigUint64(0) }
        else { view.setFloat32(0, num(value)); v = BigInt(view.getUint32(0)) }
      } else {
        if (!isInt(value)) throw err("badarg")
        v = BigInt.asUintN(size, BigInt(value))
      }
      push(little ? swap(v, size) : v, size)
    }
  }
  if (!n) return out
  const size = out.length * 8 + n
  push(0n, 8 - n)
  return new Bits(out, size)
}
