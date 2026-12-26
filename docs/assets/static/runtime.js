// The table of modules that the generated files fill (`$.def`) and call.

import * as term from "./term.js"

const { A, Atom, atomName, err, utf8 } = term
const NIL = term.NIL

// Every module: its functions by "name/arity". A call to one that is not there is an error that
// names it, as in Elixir.
const missing = (name) => ({
  get(target, key) {
    const f = Reflect.get(target, key)
    if (f !== undefined || typeof key === "symbol") return f
    return () => { throw err([A("undef"), utf8.from(`${name.replace(/^Elixir\./, "")}.${String(key)}`)]) }
  },
})
const modules = new Map()
const table = (name) => {
  let m = modules.get(name)
  if (!m) {
    const own = Object.create(null)
    modules.set(name, (m = { own, calls: new Proxy(own, missing(name)), defined: false }))
  }
  return m
}

const natives = new Map()
export const native = (name, functions) => {
  Object.assign(table(name).own, functions)
  natives.set(name, functions)
}
// Calls a function value; a wrong number of arguments is an error, and none is a mistake here.
export const call = (f, ...args) => {
  if (typeof f !== "function") throw err([A("badfun"), f])
  if (f.length !== args.length) throw err([A("badarity"), [f, term.T(args)]])
  return f(...args)
}

const externals = new Map()

export const $ = {
  ...term,
  M: (name) => table(name).calls,
  call,
  config: {},
  words: new Map(),
  vsn: "1.0.0",
  module: (name) => table(name).calls,
  // A file's functions. A native of the same name stays.
  def(name, functions) {
    const m = table(name)
    m.defined = true
    Object.assign(m.own, functions, natives.get(name))
  },
  // `map.field`
  dot(m, key) {
    const v = m instanceof term.EMap ? term.mget(m, key) : undefined
    if (v !== undefined) return v
    const [is, what] = table("elixir_erl_pass").calls["no_parens_remote/2"](m, key)
    if (is === A("ok")) return what
    throw err(what)
  },
  dyn: (m, key) => {
    if (m instanceof Atom) return table(m.name).calls[key]
    throw err([A("undef"), utf8.from(String(m))])
  },
  apply: (m, f, args) => $.dyn(m, `${atomName(f)}/${args.length}`)(...args),
  // `&Mod.fun/2`
  ext(m, f, a) {
    const key = `${m}.${f}/${a}`
    let fun = externals.get(key)
    if (!fun) {
      const to = table(m).calls, name = `${f}/${a}`
      const params = Array.from({ length: a }, (_, i) => "a" + i)
      fun = [() => to[name](), (a) => to[name](a), (a, b) => to[name](a, b), (a, b, c) => to[name](a, b, c), (a, b, c, d) => to[name](a, b, c, d), (a, b, c, d, e) => to[name](a, b, c, d, e)][a]
      if (!fun) throw new Error(`a capture of ${params.length} arguments`)
      fun.m = m
      fun.f = f
      externals.set(key, fun)
    }
    return fun
  },
  named: (fun, m, f) => { fun.m = m; fun.f = f; fun.local = true; return fun },
  exported: (m, f, a) => `${atomName(f)}/${a}` in table(atomName(m)).own,
  loaded: (m) => { const t = modules.get(atomName(m)); return !!t && (t.defined || natives.has(atomName(m))) },
  known(name) {
    // An atom that no loaded code names would be an error on a server too.
    const atom = A(name)
    return atom
  },
  invoke(m, key, ...args) { return table(m).calls[key](...args) },
  texts(locale, domain, rows) {
    for (const [context, id, ...forms] of rows) $.words.set([locale, domain, context, id].join("\u0004"), forms)
  },
  // A Gettext backend: the texts of the files stand for its functions.
  gettext_backend: (name) => native(name, $.gettext),
  primop: {
    build_stacktrace: (e) => { err.seen(e); return NIL },
    bs_init_writable: () => "",
    receive: () => { throw err([A("unsupported"), utf8.from("receive")]) },
    dialyzer_ignore: () => A("ok"),
  },
  re: null,
}
globalThis.MojaRT = $
