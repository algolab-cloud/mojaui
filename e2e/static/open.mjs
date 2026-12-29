// Opens every page of an exported site and says what is wrong with it: an error on the console,
// a request that failed or left the site, a WebSocket, a view that did not start, an empty
// frame, or content that moved while it loaded.
//
//   node e2e/static/open.mjs DIR URL [--browser chromium|webkit] [--workers 6] [--only TEXT]
//        [--part 1/3]

import { chromium, webkit } from "@playwright/test"
import { readFileSync, readdirSync } from "node:fs"
import { join, relative } from "node:path"

const [dir, url, ...rest] = process.argv.slice(2)
const option = (name, other) => { const i = rest.indexOf(name); return i < 0 ? other : rest[i + 1] }
const [part, parts] = option("--part", "1/1").split("/").map(Number)
const only = option("--only", "")
const base = url.replace(/\/$/, "")

const files = (at) => readdirSync(at, { withFileTypes: true }).flatMap((f) =>
  f.isDirectory() ? files(join(at, f.name)) : f.name === "index.html" ? [relative(dir, at)] : [])
const pages = files(dir).sort().filter((path) => path.includes(only)).filter((_, i) => i % parts === part - 1)

const browser = await { chromium, webkit }[option("--browser", "chromium")].launch()
const faults = []
const transferred = []
// Pages that moved the first time and not the second.
const once = []

const work = async () => {
  const context = await browser.newContext({ viewport: { width: 1440, height: 900 } })
  await context.addInitScript(() => {
    window.__shift = 0
    try {
      new PerformanceObserver((list) => {
        for (const e of list.getEntries()) if (!e.hadRecentInput) window.__shift += e.value
      }).observe({ type: "layout-shift", buffered: true })
    } catch (_) {}
  })
  const page = await context.newPage()
  let path, bytes = 0, open = false
  const fault = (text) => open && faults.push({ path, text: text.replaceAll(base, "").slice(0, 700) })
  page.on("console", (m) => m.type() === "error" && !/\/missing-/.test(m.location().url) && fault("console: " + m.text()))
  page.on("pageerror", (e) => fault("error: " + (e.stack || e.message)))
  page.on("websocket", (w) => fault("websocket: " + w.url()))
  // A frame that is taken out of the page stops loading.
  page.on("requestfailed", (r) => !/\/missing-/.test(r.url()) && !/ERR_ABORTED|cancel/i.test(r.failure()?.errorText ?? "") && fault("failed: " + r.url()))
  page.on("response", async (r) => {
    if (open) r.request().sizes().then((size) => (bytes += size.responseBodySize), () => {})
    if (r.status() >= 400 && !/\/missing-/.test(r.url())) fault(`${r.status()}: ${r.url()}`)
    if (!/^(blob|data):/.test(r.url()) && !r.url().startsWith(base + "/")) fault("outside the site: " + r.url())
  })
  while (pages.length) {
    path = pages.shift()
    open = true
    bytes = 0
    try {
      await page.goto(`${base}/${path && path + "/"}`)
      // A page that only leads to another: it has to arrive there.
      const html = readFileSync(join(dir, path, "index.html"), "utf8")
      const to = /http-equiv="refresh" content="0; url=([^"]+)"/.exec(html)?.[1]
      if (to) await page.waitForURL((url) => url.pathname === to, { timeout: 15000 })
      const expectedTitle = to ? null : /<title[^>]*>([^<]*)<\/title>/.exec(html)?.[1] ?? null
      if (await page.locator("#moja-static").count()) {
        await page.waitForFunction(() => [...document.querySelectorAll("[data-phx-session]")].every((v) => v.classList.contains("phx-connected")), null, { timeout: 15000 })
          .catch(() => fault("a view did not start"))
        await page.waitForTimeout(60)
        const seen = await page.evaluate(async (rawTitle) => {
          await new Promise((done) => requestAnimationFrame(() => requestAnimationFrame(done)))
          const root = document.querySelector("#example-root > *")
          const box = root?.getBoundingClientRect()
          const shows = !root || [...root.querySelectorAll("*"), root].some((el) => {
            const b = el.getBoundingClientRect()
            return b.width > 3 && b.height > 3 && el.checkVisibility?.({ opacityProperty: true, visibilityProperty: true }) !== false
          })
          const wantTitle = rawTitle === null ? null : new DOMParser().parseFromString(`<title>${rawTitle}</title>`, "text/html").title
          return { shows, height: box ? document.documentElement.scrollHeight : null, shift: window.__shift, lost: !document.querySelector("#connection-lost[hidden]") && !!document.querySelector("#connection-lost"), title: document.title, wantTitle }
        }, expectedTitle)
        if (!seen.shows) fault("nothing to see in the example")
        if (seen.lost) fault("says that the connection is lost")
        if (seen.title === "mojaui · mojaui" || (seen.wantTitle !== null && seen.title !== seen.wantTitle))
          fault(`title changed: ${JSON.stringify(seen.title)} (wanted ${JSON.stringify(seen.wantTitle)})`)
        if (seen.shift >= 0.01) {
          // Something of the moment, or of the page? A page's own fault is there again.
          await page.reload()
          await page.waitForTimeout(1000)
          const again = await page.evaluate(() => window.__shift)
          if (again >= 0.01) fault(`moved while it loaded: ${seen.shift.toFixed(4)}, and again: ${again.toFixed(4)}`)
          else once.push(`${path} ${seen.shift.toFixed(4)}`)
        }
      }
    } catch (e) { fault("open: " + e.message) }
    if (bytes) transferred.push([bytes, path])
    open = false
  }
  await context.close()
}

const total = pages.length, from = Date.now()
await Promise.all(Array.from({ length: Number(option("--workers", 6)) }, work))
await browser.close()

const kinds = new Map()
for (const { path, text } of faults) {
  const kind = text.replace(/-[0-9a-f]{10}\.js/g, ".js").slice(0, 420)
  if (!kinds.has(kind)) kinds.set(kind, [])
  if (!kinds.get(kind).includes(path)) kinds.get(kind).push(path)
}
for (const [kind, paths] of [...kinds].sort((a, b) => b[1].length - a[1].length).slice(0, Number(option("--show", 15))))
  console.log(`${paths.length} pages (${paths.slice(0, 3).join(", ")}): ${kind}\n`)
transferred.sort((a, b) => b[0] - a[0])
const kb = ([n, path]) => `${path || "/"} ${Math.round(n / 1000)} KB`
console.log(`most to load: ${transferred.slice(0, 6).map(kb).join(", ")}; half of the pages under ${kb(transferred[transferred.length >> 1] ?? [0, ""]).split(" ").slice(-2).join(" ")}`)
if (once.length) console.log(`moved once, and not when loaded again: ${once.join(", ")}`)
const bad = new Set(faults.map((f) => f.path)).size
console.log(`${option("--browser", "chromium")}: ${total} pages opened, ${total - bad} without a fault, ${bad} with (${Math.round((Date.now() - from) / 1000)} s)`)
process.exit(bad ? 1 : 0)
