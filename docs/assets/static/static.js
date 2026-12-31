// The static site's JavaScript, in place of app.js: the same widgets, hooks and LiveView client,
// and a server that is in the page (server.js). The Elixir code of the page comes in the scripts
// after this one, and what the page is made of in `#moja-static` (MojaUIDocs.Static.Export).

import "phoenix_html"
import { Socket } from "phoenix"
import { LiveSocket } from "phoenix_live_view"
import { hooks } from "phoenix-colocated/moja_ui_docs"
import "../js/widgets.js"

import { A, T, atomName, eq, mnew, mget, utf8, err, show } from "./term.js"
import { $, native } from "./runtime.js"
import "./natives.js"
import { site, unpack, Transport } from "./server.js"

const THEME = "moja-docs:site-theme"

const text = (s) => utf8.from(s)
const map = (o) => mnew(Object.entries(o).flatMap(([k, v]) => [A(k), v]))
const browser = $.M("Elixir.MojaUIDocs.Static.Browser")
const address = $.M("Elixir.MojaUIDocs.Static.Address")

const theme = () => { try { return JSON.parse(localStorage.getItem(THEME)) } catch (_) { return null } }

const start = (data) => {
  const main = document.getElementById(data.page.id)
  const where = map({ base: text(data.base), locale: text(data.locale) })

  $.vsn = data.vsn
  site.base = data.base
  site.files = data.files
  site.title = data.page.title ?? null

  if (data.code) {
    const session = [text("locale"), text(data.locale)]
    if (theme()) session.push(text("site_theme"), text(theme().code))
    site.session = mnew(session)
    data.backends.forEach($.gettext_backend)
    recorded(data.recorded)
    addresses(data, where)
    site.page = page(data, main)
    if (data.bar && theme()) bar(data)
    document.addEventListener("submit", (e) => answer(e, e.target.action, e.target), true)
    document.addEventListener("click", (e) => answer(e, e.target.closest?.("a[href]")?.href), true)
    window.addEventListener("phx:navigate", () => languages(where))
    languages(where)
  } else {
    site.html = main.innerHTML
    site.local = (url) => url
    site.elsewhere = (url) => new URL(url, location.href).pathname !== location.pathname
    site.reply = (response) => response
    site.leave = (url) => location.assign(url)
  }

  const socket = new LiveSocket("/live", Socket, {
    transport: Transport,
    // The messages stay in the page, so they need no writing down.
    encode: (message, done) => done(message),
    decode: (message, done) => done(message),
    params: { _csrf_token: "page" },
    hooks: { ...hooks },
  })
  socket.connect()
  window.liveSocket = socket
}

// --- the page as LiveView's `render` knows it ------------------------------------------------

// The HTML of an element with a cut in place of each of `find(copy)`: the pieces around them,
// and which of them came.
const cut = (element, find) => {
  const copy = element.cloneNode(true)
  for (const [at, inside, name] of find(copy)) {
    const mark = document.createComment(`moja:${name}`)
    if (inside) at.replaceChildren(mark)
    else at.replaceWith(mark)
  }
  const pieces = copy.innerHTML.split(/<!--moja:(\w+)-->/)
  return [pieces.filter((_, i) => i % 2 === 0), pieces.filter((_, i) => i % 2 === 1)]
}

const page = (data, main) => {
  const of = data.page
  const frame = (copy) => {
    const content = copy.querySelector("#content"), toaster = copy.querySelector("#toaster")
    return content && toaster ? [[content, true, "content"], [toaster, false, "toaster"]] : []
  }
  const parts = (copy) => {
    const there = [...copy.querySelectorAll("[data-moja-part]")].filter((el) => !el.parentElement.closest("[data-moja-part]"))
    const toaster = copy.querySelector("#toaster")
    return [...there.map((el) => [el, false, el.dataset.mojaPart]), ...(toaster ? [[toaster, false, "toaster"]] : [])]
  }
  const [pieces, names] = cut(main, of.own ? frame : parts)
  const statics = T(pieces.map(text))
  return map({
    views: mnew([
      text(of.id), map({ view: unpack(of.view), session: unpack(of.session), "routed?": true }),
      ...(data.search ? [text(data.search[0]), map({ view: unpack(data.search[1]), session: site.session, "routed?": false })] : []),
    ]),
    route: map({ view: unpack(of.view), paths: T(of.paths.map(([path, params]) => [text(path), unpack(params)])) }),
    title: of.title == null ? A("nil") : text(of.title),
    frame: statics,
    statics,
    parts: T(of.own ? [] : names.map((name) => (name === "toaster" ? A("toaster") : unpack(of.parts[name])))),
  })
}

// Functions whose answers the export wrote down (Browser.recorded/0).
const recorded = (rows) => {
  const known = new Map()
  for (const [module, name, args, answer] of rows) {
    const key = module + "." + name
    if (!known.has(key)) known.set(key, [])
    known.get(key).push([args.map(unpack), unpack(answer)])
    native(module, {
      [name]: (...asked) => {
        const found = known.get(key).find(([args]) => args.every((arg, i) => eq(arg, asked[i])))
        if (!found) throw err([A("unsupported"), text(`${key} of ${show(T(asked))}`)])
        return found[1]
      },
    })
  }
}

// --- addresses -------------------------------------------------------------------------------

// The app's code speaks of the app's addresses, and the browser has the site's
// (MojaUIDocs.Static.Address, the same code that the export used).
const addresses = (data, where) => {
  const to = (path) => utf8.to(address["site/2"](text(path), where))
  const local = (path) => utf8.to(address["local/2"](text(path), where)[0])
  const inside = (url) => { const u = new URL(url, location.href); return u.pathname + u.search + u.hash }
  const other = /="\/|&quot;\/|url\(/
  const html = (x) => {
    if (typeof x === "string") return other.test(x) ? utf8.to(address["html/2"](text(x), where)) : x
    if (Array.isArray(x)) return x.map(html)
    if (x && typeof x === "object")
      // a picture that an event brings (`put_image` of the text editor) is a file of this site
      for (const key in x) x[key] = key === "src" && /^\/[^/]/.test(x[key]) ? to(x[key]) : html(x[key])
    return x
  }
  const moved = (go) => ({ ...go, to: to(go.to) })
  // The same page starts anew in its place; every other page is another file.
  const gone = (go) => ({ [site.elsewhere(moved(go).to) ? "redirect" : "live_redirect"]: moved(go) })

  site.local = (url) => location.origin + local(inside(url))
  site.elsewhere = (url) => atomName(browser["route/3"](A("nil"), A("nil"), text(local(inside(url))))[0]) === "external"
  site.leave = (url) => location.assign(to(inside(url)))
  site.reply = (response) => {
    const { live_patch, live_redirect, redirect, diff, rendered, ...rest } = response
    if (live_patch) rest.live_patch = moved(live_patch)
    if (live_redirect) Object.assign(rest, gone(live_redirect))
    if (redirect) rest.redirect = moved(redirect)
    if (diff) rest.diff = html(diff)
    if (rendered) rest.rendered = html(rendered)
    return rest
  }
  site.event = (event, payload) => {
    if (event === "live_patch") return [event, moved(payload)]
    if (event === "live_redirect") return Object.entries(gone(payload))[0]
    if (event === "redirect") return [event, moved(payload)]
    return [event, event === "diff" ? html(payload) : payload]
  }
  site.css = (css) => utf8.to(address["css/2"](text(css), where))
  window.mojaPath = () => local(location.pathname)
}

// The language links stand in the frame of the page: they follow what the page's address says.
const languages = (where) => {
  const path = window.mojaPath() + location.search
  for (const link of document.querySelectorAll("#language-switch a[lang], #site-menu a[hreflang]"))
    link.setAttribute("href", utf8.to(address["site/2"](text(path + (path.includes("?") ? "&" : "?") + "locale=" + link.lang), where)))
}

// --- requests that are no page ---------------------------------------------------------------

// A theme's file, and a theme for the whole site: `Browser.request/2` answers them.
const answer = (event, url, form) => {
  if (!url || typeof url !== "string" || !url.startsWith(`${location.origin}${site.base}/theme/`)) return
  const path = new URL(url).pathname.slice(site.base.length).split("/").filter(Boolean)
  const result = browser["request/2"](T(path.map(text)), mnew([text("to"), text(window.mojaPath())]))
  if (!Array.isArray(result)) return
  event.preventDefault()
  event.stopPropagation()
  if (atomName(result[0]) === "download") {
    const [, name, type, content] = result.map((x) => (typeof x === "string" ? utf8.to(x) : x))
    const link = Object.assign(document.createElement("a"), { download: name, href: URL.createObjectURL(new Blob([content], { type })) })
    link.click()
    return setTimeout(() => URL.revokeObjectURL(link.href), 1000)
  }
  const [, code, css, to] = result
  try {
    if (typeof code === "string") localStorage.setItem(THEME, JSON.stringify({ code: utf8.to(code), css: site.css(utf8.to(css)) }))
    else localStorage.removeItem(THEME)
  } catch (_) {}
  const there = location.origin + utf8.to(address["site/2"](to, map({ base: text(site.base), locale: mget(site.session, text("locale")) })))
  if (there === location.href) location.reload()
  else location.assign(there)
}

const bar = (data) => {
  const box = document.createElement("template")
  box.innerHTML = data.bar.replaceAll("\u0001", theme().code)
  document.body.append(box.content)
}

// The message that the last page left for this one (Phoenix.LiveView's client put it there).
const flash = () => {
  const found = document.cookie.match(/(?:^|; )__phoenix_flash__=([^;]+)/)
  if (found) document.cookie = "__phoenix_flash__=; max-age=-1; path=/"
  return found?.[1] ?? null
}

document.addEventListener("DOMContentLoaded", async () => {
  const element = document.getElementById("moja-static")
  if (!element) return
  const data = JSON.parse(element.textContent)
  site.flash = flash()
  // Only code can show a message: a page that has none fetches what all pages share.
  if (site.flash && !data.code) {
    for (const src of data.shared) await import(src)
    data.code = true
  }
  start(data)
})
