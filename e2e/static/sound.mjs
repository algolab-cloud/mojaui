// Whether a browser plays a sound on this machine at all: a second of silence, muted, on a
// blank page that has nothing to do with the site. scripts/pages-check.sh asks before the tests
// that need a sound to play (@sound).
//
//   node e2e/static/sound.mjs webkit
//
// Exit status 0: it plays. 3: it does not. Anything else: the question was not answered, and the
// tests run as always.

import { createRequire } from "node:module"

const browsers = createRequire(import.meta.url)("@playwright/test")
const browser = await browsers[process.argv[2]].launch()
const page = await browser.newPage()

const played = await page.evaluate(async () => {
  // 8 kHz, one channel, 8 bit: 44 bytes of header, then the samples.
  const rate = 8000, bytes = new DataView(new ArrayBuffer(44 + rate))
  const text = (at, s) => [...s].forEach((c, i) => bytes.setUint8(at + i, c.charCodeAt(0)))
  text(0, "RIFF"), text(8, "WAVEfmt "), text(36, "data")
  for (const [at, n] of [[4, 36 + rate], [16, 16], [24, rate], [28, rate], [40, rate]]) bytes.setUint32(at, n, true)
  for (const [at, n] of [[20, 1], [22, 1], [32, 1], [34, 8]]) bytes.setUint16(at, n, true)
  for (let i = 44; i < bytes.byteLength; i++) bytes.setUint8(i, 128)

  const sound = new Audio(URL.createObjectURL(new Blob([bytes], { type: "audio/wav" })))
  sound.muted = true
  sound.play().catch(() => {})
  for (let waited = 0; waited < 10000 && sound.currentTime < 0.3; waited += 100) await new Promise((r) => setTimeout(r, 100))
  return sound.currentTime
})
await browser.close()
console.log(`${process.argv[2]} played ${played.toFixed(1)} s on a blank page`)
process.exit(played >= 0.3 ? 0 : 3)
