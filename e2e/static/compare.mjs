// Does the same to every example on the live docs app and on the exported site, and compares
// what is there afterwards: text, state and aria attributes.
//
//   node e2e/static/compare.mjs LIVE_URL SITE_URL [--workers 3] [--part 1/3] [--only select]
//        [--locale en] [--steps 14]
//
// Each control of an example is pressed, typed into or chosen from, one after the other, in the
// order of the page, on both sides at the same time. What a menu or a dialog brings is pressed
// too. A difference is printed with the example and the step.

import { chromium } from "@playwright/test"
import { readFileSync } from "node:fs"
import { fileURLToPath } from "node:url"

const [live, site, ...rest] = process.argv.slice(2)
const option = (name, other) => { const i = rest.indexOf(name); return i < 0 ? other : rest[i + 1] }
const [part, parts] = option("--part", "1/1").split("/").map(Number)
const only = option("--only", ""), locale = option("--locale", "en"), steps = Number(option("--steps", 14))
const registry = JSON.parse(readFileSync(fileURLToPath(new URL("../../priv/registry/registry.json", import.meta.url)), "utf8"))
const examples = registry.components
  .flatMap(({ name, examples }) => examples.map((example) => `${name}/${example}`))
  .filter((name) => name.includes(only)).filter((_, i) => i % parts === part - 1)

// In the page: what a person and a screen reader find, without what differs from run to run.
const look = (base) => {
  const names = new Map()
  // Ids with a number of the machine in them are the same on both sides if they stand alike.
  const id = (text) => text.replace(/phx-[\w-]{16}|phx-page-\d+|\b[a-z]+-\d{4,}\b/g, (x) => names.get(x) ?? (names.set(x, `id${names.size}`), names.get(x)))
  const place = (text) => {
    const url = new URL(text, location.href)
    if (url.origin !== location.origin) return text
    let path = url.pathname.startsWith(base + "/") ? url.pathname.slice(base.length) : url.pathname
    if (/^\/sw(\/|$)/.test(path)) path = path.slice(3) || "/"
    if (path.length > 1) path = path.replace(/\/$/, "")
    url.searchParams.delete("locale")
    url.searchParams.delete("theme")
    return path + url.search + url.hash
  }
  const out = []
  const walk = (el, depth) => {
    if (el.matches("script, style, template, meta, link, title")) return
    // Which component it is, LiveView numbers for itself; the theme and the pointer are the page's.
    const attributes = [...el.attributes]
      .filter(({ name }) => /^(role|type|value|checked|selected|disabled|hidden|open|inert|tabindex|name|for|id|href|src|alt|title|placeholder|lang|dir|required|readonly|aria-.*|data-(state|value|open|selected|checked|disabled|side|orientation|active|highlighted|current|invalid|variant|size|slot|count|index))$/.test(name))
      .map(({ name, value }) => `${name}=${/^(href|src)$/.test(name) && value && !/^(#|data:|blob:)/.test(value) ? place(value) : id(value)}`).sort()
    if (el.matches("input, textarea, select")) attributes.push(`.value=${el.type === "file" ? "" : el.value}`, `.checked=${!!el.checked}`)
    if (el === document.activeElement) attributes.push(".focus")
    const text = [...el.childNodes].filter((n) => n.nodeType === 3).map((n) => n.data.trim()).filter(Boolean).join(" ")
    out.push(`${" ".repeat(depth)}<${el.localName}${attributes.length ? " " + attributes.join(" ") : ""}>${id(text)}`)
    // A drawing's lines are the chart library's.
    if (!el.matches("svg, canvas")) for (const child of el.children) walk(child, depth + 1)
  }
  walk(document.body, 0)
  return out
}

// Waits until the page has been still for a moment.
const still = (page, quiet = 110, most = 4000) => page.evaluate(([quiet, most]) => new Promise((done) => {
  let last = performance.now()
  const from = last
  const watch = new MutationObserver(() => (last = performance.now()))
  watch.observe(document, { subtree: true, childList: true, attributes: true, characterData: true })
  const ask = () => {
    const now = performance.now()
    const busy = document.querySelector(".phx-click-loading, .phx-submit-loading, .phx-change-loading") ||
      document.getAnimations().some((a) => a.playState === "running" && Number.isFinite(a.effect?.getComputedTiming().endTime))
    if ((now - last > quiet && !busy) || now - from > most) { watch.disconnect(); done() } else setTimeout(ask, 25)
  }
  ask()
}), [quiet, most])

// The controls that can be used now, as `[kind, where in the page]`.
const controls = () => {
  const at = (el) => { const path = []; for (; el && el !== document.body; el = el.parentElement) path.unshift([...el.parentElement.children].indexOf(el)); return path }
  const seen = (el) => { const b = el.getBoundingClientRect(); return b.width > 1 && b.height > 1 && el.checkVisibility({ opacityProperty: true, visibilityProperty: true }) && !el.closest("[inert], [aria-hidden=true]") }
  const all = [...document.querySelectorAll("button, a[href], input, textarea, select, summary, [role=button], [role=option], [role^=menuitem], [role=tab], [role=switch], [role=checkbox], [role=radio], [role=slider], [role=combobox], [role=treeitem], [contenteditable=true]")]
  // A field for files is hidden behind a button of its own.
  return all.filter((el) => (seen(el) || el.type === "file") && !el.disabled && el.getAttribute("aria-disabled") !== "true").map((el) => {
    const type = el.localName === "input" ? el.type : el.localName
    const kind = el.localName === "select" ? "select" : /^(text|email|password|search|tel|url|number|textarea)$/.test(type) ? "type" : type === "file" ? "file" : /^(date|time|month|week|datetime-local|color|range)$/.test(type) ? "keys" : el.getAttribute("role") === "slider" ? "keys" : "press"
    // A link away from the example ends it.
    const away = el.localName === "a" && !el.getAttribute("href").startsWith("#") && el.dataset.phxLink !== "patch" && !el.getAttribute("phx-click")
    return away || el.target === "_blank" || el.hasAttribute("download") ? null : { kind, path: at(el), key: `${kind} ${el.id.replace(/^phx-.*/, "") || el.getAttribute("aria-label") || el.textContent.trim().slice(0, 30)}` }
  }).filter(Boolean)
}

const use = async (page, { kind, path }) => {
  const handle = await page.evaluateHandle((path) => path.reduce((el, i) => el?.children[i], document.body), path)
  const el = handle.asElement()
  if (!el) throw new Error("not there")
  const short = { timeout: 1500 }
  if (kind === "type") { await el.click(short); await page.keyboard.type("ar1"); await page.keyboard.press("Enter") }
  else if (kind === "select") {
    const values = await el.evaluate((el) => [...el.options].filter((o) => !o.disabled).map((o) => o.value))
    await el.selectOption(values.at(-1), short)
  } else if (kind === "file") await el.setInputFiles({ name: "note.txt", mimeType: "text/plain", buffer: Buffer.alloc(150_000, "a") })
  else if (kind === "keys") { await el.focus(); await page.keyboard.press("ArrowRight") }
  else await el.click(short)
}

const ready = (page) => page.locator("[data-phx-main].phx-connected").waitFor({ state: "attached", timeout: 15000 })

const browser = await chromium.launch()
const results = []
const errors = []
// What hangs on the moment (a card that opens after a delay) may meet a press on one side only:
// an example that differs is looked at once more.
const again = new Set()
const verdict = (name, result) => {
  if (result.same || again.has(name)) return results.push({ name, ...result })
  again.add(name)
  examples.push(name)
}

const pair = async () => {
  const pages = await Promise.all([live, site].map(async (url) => {
    const context = await browser.newContext({ viewport: { width: 1280, height: 900 }, reducedMotion: "reduce", acceptDownloads: false, permissions: ["clipboard-read", "clipboard-write"] })
    const page = await context.newPage()
    page.on("dialog", (d) => d.dismiss())
    page.said = []
    page.on("console", (m) => { if (m.type() === "error") page.said.push(m.text().split("\n")[0]) })
    page.on("pageerror", (e) => page.said.push(e.message))
    return page
  }))
  while (examples.length) {
    const name = examples.shift()
    const base = (page) => (page === pages[1] ? new URL(site).pathname.replace(/\/$/, "") : "")
    // A form without a handler loads the page again: look at the page that comes.
    const steady = async (page, tries = 3) => {
      try {
        await ready(page)
        await still(page)
        return await page.evaluate(look, base(page))
      } catch (e) {
        if (tries === 0 || !/context was destroyed|navigation/i.test(e.message)) throw e
        await page.waitForLoadState("load")
        return steady(page, tries - 1)
      }
    }
    const compare = async (step) => {
      // What tells the time or arrives by itself may be a moment apart: look again.
      let sides
      for (let tries = 0; tries < 6; tries++) {
        sides = await Promise.all(pages.map((page) => steady(page)))
        if (sides[0].join("\n") === sides[1].join("\n")) return true
        await pages[0].waitForTimeout(tries * 150)
      }
      const at = sides[0].findIndex((line, i) => line !== sides[1][i])
      verdict(name, { step, live: sides[0][at] ?? "(nothing)", site: sides[1][at] ?? "(nothing)" })
      return false
    }
    let done = 0
    for (const page of pages) page.said.length = 0
    try {
      await Promise.all([
        pages[0].goto(`${live}/examples/${name}?locale=${locale}`),
        pages[1].goto(`${site}${locale === "en" ? "" : "/" + locale}/examples/${name}/`),
      ])
      let same = await compare("open")
      const used = new Set()
      while (same && done < steps) {
        const [list, other] = await Promise.all(pages.map((page) => page.evaluate(controls)))
        const next = list.find((c) => !used.has(c.key + c.path)) 
        if (!next) break
        used.add(next.key + next.path)
        if (!other.some((c) => c.key === next.key)) { verdict(name, { step: next.key, live: "a control", site: "none" }); same = false; break }
        const failed = await Promise.all(pages.map((page) => use(page, next).then(() => null, (e) => e.message.split("\n")[0])))
        if (!!failed[0] !== !!failed[1]) { verdict(name, { step: next.key, live: failed[0] ?? "worked", site: failed[1] ?? "worked" }); same = false; break }
        // A dialog over the page takes the presses: Escape gives the page back.
        if (failed[0]) await Promise.all(pages.map((page) => page.keyboard.press("Escape")))
        done++
        same = await compare(`${done}. ${next.key}`)
      }
      const said = pages[1].said.filter((text) => !pages[0].said.some((t) => t.split(" ")[0] === text.split(" ")[0]))
      if (same && said.length) verdict(name, { step: "console", live: pages[0].said.join(" | "), site: said.join(" | ") })
      else if (same) verdict(name, { same, done })
    } catch (e) {
      if (again.has(name)) errors.push(`${name}: ${e.message.split("\n")[0]}`)
      else { again.add(name); examples.push(name) }
    }
  }
  await Promise.all(pages.map((page) => page.context().close()))
}

const total = examples.length, from = Date.now()
await Promise.all(Array.from({ length: Number(option("--workers", 3)) }, pair))
await browser.close()
const different = results.filter((r) => !r.same)
for (const r of different) console.log(`${r.name}, ${r.step}\n   live ${r.live.trim().slice(0, 400)}\n   site ${r.site.trim().slice(0, 400)}`)
for (const e of errors) console.log(e)
const same = results.filter((r) => r.same)
console.log(`${total} examples: ${same.length} the same after ${same.reduce((n, r) => n + r.done, 0)} presses, ${different.length} different, ${errors.length} not compared, ${again.size} looked at twice (${Math.round((Date.now() - from) / 1000)} s)`)
process.exit(different.length + errors.length ? 1 : 0)
