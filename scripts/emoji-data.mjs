// Writes js/src/shared/emoji_list.js, emoji_en.js and emoji_sw.js, the data of `emoji_picker`.
//
//   node scripts/emoji-data.mjs FOLDER
//
// FOLDER holds files of Unicode, under the Unicode License v3:
//
//   emoji-test.txt      https://unicode.org/Public/emoji/latest/emoji-test.txt
//   en.xml, sw.xml      https://github.com/unicode-org/cldr, common/annotations
//   en-d.xml, sw-d.xml  the same, common/annotationsDerived
//
// Run `npx prettier --write src/shared/emoji_*.js && node build.mjs` in js after it. Nothing is fetched here.
import { readFileSync, writeFileSync } from "node:fs"
import { join } from "node:path"

const from = process.argv[2]
if (!from) throw new Error("node scripts/emoji-data.mjs FOLDER")
const read = (name) => readFileSync(join(from, name), "utf8")
const out = new URL("../js/src/shared/", import.meta.url)

const GROUPS = {
  "Smileys & Emotion": "smileys",
  "People & Body": "people",
  "Animals & Nature": "nature",
  "Food & Drink": "food",
  "Travel & Places": "travel",
  Activities: "activities",
  Objects: "objects",
  Symbols: "symbols",
  Flags: "flags",
}
const TONE = /[\u{1F3FB}-\u{1F3FF}]/gu
const bare = (s) => s.replace(/\u{FE0F}/gu, "")

// One line of the test file: code points ; status # emoji E15.0 name
const text = read("emoji-test.txt")
const unicode = text.match(/^# Version: (\S+)/m)[1]
const groups = []
const toned = new Map()
for (const line of text.split("\n")) {
  const group = line.match(/^# group: (.+)/)?.[1]
  if (group) groups.push({ key: GROUPS[group], items: [] })
  const m = line.match(/; fully-qualified\s+# (\S+) E(\S+) /)
  if (!m || !groups.at(-1).key) continue
  const [, emoji, version] = m
  const tones = emoji.match(TONE)
  if (!tones) groups.at(-1).items.push({ emoji, version: Number(version) })
  // the one with the lightest skin everywhere tells where a tone goes
  else if (tones.every((t) => t === "\u{1F3FB}"))
    toned.set(bare(emoji.replace(TONE, "")), emoji.replace(TONE, "*"))
}
const shown = groups.filter((g) => g.key)

const list = shown.map(({ key, items }) => [
  key,
  items
    .map(({ emoji, version }) => {
      const tone = toned.get(bare(emoji))
      // `~` takes a tone at its end; `~` and a text has a `*` where each goes
      const where = !tone ? "" : tone === `${bare(emoji)}*` ? "~" : `~${tone}`
      return emoji + where + (version >= 13 ? `^${version}` : "")
    })
    .join(" "),
])

function words(locale) {
  const names = new Map()
  const more = new Map()
  for (const file of [`${locale}-d.xml`, `${locale}.xml`])
    for (const [, cp, attrs, value] of read(file).matchAll(
      /<annotation cp="([^"]+)"([^>]*)>([^<]*)</g,
    )) {
      if (value.includes("↑")) continue
      const plain = value.replaceAll("&amp;", "&").replaceAll("&quot;", '"').trim()
      ;(attrs.includes('type="tts"') ? names : more).set(bare(cp), plain)
    }
  return { names, more }
}

const note = (what) =>
  `// ${what}\n// Written by scripts/emoji-data.mjs from the data of Unicode ${unicode} and CLDR; do not edit.\n` +
  "// Copyright (c) 1991-2026 Unicode, Inc., Unicode License v3 (THIRD_PARTY_NOTICES.md).\n"
const write = (name, code) => writeFileSync(new URL(name, out), code)

write(
  "emoji_list.js",
  note("The emoji in their groups: `~` takes a skin tone, `^` is the version, from 13 on.") +
    `export default ${JSON.stringify(list, null, 2)};\n`,
)
for (const locale of ["en", "sw"]) {
  const { names, more } = words(locale)
  let missing = 0
  const lines = shown.flatMap((g) =>
    g.items.map(({ emoji }) => {
      const name = names.get(bare(emoji))
      if (!name) return missing++, ""
      const known = new Set(name.toLowerCase().split(/[\s:,-]+/))
      const extra = (more.get(bare(emoji)) || "")
        .split(" | ")
        .filter((w) => w && !w.toLowerCase().split(/\s+/).every((p) => known.has(p)))
      return [name, ...extra].join("|")
    }),
  )
  write(
    `emoji_${locale}.js`,
    note("A line for each emoji of emoji_list.js: its name, then other words that find it.") +
      `export default \`${lines.join("\n").replace(/[`\\$]/g, "\\$&")}\`;\n`,
  )
  console.log(locale, lines.length, "emoji, without a name:", missing)
}
console.log(shown.map((g) => `${g.key} ${g.items.length}`).join(", "))
