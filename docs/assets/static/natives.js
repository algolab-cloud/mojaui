// The functions of Erlang and Elixir that the browser does by itself: what belongs to the
// machine (numbers, bytes, time) and what it does better (regular expressions, Unicode, JSON).
// The compiler reads the names here (`native("module", {"name/arity": …`), one on a line, and
// leaves those functions out of what it writes. Everything else is compiled.

import {
  A, Atom, atomName, Cons, NIL, T, L, arr, hd, tl, elem, Flt, Pid, Ref, EMap, isInt, isNum, isAtom, S, bool, big, num, flt,
  add, sub, neg, mnew, mget, mhas, msize, mput, mupd, mdel, entries, eq, eqn, cmp, err, utf8, Bits, isBits, bytes, unbytes, show, bin,
} from "./term.js"
import { $, native, call } from "./runtime.js"

const OK = A("ok"), ERROR = A("error"), nil = A("nil"), UNDEF = A("undefined")
const int = (x) => { if (isInt(x)) return x; throw err("badarg") }
const js = (x) => Number(x)
const bigOp = (f) => (a, b) => {
  if (!isInt(a) || !isInt(b)) throw err("badarith")
  return big(f(BigInt(a), BigInt(b)))
}
const inInt32 = (a, b) => (a | 0) === a && (b | 0) === b
const wide = (small, large) => { const f = bigOp(large); return (a, b) => (inInt32(a, b) ? small(a, b) : f(a, b)) }

// Bytes of nested lists of bytes and binaries.
export const flat = (x) => {
  if (typeof x === "string") return x
  if (!L(x)) throw err("badarg")
  // A stack of its own: code that adds to the end of a list nests as deep as the list is long.
  const out = [], rest = []
  for (;;) {
    while (x instanceof Cons) {
      const h = x.h
      if (typeof h === "string") out.push(h)
      else if (typeof h === "number" && h >= 0 && h < 256) out.push(String.fromCharCode(h))
      else if (L(h)) { rest.push(x.t); x = h; continue }
      else throw err("badarg")
      x = x.t
    }
    if (typeof x === "string") out.push(x)
    else if (x !== NIL) throw err("badarg")
    if (!rest.length) break
    x = rest.pop()
  }
  return out.join("")
}
const chars = (text) => T(Array.from(text, (c) => c.codePointAt(0)))
const text = (list) => arr(list).map((c) => String.fromCodePoint(c)).join("")

const parseInteger = (s, base = 10) => {
  const digits = "0123456789abcdefghijklmnopqrstuvwxyz".slice(0, base)
  if (!new RegExp(`^[+-]?[${digits}]+$`, "i").test(s)) throw err("badarg")
  const minus = s[0] === "-", body = s.replace(/^[+-]/, "")
  if (base === 10) return big((minus ? -1n : 1n) * BigInt(body))
  let n = 0n
  for (const c of body.toLowerCase()) n = n * BigInt(base) + BigInt(digits.indexOf(c))
  return big(minus ? -n : n)
}
const parseFloat_ = (s) => {
  if (!/^[+-]?\d+\.\d+(e[+-]?\d+)?$/i.test(s)) throw err("badarg")
  const v = Number(s)
  if (!Number.isFinite(v)) throw err("badarg")
  return new Flt(v)
}

// The shortest text that reads as the same number, written as Erlang does.
export const shortFloat = (v) => {
  if (v === 0) return Object.is(v, -0) ? "-0.0" : "0.0"
  const [, minus, a, b = "", e] = /^(-?)(\d)(?:\.(\d+))?e([+-]\d+)$/.exec(v.toExponential())
  const digits = a + b, exp = Number(e) + 1, n = digits.length
  const sci = () => `${a}.${b || "0"}e${exp - 1}`
  let out
  if (Math.abs(v) >= 2 ** 53) out = sci()
  else if (exp > 0 && exp < n) out = digits.slice(0, exp) + "." + digits.slice(exp)
  else if (exp >= n) {
    const plain = digits + "0".repeat(exp - n) + ".0"
    out = plain.length <= sci().length ? plain : sci()
  } else {
    const plain = "0." + "0".repeat(-exp) + digits
    out = plain.length <= sci().length ? plain : sci()
  }
  return minus + out
}
const floatText = (f, opts) => {
  if (!(f instanceof Flt)) throw err("badarg")
  let decimals = null, compact = false, sci = 20, short = false
  for (const o of arr(opts)) {
    if (o === A("compact")) compact = true
    else if (o === A("short")) short = true
    else if (Array.isArray(o) && o[0] === A("decimals")) decimals = o[1]
    else if (Array.isArray(o) && o[0] === A("scientific")) sci = o[1]
  }
  if (short) return shortFloat(f.v)
  if (decimals === null) return f.v.toExponential(sci).replace(/e([+-])(\d)$/, "e$10$2")
  let out = exact(f.v, decimals)
  if (compact && out.includes(".")) out = out.replace(/(\.\d+?)0+$/, "$1")
  return out
}
// toFixed for more places and larger numbers than JavaScript has it for.
const exact = (v, places) => (Math.abs(v) < 1e21 && places <= 100 ? v.toFixed(places) : BigInt(v) + (places ? "." + "0".repeat(places) : ""))
.replace(/^-(0(\.0*)?)$/, "-$1")

// --- phash2: Bob Jenkins' hash as Erlang uses it, so that a hash is the same on both sides ---

const HCONST = 0x9e3779b9
const mix = (a, b, c) => {
  a = (a - b - c) ^ (c >>> 13); b = (b - c - a) ^ (a << 8); c = (c - a - b) ^ (b >>> 13)
  a = (a - b - c) ^ (c >>> 12); b = (b - c - a) ^ (a << 16); c = (c - a - b) ^ (b >>> 5)
  a = (a - b - c) ^ (c >>> 3); b = (b - c - a) ^ (a << 10); c = (c - a - b) ^ (b >>> 15)
  return [a >>> 0, b >>> 0, c >>> 0]
}
const blockHash = (s, init) => {
  let a = HCONST, b = HCONST, c = init >>> 0, i = 0, n = s.length
  const k = (j) => (i + j < s.length ? s.charCodeAt(i + j) : 0)
  const word = (j) => (k(j) + (k(j + 1) << 8) + (k(j + 2) << 16) + k(j + 3) * 16777216) >>> 0
  for (; n >= 12; n -= 12, i += 12) [a, b, c] = mix((a + word(0)) >>> 0, (b + word(4)) >>> 0, (c + word(8)) >>> 0)
  c = (c + s.length + ((k(8) << 8) + (k(9) << 16) + k(10) * 16777216)) >>> 0
  return mix((a + word(0)) >>> 0, (b + word(4)) >>> 0, c)[2]
}
const times = (n) => Math.imul(n, HCONST) >>> 0
const hashTwo = (low, high, constant, h) => mix((constant + low) >>> 0, (constant + high) >>> 0, h)[2]
const hashBig = (n, h) => {
  const constant = times(n < 0n ? 10 : 11)
  let rest = n < 0n ? -n : n
  do {
    h = hashTwo(Number(rest & 0xffffffffn), Number((rest >> 32n) & 0xffffffffn), constant, h)
    rest >>= 64n
  } while (rest > 0n)
  return h
}
const hashOf = (value, constant, h) => mix((constant + value) >>> 0, constant, h)[2]
const hash2 = (x, h = 0) => {
  if (typeof x === "string") return x === "" ? (times(13) + h) >>> 0 : blockHash(x, times(13) + h)
  if (typeof x === "number" && x < 2 ** 27 && x >= -(2 ** 27)) return hashOf(x, HCONST, x < 0 ? hashOf(-x, HCONST, h) : h)
  if (x === NIL) return h === 0 ? 3468870702 : hashOf(NIL_DEF, times(2), h)
  if (isAtom(x)) {
    let a = 0
    for (const c of [...atomName(x)].flatMap((char) => (char.codePointAt(0) < 256 ? char.codePointAt(0) : [...bytes(utf8.from(char))]))) {
      a = ((a << 4) + c) >>> 0
      const g = a & 0xf0000000
      if (g) a = (a ^ (g >>> 24) ^ g) >>> 0
    }
    return h === 0 ? a : hashOf(a, times(3), h)
  }
  if (Array.isArray(x)) return x.reduce((h, y) => hash2(y, h), hashOf(x.length, times(9), h))
  if (x instanceof Cons) {
    let n = 0, some = 0
    for (; x instanceof Cons && Number.isInteger(x.h) && x.h >= 0 && x.h < 256; x = x.t) {
      some = ((some << 8) + x.h) >>> 0
      if (++n === 4) { h = hashOf(some, times(4), h); n = some = 0 }
    }
    if (n) h = hashOf(some, times(4), h)
    return x instanceof Cons ? hash2(x.t, hash2(x.h, h)) : hash2(x, h)
  }
  if (x instanceof EMap) {
    // The pairs are hashed one by one and joined with xor, so their order does not matter.
    let pairs = 0
    for (const [k, v] of entries(x)) pairs = (pairs ^ hash2(v, hash2(k, 0))) >>> 0
    h = hashOf(msize(x), times(16), h)
    return msize(x) === 0 ? h : hashOf(pairs, times(19), h)
  }
  if (isInt(x)) return hashBig(BigInt(x), h)
  if (x instanceof Flt) {
    const words = new Uint32Array(new Float64Array([x.v === 0 ? 0 : x.v]).buffer)
    return hashTwo(words[1], words[0], times(12), h)
  }
  if (x instanceof Pid) return hashOf(x.id, times(5), h)
  throw err([A("unsupported"), utf8.from("a hash of " + show(x))])
}
const NIL_DEF = 2

const units = { second: 1n, millisecond: 1000n, microsecond: 1000000n, nanosecond: 1000000000n, native: 1000000000n }
const perSecond = (u) => (isInt(u) ? BigInt(u) : units[atomName(u)])
const time = (ms, unit) => big((BigInt(Math.round(ms * 1000)) * perSecond(unit)) / 1000000n)
const now = (unit = A("native")) => time(Date.now(), unit)
const clock = (unit = A("native")) => time(performance.now(), unit)
let unique = 0

const tupleTime = (d, get = "") => [
  [d[`get${get}FullYear`](), d[`get${get}Month`]() + 1, d[`get${get}Date`]()],
  [d[`get${get}Hours`](), d[`get${get}Minutes`](), d[`get${get}Seconds`]()],
]

let dict = new Map()
// Each process has a dictionary of its own.
export const swapDict = (next) => { const before = dict; dict = next; return before }
export const applyFun = (f, args) => call(f, ...args)

native("erlang", {
  "+/1": (a) => { if (isNum(a)) return a; throw err("badarith") },
  "+/2": add,
  "-/1": neg,
  "-/2": sub,
  "//2": (a, b) => { if (num(b) === 0) throw err("badarith"); return flt(num(a) / num(b)) },
  "div/2": (a, b) => { if (b === 0) throw err("badarith"); return bigOp((x, y) => x / y)(a, b) },
  "rem/2": (a, b) => {
    if (b === 0) throw err("badarith")
    return typeof a === "number" && typeof b === "number" ? (a % b) + 0 : bigOp((x, y) => x % y)(a, b)
  },
  "band/2": wide((a, b) => a & b, (a, b) => a & b),
  "bor/2": wide((a, b) => a | b, (a, b) => a | b),
  "bxor/2": wide((a, b) => a ^ b, (a, b) => a ^ b),
  "bnot/1": (a) => sub(-1, int(a)),
  "bsl/2": bigOp((a, b) => (b < 0n ? a >> -b : a << b)),
  "bsr/2": bigOp((a, b) => (b < 0n ? a << -b : a >> b)),
  "abs/1": (a) => (a instanceof Flt ? new Flt(Math.abs(a.v)) : cmp(a, 0) < 0 ? neg(a) : a),
  "ceil/1": (a) => (a instanceof Flt ? big(BigInt(Math.ceil(a.v))) : int(a)),
  "floor/1": (a) => (a instanceof Flt ? big(BigInt(Math.floor(a.v))) : int(a)),
  "trunc/1": (a) => (a instanceof Flt ? big(BigInt(Math.trunc(a.v))) : int(a)),
  "round/1": (a) => (a instanceof Flt ? big(BigInt(Math.sign(a.v) * roundHalf(Math.abs(a.v)))) : int(a)),
  "float/1": (a) => (a instanceof Flt ? a : flt(num(a))),
  "max/2": (a, b) => (cmp(a, b) >= 0 ? a : b),
  "min/2": (a, b) => (cmp(a, b) <= 0 ? a : b),
  "and/2": (a, b) => bool(a) && bool(b),
  "or/2": (a, b) => bool(a) || bool(b),
  "xor/2": (a, b) => bool(a) !== bool(b),
  "not/1": (a) => !bool(a),
  "</2": (a, b) => cmp(a, b) < 0,
  ">/2": (a, b) => cmp(a, b) > 0,
  "=</2": (a, b) => cmp(a, b) <= 0,
  ">=/2": (a, b) => cmp(a, b) >= 0,
  "==/2": eqn,
  "=:=/2": eq,
  "=/=/2": (a, b) => !eq(a, b),
  "/=/2": (a, b) => !eqn(a, b),
  "is_atom/1": isAtom,
  "is_binary/1": (x) => typeof x === "string",
  "is_bitstring/1": isBits,
  "is_boolean/1": (x) => typeof x === "boolean",
  "is_float/1": (x) => x instanceof Flt,
  "is_function/1": (x) => typeof x === "function",
  "is_function/2": (x, n) => typeof x === "function" && x.length === n,
  "is_integer/1": isInt,
  "is_integer/3": (x, a, b) => isInt(x) && cmp(x, a) >= 0 && cmp(x, b) <= 0,
  "is_number/1": isNum,
  "is_list/1": L,
  "is_map/1": (x) => x instanceof EMap,
  "is_map_key/2": (k, m) => mhas(m, k),
  "is_pid/1": (x) => x instanceof Pid,
  "is_port/1": () => false,
  "is_reference/1": (x) => x instanceof Ref,
  "is_tuple/1": Array.isArray,
  "is_record/2": (x, tag) => Array.isArray(x) && x[0] === tag,
  "is_record/3": (x, tag, n) => Array.isArray(x) && x[0] === tag && x.length === n,
  "map_size/1": (m) => { if (m instanceof EMap) return msize(m); throw err([A("badmap"), m]) },
  "map_get/2": (k, m) => {
    if (!(m instanceof EMap)) throw err([A("badmap"), m])
    const v = mget(m, k)
    if (v === undefined) throw err([A("badkey"), k])
    return v
  },
  "tuple_size/1": (t) => { if (Array.isArray(t)) return t.length; throw err("badarg") },
  "byte_size/1": (s) => S(s).length,
  "bit_size/1": (s) => { if (isBits(s)) return s.size ?? s.length * 8; throw err("badarg") },
  "length/1": (l) => arr(l).length,
  "hd/1": hd,
  "tl/1": tl,
  "element/2": elem,
  "setelement/3": (n, t, v) => {
    if (!Array.isArray(t) || n < 1 || n > t.length) throw err("badarg")
    const out = t.slice()
    out[n - 1] = v
    return out
  },
  "insert_element/3": (n, t, v) => t.toSpliced(n - 1, 0, v),
  "delete_element/2": (n, t) => t.toSpliced(n - 1, 1),
  "make_tuple/2": (n, v) => Array(n).fill(v),
  "append_element/2": (t, v) => [...t, v],
  "tuple_to_list/1": (t) => { if (Array.isArray(t)) return T(t); throw err("badarg") },
  "list_to_tuple/1": arr,
  "++/2": (a, b) => (a === NIL ? b : T(arr(a), b)),
  "--/2": (a, b) => {
    const out = arr(a)
    for (const x of arr(b)) { const i = out.findIndex((y) => eq(x, y)); if (i >= 0) out.splice(i, 1) }
    return T(out)
  },
  "atom_to_binary/1": (a) => { if (isAtom(a)) return utf8.from(atomName(a)); throw err("badarg") },
  "atom_to_binary/2": (a) => { if (isAtom(a)) return utf8.from(atomName(a)); throw err("badarg") },
  "atom_to_list/1": (a) => { if (isAtom(a)) return chars(atomName(a)); throw err("badarg") },
  "binary_to_atom/1": (s) => A(utf8.to(S(s))),
  "binary_to_atom/2": (s) => A(utf8.to(S(s))),
  "binary_to_existing_atom/1": (s) => $.known(utf8.to(S(s))),
  "binary_to_existing_atom/2": (s) => $.known(utf8.to(S(s))),
  "list_to_atom/1": (l) => A(text(l)),
  "list_to_existing_atom/1": (l) => $.known(text(l)),
  "binary_to_integer/1": (s) => parseInteger(S(s)),
  "binary_to_integer/2": (s, base) => parseInteger(S(s), base),
  "list_to_integer/1": (l) => parseInteger(text(l)),
  "list_to_integer/2": (l, base) => parseInteger(text(l), base),
  "integer_to_binary/1": (n) => String(int(n)),
  "integer_to_binary/2": (n, base) => int(n).toString(base).toUpperCase(),
  "integer_to_list/1": (n) => chars(String(int(n))),
  "integer_to_list/2": (n, base) => chars(int(n).toString(base).toUpperCase()),
  "binary_to_float/1": (s) => parseFloat_(S(s)),
  "list_to_float/1": (l) => parseFloat_(text(l)),
  "float_to_binary/1": (f) => floatText(f, NIL),
  "float_to_binary/2": floatText,
  "float_to_list/1": (f) => chars(floatText(f, NIL)),
  "float_to_list/2": (f, o) => chars(floatText(f, o)),
  "binary_to_list/1": (s) => T(Array.from(S(s), (c) => c.charCodeAt(0))),
  "binary_to_list/3": (s, a, b) => T(Array.from(S(s).slice(a - 1, b), (c) => c.charCodeAt(0))),
  "bitstring_to_list/1": (s) => T(Array.from(S(s), (c) => c.charCodeAt(0))),
  "list_to_binary/1": (l) => { if (L(l)) return flat(l); throw err("badarg") },
  "list_to_bitstring/1": (x) => {
    const parts = [], rest = [x]
    while (rest.length) {
      const x = rest.pop()
      if (x instanceof Cons) rest.push(x.t, x.h)
      else if (x !== NIL) parts.push(x)
    }
    return parts.some((p) => p instanceof Bits) ? bin(parts.map((p) => (isInt(p) ? ["integer", p, 8, 1, false] : ["bits", p, null, 1]))) : flat(x)
  },
  "iolist_to_binary/1": flat,
  "iolist_size/1": (l) => flat(l).length,
  "binary_part/3": (s, p, n) => part(s, p, n),
  "split_binary/2": (s, n) => [part(s, 0, n), part(s, n, s.length - n)],
  "make_ref/0": () => new Ref(),
  "make_fun/3": (m, f, a) => $.ext(atomName(m), atomName(f), a),
  "fun_info/1": (f) => T([[A("module"), A(f.m ?? "nil")], [A("name"), A(f.f ?? "fn")], [A("arity"), f.length], [A("type"), A(f.m && !f.local ? "external" : "local")], [A("env"), NIL]]),
  "fun_info/2": (f, k) => {
    const v = { module: () => A(f.m ?? "nil"), name: () => A(f.f ?? "fn"), arity: () => f.length, type: () => A(f.m && !f.local ? "external" : "local"), env: () => NIL }
    return [k, v[atomName(k)]()]
  },
  "function_exported/3": (m, f, a) => $.exported(m, f, a),
  "apply/2": (f, args) => applyFun(f, arr(args)),
  "apply/3": (m, f, args) => $.apply(m, f, arr(args)),
  "error/1": (r) => { throw err.of(ERROR, r) },
  "error/2": (r) => { throw err.of(ERROR, r) },
  "error/3": (r) => { throw err.of(ERROR, r) },
  "exit/1": (r) => { throw err.of(A("exit"), r) },
  "throw/1": (r) => { throw err.of(A("throw"), r) },
  "raise/3": (kind, r, trace) => { throw trace?.reason === r ? trace : err.again(kind, r) },
  "get/1": (k) => dict.get(k) ?? UNDEF,
  "put/2": (k, v) => { const old = dict.get(k) ?? UNDEF; dict.set(k, v); return old },
  "erase/1": (k) => { const old = dict.get(k) ?? UNDEF; dict.delete(k); return old },
  "phash2/1": (x) => hash2(x) & 0x7ffffff,
  "phash2/2": (x, n) => hash2(x) % n,
  "crc32/1": (s) => crc(0, flat(s)),
  "crc32/2": (c, s) => crc(c, flat(s)),
  "system_time/0": () => now(),
  "system_time/1": now,
  "monotonic_time/0": () => clock(),
  "monotonic_time/1": clock,
  "unique_integer/0": () => ++unique,
  "unique_integer/1": () => ++unique,
  "convert_time_unit/3": (t, from, to) => big((BigInt(t) * perSecond(to)) / perSecond(from)),
  "localtime/0": () => tupleTime(new Date()),
  "universaltime/0": () => tupleTime(new Date(), "UTC"),
  "system_info/1": (k) => (k === A("otp_release") ? chars("29") : UNDEF),
  "get_module_info/2": (m) => { throw err([A("unsupported"), utf8.from("module_info of " + show(m))]) },
  "node/0": () => A("nonode@nohost"),
  "node/1": () => A("nonode@nohost"),
  "garbage_collect/0": () => true,
})
const roundHalf = (v) => { const f = Math.floor(v); return v - f >= 0.5 ? f + 1 : f }
const part = (s, p, n) => {
  if (n < 0) { p += n; n = -n }
  if (p < 0 || p + n > S(s).length) throw err("badarg")
  return s.substr(p, n)
}
const crc = (c, s) => {
  c = ~c
  for (let i = 0; i < s.length; i++) {
    c ^= s.charCodeAt(i)
    for (let k = 0; k < 8; k++) c = c & 1 ? (c >>> 1) ^ 0xedb88320 : c >>> 1
  }
  return ~c >>> 0
}

// What `URI` knows of schemes.
const ports = { http: 80, https: 443, ws: 80, wss: 443, ftp: 21, sftp: 22, tftp: 69, ldap: 389 }
native("elixir_config", {
  "get/2": (key, other) => (Array.isArray(key) && key[0] === A("uri") ? ports[key[1]] ?? other : other),
})

// --- lists and maps ------------------------------------------------------------------------

const key = (n, x) => (Array.isArray(x) && n <= x.length ? x[n - 1] : undefined)
const sorted = (list, by = cmp) => arr(list).sort(by)
const uniq = (items, same) => items.filter((x, i) => i === 0 || !same(items[i - 1], x))
// Erlang's `fun(a, b) -> a <= b` as an order.
const lte = (f) => (a, b) => (f(a, b) === true ? (f(b, a) === true ? 0 : -1) : 1)

native("lists", {
  "member/2": (x, l) => { for (; l instanceof Cons; l = l.t) if (eq(x, l.h)) return true; return false },
  "reverse/1": (l) => { let out = NIL; for (; l instanceof Cons; l = l.t) out = new Cons(l.h, out); return out },
  "reverse/2": (l, out) => { for (; l instanceof Cons; l = l.t) out = new Cons(l.h, out); return out },
  "keyfind/3": (k, n, l) => { for (; l instanceof Cons; l = l.t) { const x = key(n, l.h); if (x !== undefined && eqn(x, k)) return l.h } return false },
  "keymember/3": (k, n, l) => { for (; l instanceof Cons; l = l.t) { const x = key(n, l.h); if (x !== undefined && eqn(x, k)) return true } return false },
  "map/2": (f, l) => T(arr(l).map((x) => f(x))),
  "foreach/2": (f, l) => { for (; l instanceof Cons; l = l.t) f(l.h); return OK },
  "foldl/3": (f, acc, l) => { for (; l instanceof Cons; l = l.t) acc = f(l.h, acc); return acc },
  "foldr/3": (f, acc, l) => arr(l).reduceRight((acc, x) => f(x, acc), acc),
  "filter/2": (f, l) => T(arr(l).filter((x) => f(x))),
  "append/1": (l) => { const all = arr(l); return all.length ? T(all.slice(0, -1).flatMap(arr), all.at(-1)) : NIL },
  "append/2": (a, b) => T(arr(a), b),
  "seq/2": (a, b) => T(Array.from({ length: Math.max(0, b - a + 1) }, (_, i) => a + i)),
  "sort/1": (l) => T(sorted(l)),
  "sort/2": (f, l) => T(sorted(l, lte(f))),
  "usort/1": (l) => T(uniq(sorted(l), eqn)),
  "keysort/2": (n, l) => T(sorted(l, (a, b) => cmp(a[n - 1], b[n - 1]))),
  "duplicate/2": (n, x) => T(Array(n).fill(x)),
})

const pairs = (m) => { if (m instanceof EMap) return entries(m); throw err([A("badmap"), m]) }
const fromPairs = (list) => mnew(list.flatMap((p) => p))
native("maps", {
  "get/2": (k, m) => { const v = pairs(m) && mget(m, k); if (v === undefined) throw err([A("badkey"), k]); return v },
  "get/3": (k, m, d) => (pairs(m), mget(m, k) ?? d),
  "find/2": (k, m) => { if (!(m instanceof EMap)) throw err([A("badmap"), m]); const v = mget(m, k); return v === undefined ? ERROR : [OK, v] },
  "is_key/2": (k, m) => { if (m instanceof EMap) return mhas(m, k); throw err([A("badmap"), m]) },
  "put/3": (k, v, m) => mput(m, k, v),
  "update/3": (k, v, m) => mupd(m, k, v),
  "remove/2": (k, m) => { if (m instanceof EMap) return mdel(m, k); throw err([A("badmap"), m]) },
  "take/2": (k, m) => { const v = mget(m, k); return v === undefined ? ERROR : [v, mdel(m, k)] },
  "keys/1": (m) => T(pairs(m).map((p) => p[0])),
  "values/1": (m) => T(pairs(m).map((p) => p[1])),
  "to_list/1": (m) => T(pairs(Array.isArray(m) ? m[1] : m).map(([k, v]) => [k, v])),
  "from_list/1": (l) => fromPairs(arr(l)),
  "from_keys/2": (l, v) => mnew(arr(l).flatMap((k) => [k, v])),
  "merge/2": (a, b) => (pairs(b), msize(a) === 0 ? b : pairs(b).reduce((m, [k, v]) => mput(m, k, v), a)),
  "size/1": (m) => pairs(m).length,
  "map/2": (f, m) => fromPairs(pairs(m).map(([k, v]) => [k, f(k, v)])),
  "filter/2": (f, m) => fromPairs(pairs(m).filter(([k, v]) => f(k, v))),
  "fold/3": (f, acc, m) => pairs(m).reduce((acc, [k, v]) => f(k, v, acc), acc),
  "foreach/2": (f, m) => { for (const [k, v] of pairs(m)) f(k, v); return OK },
  "iterator/1": (m) => T(pairs(m).map(([k, v]) => [k, v])),
  "iterator/2": (m) => T(pairs(m).map(([k, v]) => [k, v])),
  "next/1": (i) => (i instanceof Cons ? [i.h[0], i.h[1], i.t] : A("none")),
})

// Sets are maps with the empty list for every member (version 2, which MapSet uses).
const members = (s) => pairs(s).map((p) => p[0])
const setOf = (list) => mnew(list.flatMap((x) => [x, NIL]))
native("sets", {
  "new/0": () => mnew([]),
  "new/1": () => mnew([]),
  "from_list/1": (l) => setOf(arr(l)),
  "from_list/2": (l) => setOf(arr(l)),
  "to_list/1": (s) => T(members(s)),
  "size/1": (s) => msize(s),
  "is_empty/1": (s) => msize(s) === 0,
  "is_element/2": (x, s) => mhas(s, x),
  "add_element/2": (x, s) => mput(s, x, NIL),
  "del_element/2": (x, s) => mdel(s, x),
  "union/2": (a, b) => members(b).reduce((s, x) => mput(s, x, NIL), a),
  "intersection/2": (a, b) => setOf(members(a).filter((x) => mhas(b, x))),
  "subtract/2": (a, b) => setOf(members(a).filter((x) => !mhas(b, x))),
  "is_subset/2": (a, b) => members(a).every((x) => mhas(b, x)),
  "is_disjoint/2": (a, b) => members(a).every((x) => !mhas(b, x)),
  "is_equal/2": eq,
  "filter/2": (f, s) => setOf(members(s).filter((x) => f(x))),
  "map/2": (f, s) => setOf(members(s).map((x) => f(x))),
  "fold/3": (f, acc, s) => members(s).reduce((acc, x) => f(x, acc), acc),
})

// --- bytes ---------------------------------------------------------------------------------

const needles = (p) => (typeof p === "string" ? [p] : L(p) ? arr(p) : p.needles)
const find = (s, all, from, to) => {
  let best = null
  for (const n of all) {
    const at = s.indexOf(n, from)
    if (at < 0 || at + n.length > to) continue
    if (!best || at < best[0] || (at === best[0] && n.length > best[1])) best = [at, n.length]
  }
  return best
}
const scope = (s, opts) => {
  for (const o of arr(opts)) if (Array.isArray(o) && o[0] === A("scope")) return [o[1][0], o[1][0] + o[1][1]]
  return [0, s.length]
}
const matches = (s, p, opts) => {
  let [from, to] = scope(s, opts)
  const all = needles(p), out = []
  for (let m; (m = find(s, all, from, to)); from = m[0] + m[1]) out.push(m)
  return out
}
native("binary", {
  "compile_pattern/1": (p) => { const c = [A("bm"), new Ref()]; c.needles = needles(p); return c },
  "match/2": (s, p) => find(S(s), needles(p), 0, s.length) ?? A("nomatch"),
  "match/3": (s, p, o) => find(S(s), needles(p), ...scope(s, o)) ?? A("nomatch"),
  "matches/2": (s, p) => T(matches(s, p, NIL)),
  "matches/3": (s, p, o) => T(matches(s, p, o)),
  "part/2": (s, [p, n]) => part(s, p, n),
  "part/3": part,
  "at/2": (s, i) => { if (i < 0 || i >= s.length) throw err("badarg"); return s.charCodeAt(i) },
  "first/1": (s) => { if (!s) throw err("badarg"); return s.charCodeAt(0) },
  "last/1": (s) => { if (!s) throw err("badarg"); return s.charCodeAt(s.length - 1) },
  "copy/1": S,
  "copy/2": (s, n) => S(s).repeat(n),
  "bin_to_list/1": (s) => T(Array.from(S(s), (c) => c.charCodeAt(0))),
  "list_to_bin/1": flat,
  "encode_unsigned/1": (n) => { let out = ""; for (n = BigInt(n); n > 0n; n >>= 8n) out = String.fromCharCode(Number(n & 255n)) + out; return out || "\0" },
  "referenced_byte_size/1": (s) => s.length,
  "split/2": (s, p) => split(s, p, NIL),
  "split/3": (s, p, o) => split(s, p, o),
  "replace/3": (s, p, r) => binReplace(s, p, r, NIL),
  "replace/4": (s, p, r, o) => binReplace(s, p, r, o),
})
const has = (opts, name) => arr(opts).includes(A(name))
const split = (s, p, opts) => {
  let ms = matches(S(s), p, opts)
  if (!has(opts, "global")) ms = ms.slice(0, 1)
  let out = [], at = 0
  for (const [i, n] of ms) { out.push(s.slice(at, i)); at = i + n }
  out.push(s.slice(at))
  if (has(opts, "trim_all")) out = out.filter((x) => x !== "")
  else if (has(opts, "trim")) while (out.length && out.at(-1) === "") out.pop()
  return T(out)
}
const binReplace = (s, p, r, opts) => {
  let ms = matches(S(s), p, opts)
  if (!has(opts, "global")) ms = ms.slice(0, 1)
  let out = "", at = 0
  for (const [i, n] of ms) { out += s.slice(at, i) + (typeof r === "function" ? r(s.substr(i, n)) : r); at = i + n }
  return out + s.slice(at)
}

const encoded = (s, e) => (e === A("utf8") || e === A("unicode") || e === undefined ? s : unbytes(new TextEncoder().encode(s)))
const codepoints = (x) => {
  if (typeof x === "string") return Array.from(utf8.to(x), (c) => c.codePointAt(0))
  return arr(x).flatMap((c) => (isInt(c) ? [c] : codepoints(c)))
}
native("unicode", {
  "characters_to_binary/1": (x) => fromChars(x),
  "characters_to_binary/2": (x, e) => (typeof x === "string" ? encoded(x, e) : fromChars(x)),
  "characters_to_binary/3": (x, e) => (typeof x === "string" ? encoded(x, e) : fromChars(x)),
  "characters_to_list/1": (x) => T(codepoints(x)),
  "characters_to_list/2": (x) => T(codepoints(x)),
  "characters_to_nfd_binary/1": (x) => utf8.from(utf8.to(flat(x)).normalize("NFD")),
  "characters_to_nfc_binary/1": (x) => utf8.from(utf8.to(flat(x)).normalize("NFC")),
  "characters_to_nfkd_binary/1": (x) => utf8.from(utf8.to(flat(x)).normalize("NFKD")),
  "characters_to_nfkc_binary/1": (x) => utf8.from(utf8.to(flat(x)).normalize("NFKC")),
})
const fromChars = (x) => codepoints(x).map(utf8.enc).join("")

const segmenter = new Intl.Segmenter("en", { granularity: "grapheme" })
const graphemes = (s) => {
  if (/^[\x00-\x0c\x0e-\x7f]*$/.test(S(s))) return s.split("")
  return Array.from(segmenter.segment(utf8.to(s)), (g) => utf8.from(g.segment))
}
const cased = (s, mode, change) => (mode === A("ascii") ? s.replace(/[a-zA-Z]/g, (c) => utf8.from(change(c))) : utf8.from(change(utf8.to(s))))
// `String` keeps its own rules for lengths and slices; only the tables of Unicode stay out.
native("Elixir.String", {
  "upcase/1": (s) => cased(S(s), nil, (c) => c.toUpperCase()),
  "upcase/2": (s, m) => cased(S(s), m, (c) => c.toUpperCase()),
  "downcase/1": (s) => cased(S(s), nil, (c) => c.toLowerCase()),
  "downcase/2": (s, m) => cased(S(s), m, (c) => c.toLowerCase()),
  "capitalize/1": (s) => capital(s),
  "capitalize/2": (s) => capital(s),
  "graphemes/1": (s) => T(graphemes(s)),
  "length/1": (s) => graphemes(s).length,
  "reverse/1": (s) => graphemes(s).reverse().join(""),
  "next_grapheme/1": (s) => { if (s === "") return nil; const g = first(s); return [g, s.slice(g.length)] },
  "first/1": (s) => (s === "" ? nil : first(s)),
  "last/1": (s) => (s === "" ? nil : graphemes(s).at(-1)),
  "at/2": (s, i) => graphemes(s).at(i) ?? nil,
  "codepoints/1": (s) => T(Array.from(utf8.to(s), utf8.from)),
  "slice/3": (s, i, n) => {
    if (n === 0) return ""
    const g = graphemes(s)
    if (i < 0) i += g.length
    return i < 0 ? "" : g.slice(i, i + n).join("")
  },
  "split/1": (s) => T(utf8.to(s).split(/[\t-\r \x85\u1680\u2000-\u2006\u2008-\u200a\u2028\u2029\u205f\u3000]+/).filter(Boolean).map(utf8.from)),
  "trim/1": (s) => utf8.from(utf8.to(s).replace(/^\p{White_Space}+|\p{White_Space}+$/gu, "")),
  "trim_leading/1": (s) => utf8.from(utf8.to(s).replace(/^\p{White_Space}+/u, "")),
  "trim_trailing/1": (s) => utf8.from(utf8.to(s).replace(/\p{White_Space}+$/u, "")),
  "valid?/1": (s) => utf8.valid(s),
  "valid?/2": (s) => utf8.valid(s),
  "printable?/1": (s) => utf8.valid(s) && !/[\x00-\x06\x0e-\x1a\x1c-\x1f\x7f]/.test(s),
  "printable?/2": (s) => utf8.valid(s) && !/[\x00-\x06\x0e-\x1a\x1c-\x1f\x7f]/.test(s),
  "to_existing_atom/1": (s) => $.known(utf8.to(S(s))),
  "normalize/2": (s, form) => utf8.from(utf8.to(s).normalize(atomName(form).toUpperCase())),
})
const first = (s) => {
  if (s.length === 1 || (s.charCodeAt(0) < 128 && s.charCodeAt(1) < 128 && s[0] !== "\r")) return s[0]
  return utf8.from(segmenter.segment(utf8.to(s))[Symbol.iterator]().next().value.segment)
}
const capital = (s) => {
  if (s === "") return s
  const g = first(s)
  return utf8.from(utf8.to(g).toUpperCase()) + utf8.from(utf8.to(s.slice(g.length)).toLowerCase())
}

// --- regular expressions -------------------------------------------------------------------

// PCRE's words that JavaScript does not know. A pattern with others is refused here, and the
// export tries every pattern of the code (test/static), so a reader never meets one.
const patterns = new Map()
const compile = (source, opts) => {
  const names = arr(opts).map((o) => (Array.isArray(o) ? "" : atomName(o)))
  const id = names.join() + "/" + source
  let found = patterns.get(id)
  if (!found) {
    const unicode = names.includes("unicode") || names.includes("ucp") || names.includes("utf")
    let flags = "dg", text = unicode ? utf8.to(source) : source
    if (names.includes("caseless")) flags += "i"
    if (names.includes("multiline")) flags += "m"
    if (names.includes("dotall")) flags += "s"
    if (unicode) flags += "u"
    if (names.includes("extended")) text = text.replace(/\\.|\[(?:\\.|[^\]])*\]|\s+|#.*$/gm, (m) => (/^(\s|#)/.test(m) ? "" : m))
    const multi = names.includes("multiline")
    text = text.replace(/\\.|\[(?:\[:\w+:\]|\\.|[^\]])*\]|\$|\(\?P</gs, (m) => {
      if (m === "\\A") return multi ? "(?<![^])" : "^"
      if (m === "\\z") return "(?![^])"
      if (m === "\\Z" || (m === "$" && !multi)) return "(?=\\n?(?![^]))"
      if (m === "\\h") return "[ \\t]"
      if (m === "\\R") return "(?:\\r\\n|\\n|\\r)"
      if (m === "(?P<") return "(?<"
      if (m[0] === "[") return m.replace(/\[:alpha:\]/g, "a-zA-Z").replace(/\[:alnum:\]/g, "a-zA-Z0-9").replace(/\[:digit:\]/g, "0-9").replace(/\[:space:\]/g, "\\s").replace(/\[:upper:\]/g, "A-Z").replace(/\[:lower:\]/g, "a-z").replace(/\[:punct:\]/g, "!-\\/:-@\\[-`{-~").replace(/\\h/g, " \\t")
      if (unicode && /^\\[^\w^$\\.*+?()[\]{}|/]$/.test(m)) return m.slice(1)
      return m
    })
    if (unicode) text = text.replace(/\[(?:\\.|[^\]])*\]/g, (c) => c.replace(/\\([^\w^$\\.*+?()[\]{}|/-])/g, "$1"))
    found = { re: new RegExp(text, flags), unicode, groups: 0, names: [] }
    const probe = new RegExp(text + "|", flags.replace(/[dg]/g, ""))
    const empty = probe.exec("")
    found.groups = empty.length - 1
    found.names = Object.keys(empty.groups ?? {})
    patterns.set(id, found)
  }
  const term = [A("re_pattern"), found.groups, found.unicode ? 1 : 0, 0, id]
  term.found = found
  return term
}
const pattern = (p, opts = NIL) => p.found ?? (Array.isArray(p) ? patterns.get(p[4]) : compile(flat(p), opts).found)
const run = (subject, p, opts) => {
  const s = flat(subject)
  const { re, unicode, names, groups } = pattern(p, T(arr(opts).filter((o) => !Array.isArray(o) && o !== A("global"))))
  const all = arr(opts)
  let capture = A("all"), type = A("index"), offset = 0
  const global = all.includes(A("global"))
  for (const o of all) {
    if (!Array.isArray(o)) continue
    if (o[0] === A("capture")) { capture = o[1]; if (o.length > 2) type = o[2] }
    if (o[0] === A("offset")) offset = o[1]
  }
  // With Unicode, places are counted in characters there and in bytes here.
  const wide = unicode && !/^[\x00-\x7f]*$/.test(s)
  const text = wide ? utf8.to(s) : s
  const at = wide ? (i) => utf8.from(text.slice(0, i)).length : (i) => i
  re.lastIndex = wide ? utf8.to(s.slice(0, offset)).length : offset
  const out = []
  for (let m; (m = re.exec(text)); ) {
    const span = (g) => (g ? [at(g[0]), at(g[1]) - at(g[0])] : null)
    let list
    if (L(capture)) list = arr(capture).map((k) => (isInt(k) ? span(m.indices[k]) : span(m.indices.groups?.[typeof k === "string" ? utf8.to(k) : atomName(k)])))
    else {
      const mode = atomName(capture)
      if (mode === "none") return A("match")
      if (mode === "all_names") list = [...names].sort().map((k) => span(m.indices.groups[k]))
      else {
        list = Array.from(m.indices, span)
        if (mode === "first") list = list.slice(0, 1)
        if (mode === "all_but_first") list = list.slice(1)
        // The groups at the end that did not take part are left out.
        while (list.length && !list.at(-1)) list.pop()
      }
    }
    const value = (g) => {
      if (type === A("index")) return g ?? [-1, 0]
      const b = g ? s.substr(g[0], g[1]) : ""
      return type === A("binary") ? b : chars(b)
    }
    out.push(T(list.map(value)))
    if (!global) break
    if (m[0] === "") re.lastIndex += unicode && text.codePointAt(re.lastIndex) > 0xffff ? 2 : 1
  }
  if (!out.length) return A("nomatch")
  return [A("match"), global ? T(out) : out[0]]
}
native("re", {
  "compile/1": (s) => [OK, compile(flat(s), NIL)],
  "compile/2": (s, o) => {
    try { return [OK, compile(flat(s), o)] } catch (e) { return [ERROR, [chars(String(e.message)), 0]] }
  },
  // {re_exported_pattern, header, source, options, bytes}
  "import/1": (p) => compile(flat(p[2]), p[3]),
  "run/2": (s, p) => run(s, p, NIL),
  "run/3": run,
  "inspect/2": (p) => [A("namelist"), T([...pattern(p).names].sort().map(utf8.from))],
  "version/0": () => "10.47",
})
export const regex = (source, opts) => {
  const m = $.module("Elixir.Regex")
  return mnew([A("__struct__"), A("Elixir.Regex"), A("opts"), opts, A("source"), source, A("re_pattern"), compile(source, T(arr(opts).flatMap(reOption)))])
}
const reOption = (o) => (Array.isArray(o) ? [] : atomName(o) === "unicode" ? [A("unicode"), A("ucp")] : [o])

// --- the machine ---------------------------------------------------------------------------

// A zip file in memory, `:zip.create(name, [{name, binary}], [:memory])`. The files stand in it
// as they are: to press them the browser has only a function that answers later.
const le = (n, size) => { let out = ""; for (let i = 0; i < size; i++) out += String.fromCharCode((n >>> (8 * i)) & 255); return out }
const zipped = (files) => {
  let body = "", index = ""
  for (const [name, content] of files) {
    // version 2, no flags, not pressed, 00:00 on 1 January 1980
    const about = le(20, 2) + le(0, 2) + le(0, 2) + le(0, 2) + le(33, 2) + le(Number(crc(0, content)), 4)
      + le(content.length, 4) + le(content.length, 4) + le(name.length, 2) + le(0, 2)
    index += "PK\x01\x02" + le(20, 2) + about + le(0, 2) + le(0, 2) + le(0, 2) + le(0, 4) + le(body.length, 4) + name
    body += "PK\x03\x04" + about + name + content
  }
  return body + index + "PK\x05\x06" + le(0, 4) + le(files.length, 2) + le(files.length, 2) + le(index.length, 4) + le(body.length, 4) + le(0, 2)
}
native("zip", {
  "create/3": (name, files) => [OK, [name, zipped(arr(files).map(([file, content]) => [utf8.from(text(file)), S(content)]))]],
})
native("math", {
  "pi/0": () => new Flt(Math.PI),
  "sqrt/1": (x) => flt(Math.sqrt(num(x))),
  "cbrt/1": (x) => flt(Math.cbrt(num(x))),
  "pow/2": (x, y) => flt(num(x) ** num(y)),
  "exp/1": (x) => flt(Math.exp(num(x))),
  "log/1": (x) => flt(Math.log(num(x))),
  "log2/1": (x) => flt(Math.log2(num(x))),
  "log10/1": (x) => flt(Math.log10(num(x))),
  "sin/1": (x) => flt(Math.sin(num(x))),
  "cos/1": (x) => flt(Math.cos(num(x))),
  "tan/1": (x) => flt(Math.tan(num(x))),
  "atan/1": (x) => flt(Math.atan(num(x))),
  "atan2/2": (y, x) => flt(Math.atan2(num(y), num(x))),
  "floor/1": (x) => flt(Math.floor(num(x))),
  "ceil/1": (x) => flt(Math.ceil(num(x))),
  "fmod/2": (x, y) => flt(num(x) % num(y)),
})
native("os", {
  "system_time/0": () => now(),
  "system_time/1": now,
  "perf_counter/0": () => clock(),
  "getenv/1": () => false,
  "type/0": () => [A("unix"), A("browser")],
})
native("rand", {
  "uniform/0": () => new Flt(Math.random()),
  "uniform/1": (n) => 1 + Math.floor(Math.random() * js(n)),
})
native("crypto", {
  "strong_rand_bytes/1": (n) => unbytes(crypto.getRandomValues(new Uint8Array(n))),
})
const config = (app, k) => { const v = $.config[atomName(app)]?.[atomName(k)]; return v === undefined ? undefined : v() }
native("application", {
  "get_env/2": (app, k) => { const v = config(app, k); return v === undefined ? UNDEF : [OK, v] },
  "get_env/3": (app, k, d) => config(app, k) ?? d,
  "get_key/2": (_app, k) => (k === A("vsn") ? [OK, chars($.vsn)] : UNDEF),
  "get_all_key/1": () => [OK, T([[A("vsn"), chars($.vsn)]])],
})
const terms = new Map()
native("persistent_term", {
  "get/1": (k) => { const v = terms.get(show(k)); if (v === undefined) throw err("badarg"); return v },
  "get/2": (k, d) => terms.get(show(k)) ?? d,
  "put/2": (k, v) => { terms.set(show(k), v); return OK },
})
// A table is there from the first use: on a server a process of the app has made it.
const tables = new Map()
const table = (t) => { const k = show(t); if (!tables.has(k)) tables.set(k, new Map()); return tables.get(k) }
native("ets", {
  "new/2": (name) => { table(name); return name },
  "insert/2": (t, x) => { for (const row of L(x) ? arr(x) : [x]) table(t).set(show(row[0]), row); return true },
  "lookup/2": (t, k) => { const row = table(t).get(show(k)); return row ? T([row]) : NIL },
  "member/2": (t, k) => table(t).has(show(k)),
  "delete/2": (t, k) => { table(t).delete(show(k)); return true },
  "whereis/1": (t) => (tables.has(show(t)) ? t : UNDEF),
})
native("telemetry", {
  "execute/2": () => OK,
  "execute/3": () => OK,
  "span/3": (_event, _meta, f) => f()[0],
})

// --- Elixir's own machine ------------------------------------------------------------------

const say = (level) => (x) => { console[level](typeof x === "string" ? utf8.to(x) : show(x)); return OK }
native("Elixir.IO", {
  "warn/1": say("warn"),
  "warn/2": say("warn"),
  "puts/1": say("log"),
  "puts/2": (_, x) => say("log")(x),
  "inspect/1": (x) => (say("log")(x), x),
  "inspect/2": (x) => (say("log")(x), x),
})
native("Elixir.Logger", {
  "__should_log__/2": () => nil,
  "__do_log__/4": () => OK,
})
native("Elixir.Code", {
  "ensure_loaded?/1": (m) => $.loaded(m),
  "ensure_loaded/1": (m) => ($.loaded(m) ? [A("module"), m] : [ERROR, A("nofile")]),
  "ensure_compiled/1": (m) => ($.loaded(m) ? [A("module"), m] : [ERROR, A("nofile")]),
  "ensure_all_loaded!/1": () => OK,
  "ensure_compiled!/1": (m) => m,
})
native("code", {
  "ensure_loaded/1": (m) => ($.loaded(m) ? [A("module"), m] : [ERROR, A("nofile")]),
  "ensure_modules_loaded/1": () => OK,
  "is_loaded/1": (m) => ($.loaded(m) ? [A("file"), NIL] : false),
})
// `value.name` when the value is no map with that key: a function of a module, or an error.
native("elixir_erl_pass", {
  "no_parens_remote/2": (m, k) => {
    if (m instanceof Atom && m !== nil && $.loaded(m)) return [OK, $.dyn(m, atomName(k) + "/0")()]
    return [ERROR, m instanceof EMap ? [A("badkey"), k, m] : [A("badmap"), m]]
  },
})
native("Elixir.Kernel", {
  "inspect/1": (x) => utf8.from(inspect(x)),
  "inspect/2": (x) => utf8.from(inspect(x)),
})
// `inspect/2` of the plain terms that code shows to a reader. Longer ones stay on one line.
export const inspect = (x) => {
  if (typeof x === "string") return utf8.valid(x) ? '"' + utf8.to(x).replace(/[\\"]/g, "\\$&").replace(/#\{/g, "\\#{").replace(/\n/g, "\\n").replace(/\t/g, "\\t").replace(/\r/g, "\\r") + '"' : `<<${bytes(x).join(", ")}>>`
  if (x === nil || typeof x === "boolean") return atomName(x)
  const plain = /^[a-zA-Z_][\w@]*[?!]?$/
  if (x instanceof Atom) return x.name.startsWith("Elixir.") ? x.name.slice(7) : plain.test(x.name) ? ":" + x.name : `:"${x.name}"`
  if (x instanceof Flt) return shortFloat(x.v)
  const pair = (k, v) => (k instanceof Atom && k !== nil && !k.name.startsWith("Elixir.") ? (plain.test(k.name) ? k.name : `"${k.name}"`) + ": " + inspect(v) : null)
  if (L(x)) {
    const items = arr(x)
    const named = items.length && items.every((i) => Array.isArray(i) && i.length === 2 && pair(i[0], nil))
    return "[" + items.map((i) => (named ? pair(...i) : inspect(i))).join(", ") + "]"
  }
  if (Array.isArray(x)) return "{" + x.map(inspect).join(", ") + "}"
  if (x instanceof EMap) {
    const struct = mget(x, A("__struct__"))
    const list = entries(x).filter(([k]) => k !== A("__struct__"))
    const named = list.every(([k]) => pair(k, nil))
    if (struct === A("Elixir.Date")) return `~D[${iso(x)}]`
    return "%" + (struct ? inspect(struct) : "") + "{" + list.map(([k, v]) => (named ? pair(k, v) : inspect(k) + " => " + inspect(v))).join(", ") + "}"
  }
  return show(x)
}
const iso = (d) => ["year", "month", "day"].map((k, i) => String(mget(d, A(k))).padStart(i ? 2 : 4, "0")).join("-")

// --- JSON ----------------------------------------------------------------------------------

// A term as a JavaScript value, as Jason would write it.
export const toJS = (x) => {
  if (typeof x === "string") return utf8.to(x)
  if (typeof x === "number" || typeof x === "boolean") return x
  if (x === nil) return null
  if (x instanceof Atom) return x.name
  if (x instanceof Flt) return x.v
  if (typeof x === "bigint") return Number(x)
  if (L(x)) return arr(x).map(toJS)
  if (x instanceof EMap) {
    const struct = mget(x, A("__struct__"))
    if (struct === A("Elixir.Jason.Fragment")) return JSON.parse(utf8.to(flat(mget(x, A("encode"))(nil))))
    if (struct === A("Elixir.Phoenix.LiveComponent.CID")) return mget(x, A("cid"))
    if (struct === A("Elixir.Phoenix.LiveView.JS")) return toJS(mget(x, A("ops")))
    if (struct === A("Elixir.Date")) return iso(x)
    if (struct) throw err([A("unsupported"), utf8.from("JSON of " + atomName(struct))])
    const out = {}
    for (const [k, v] of entries(x)) out[isAtom(k) ? atomName(k) : typeof k === "string" ? utf8.to(k) : String(k)] = toJS(v)
    return out
  }
  throw err([A("unsupported"), utf8.from("JSON of " + show(x))])
}
export const fromJS = (x) => {
  if (typeof x === "string") return utf8.from(x)
  if (typeof x === "number") return Number.isInteger(x) ? x : new Flt(x)
  if (typeof x === "boolean") return x
  if (x === null || x === undefined) return nil
  if (Array.isArray(x)) return T(x.map(fromJS))
  return mnew(Object.entries(x).flatMap(([k, v]) => [utf8.from(k), fromJS(v)]))
}
const encode = (x) => utf8.from(JSON.stringify(toJS(x)))
const decode = (s) => fromJS(JSON.parse(utf8.to(flat(s))))
// Both are written as two functions that call each other at every sign, which fills the stack
// of a browser when a text is long, such as the code of an example.
const signs = { "<": "&lt;", ">": "&gt;", "&": "&amp;", '"': "&quot;", "'": "&#39;" }
const escape = (s) => s.replace(/[<>&"']/g, (sign) => signs[sign])
native("Elixir.Phoenix.HTML.Engine", { "html_escape/1": escape })
native("Elixir.Plug.HTML", { "html_escape_to_iodata/1": escape })

native("Elixir.Jason", {
  "encode!/1": encode,
  "encode!/2": encode,
  "encode_to_iodata!/1": encode,
  "encode_to_iodata!/2": encode,
  "decode!/1": decode,
  "decode!/2": decode,
  "decode/1": (s) => { try { return [OK, decode(s)] } catch (_) { return [ERROR, nil] } },
  "decode/2": (s) => { try { return [OK, decode(s)] } catch (_) { return [ERROR, nil] } },
})

native("Elixir.JSON", {
  "encode!/1": encode,
  "encode_to_iodata!/1": encode,
  "decode!/1": decode,
  "decode/1": (s) => { try { return [OK, decode(s)] } catch (_) { return [ERROR, nil] } },
})

// --- translations --------------------------------------------------------------------------

// The texts of a file come with it (`$.texts`); a text that is not there is its own translation.
export const gettext = {
  "lgettext/5": (locale, domain, context, id, bindings) => fill(find_text(locale, domain, context, id)?.[0] ?? id, bindings),
  "lngettext/7": (locale, domain, context, id, plural, n, bindings) => {
    const found = find_text(locale, domain, context, id)
    // Both languages have one form for 1 and another for the rest.
    return fill((found && found[n === 1 ? 0 : 1]) ?? (n === 1 ? id : plural), mput(bindings, A("count"), n))
  },
}
const find_text = (locale, domain, context, id) => $.words.get([locale, domain, context === nil ? "" : context, id].join("\u0004"))
const fill = (message, bindings) => {
  const get = (k) => (bindings instanceof EMap ? mget(bindings, k) : arr(bindings).find((p) => p[0] === k)?.[1])
  return [OK, message.replace(/%\{(\w+)\}/g, (all, k) => { const v = get(A(k)); return v === undefined ? all : $.invoke("Elixir.String.Chars", "to_string/1", v) })]
}
$.re = regex
$.gettext = gettext
