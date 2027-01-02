// js/build.mjs (plan 6.3): the widget build, its manifest, the licence files,
// the root package.json exports, and the committed tree being current.
import { before, after, test } from "node:test";
import assert from "node:assert/strict";
import {
  cpSync,
  existsSync,
  mkdtempSync,
  readFileSync,
  readdirSync,
  rmSync,
  writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { gzipSync } from "node:zlib";
import { build } from "esbuild";
import {
  OUT,
  ROOT,
  buildInto,
  compareDirs,
  entries,
  rendererSources,
} from "../build.mjs";

const pkg = JSON.parse(
  readFileSync(new URL("../package.json", import.meta.url), "utf8"),
);
const pin = pkg.dependencies["@ui-sdk/web"];
let dir;
let manifest;

before(async () => {
  dir = mkdtempSync(join(tmpdir(), "moja_ui-build-test-"));
  manifest = await buildInto(dir);
});
after(() => rmSync(dir, { recursive: true, force: true }));

const widgets = () => entries().map((f) => f.replace(/\.js$/, ""));

test("every js/src/*.js but the runtime is an entry", () => {
  const src = readdirSync(new URL("../src/", import.meta.url)).filter((f) =>
    f.endsWith(".js"),
  );
  assert.ok(src.includes("runtime.js"));
  assert.deepEqual(entries(), src.filter((f) => f !== "runtime.js").sort());
  for (const f of entries()) assert.ok(existsSync(join(dir, f)), f);
  assert.ok(!existsSync(join(dir, "runtime.js")));
});

test("manifest.json has the agreed format", () => {
  const onDisk = JSON.parse(readFileSync(join(dir, "manifest.json"), "utf8"));
  assert.deepEqual(onDisk, manifest);
  assert.deepEqual(Object.keys(manifest), [
    "version",
    "sdk_version",
    "compatible",
    "widgets",
  ]);
  const mix = readFileSync(join(ROOT, "mix.exs"), "utf8");
  assert.equal(manifest.version, mix.match(/@version "([^"]+)"/)[1]);
  assert.equal(manifest.sdk_version, pin);
  assert.deepEqual(manifest.compatible, [pin]);
  assert.deepEqual(Object.keys(manifest.widgets), widgets());
  for (const [name, w] of Object.entries(manifest.widgets)) {
    assert.deepEqual(Object.keys(w), ["file", "gz_kb"]);
    assert.equal(w.file, `${name}.js`);
    // Every widget carries UI SDK's core (about 18 KB gzipped at least).
    assert.ok(
      typeof w.gz_kb === "number" && w.gz_kb > 18 && w.gz_kb < 200,
      `${name}: ${w.gz_kb}`,
    );
  }
});

test("UI SDK's LICENSE and a NOTICE travel with the build", () => {
  const sdkLicense = readFileSync(
    new URL("../node_modules/@ui-sdk/web/LICENSE", import.meta.url),
    "utf8",
  );
  assert.equal(readFileSync(join(dir, "LICENSE"), "utf8"), sdkLicense);
  const notice = readFileSync(join(dir, "NOTICE"), "utf8");
  assert.match(notice, /Apache License, Version 2\.0/);
  assert.ok(notice.includes(pin));
  // The editor of `rich_text`, under another licence.
  assert.match(notice, /Tiptap GmbH/);
  assert.match(notice, /Permission is hereby granted, free of charge/);
  // The names of `emoji_picker`, which are data of Unicode.
  assert.match(notice, /UNICODE LICENSE V3/);
});

test("an entry defines nothing on import: it hands UI SDK to the runtime", () => {
  for (const f of entries()) {
    const code = readFileSync(join(dir, f), "utf8");
    assert.match(code, /import\(/, `${f} must load UI SDK with import()`);
    assert.doesNotMatch(code, /customElements\.define/, f);
  }
});

test("UI SDK's core is in one shared chunk, not once per widget", () => {
  const files = readdirSync(dir).filter((f) => f.endsWith(".js"));
  const count = (marker) =>
    files.filter((f) => readFileSync(join(dir, f), "utf8").includes(marker))
      .length;
  // A string from UI SDK's core (docs/decisions/M0-02-js-through-deps.md).
  assert.equal(count("data-ui-sdk-announcer"), 1);
  assert.ok(files.some((f) => f.startsWith("chunk-")));
});

// What one page downloads when the host splits its bundle: the entry, and every
// file it reaches. A menu's code must not travel with a dialog.
test("a widget brings none of another widget's parts", () => {
  const reach = (file, seen = new Set()) => {
    if (seen.has(file)) return seen;
    seen.add(file);
    const code = readFileSync(join(dir, file), "utf8");
    for (const [, next] of code.matchAll(/["']\.\/([\w-]+\.js)["']/g))
      reach(next, seen);
    return seen;
  };
  const code = (file) =>
    [...reach(file)].map((f) => readFileSync(join(dir, f), "utf8")).join("\n");
  // Strings that only these two widgets' own code holds.
  const marks = { menu: "submenu-switch", select: "scroll-up-arrow" };
  assert.ok(code("menu.js").includes(marks.menu));
  assert.ok(code("select.js").includes(marks.select));
  for (const f of ["dialog.js", "drawer.js", "calendar.js", "tabs.js"])
    for (const mark of Object.values(marks))
      assert.ok(!code(f).includes(mark), `${f} holds ${mark}`);
  assert.ok(rendererSources().size > 80, "the renderer's imports were read");
});

// The size budget: every widget in one host bundle, measured as gz_kb is
// (minified, gzip level 9, 1 kB = 1000 bytes). Do not raise it.
//
// The editor of `rich_text` is not in it: it is Tiptap, no part of UI SDK, and is fetched by
// the first editor on a page. It has a budget of its own below.
test("the editor itself is a chunk that only an editor fetches, at most 170 kB", () => {
  const code = readFileSync(join(dir, "rich_text.js"), "utf8");
  assert.ok(code.length < 1000, `rich_text.js is ${code.length} bytes`);
  const [, chunk] = code.match(/import\("\.\/(chunk-[\w-]+\.js)"\)/);
  const size = gzipSync(readFileSync(join(dir, chunk)), { level: 9 }).length;
  assert.ok(size > 100_000 && size <= 170_000, `${size} bytes`);
  for (const f of entries().filter((f) => f !== "rich_text.js"))
    assert.ok(!readFileSync(join(dir, f), "utf8").includes(chunk), f);
});

// The emoji are data, no part of UI SDK either. One language is fetched, not both.
test("the emoji are chunks that only a picker fetches, at most 40 kB for a language", () => {
  const read = (f) => readFileSync(join(dir, f), "utf8");
  const next = (f) =>
    [...read(f).matchAll(/import\("\.\/([\w-]+\.js)"\)/g)].map((m) => m[1]);
  assert.ok(read("emoji.js").length < 1000);
  const [main, ...others] = next("emoji.js");
  assert.deepEqual(others, []);
  const languages = next(main);
  assert.equal(languages.length, 2);
  const size = (f) => gzipSync(readFileSync(join(dir, f)), { level: 9 }).length;
  for (const f of languages) {
    const all = size("emoji.js") + size(main) + size(f);
    assert.ok(all > 20_000 && all <= 40_000, `${all} bytes`);
  }
});

test("the list of emoji and the names of each language are as long", async () => {
  const shared = (f) => import(`../src/shared/${f}.js`).then((m) => m.default);
  const list = await shared("emoji_list");
  const { read, drawable } = await import("../src/shared/emoji.js");
  const all = list.flatMap(([, text]) => text.split(" ")).map(read);
  for (const locale of ["en", "sw"]) {
    const names = (await shared(`emoji_${locale}`)).split("\n");
    assert.equal(names.length, all.length, locale);
    assert.ok(
      names.every((line) => line.split("|")[0]),
      locale,
    );
  }
  const one = (emoji) => all.find((item) => item.emoji === emoji);
  assert.deepEqual(one("👋"), { emoji: "👋", tone: "👋*", version: 0 });
  assert.equal(one("✌️").tone, "✌*");
  assert.equal(one("😀").tone, undefined);
  // What a device cannot draw is left out: here flags, and all from 15 on.
  const draws = drawable((emoji) => emoji !== "🇹🇿" && emoji !== "🫨");
  assert.equal(draws("🇰🇪", 0, "flags"), false);
  assert.equal(draws("🏁", 0, "flags"), true);
  assert.equal(draws("🫨", 15, "smileys"), false);
  assert.equal(draws("🫠", 14, "smileys"), true);
  // Without colour there is no telling, so only the old ones are shown.
  const plain = drawable(() => false);
  assert.equal(plain("😀", 0, "smileys"), true);
  assert.equal(plain("🥲", 13, "smileys"), false);
});

test("every widget together is at most 180 kB gzipped", async (t) => {
  const result = await build({
    stdin: {
      contents: entries()
        .filter((f) => f !== "rich_text.js" && f !== "emoji.js")
        .map((f) => `import "./${f}";`)
        .join("\n"),
      resolveDir: dir,
    },
    bundle: true,
    format: "esm",
    target: "es2022",
    minify: true,
    write: false,
    logLevel: "warning",
  });
  const kb =
    gzipSync(result.outputFiles[0].contents, { level: 9 }).length / 1000;
  t.diagnostic(`every widget, one bundle: ${kb.toFixed(1)} kB gzipped`);
  assert.ok(kb > 100, `${kb} kB: the bundle misses the widgets`);
  assert.ok(kb <= 180, `${kb} kB`);
});

test("the root package.json exports every widget at its built file", () => {
  const root = JSON.parse(readFileSync(join(ROOT, "package.json"), "utf8"));
  assert.equal(root.name, "moja_ui");
  assert.deepEqual(
    root.exports,
    Object.fromEntries(
      widgets().map((w) => [`./${w}`, `./priv/static/moja_ui/${w}.js`]),
    ),
  );
  for (const target of Object.values(root.exports))
    assert.ok(existsSync(join(ROOT, target)), target);
});

test("the committed priv/static/moja_ui is the current build (pnpm build --check)", () => {
  assert.deepEqual(compareDirs(dir, OUT), []);
});

test("the check sees a touched, a missing and an extra file", () => {
  const copy = mkdtempSync(join(tmpdir(), "moja_ui-build-copy-"));
  try {
    cpSync(dir, copy, { recursive: true });
    assert.deepEqual(compareDirs(dir, copy), []);
    writeFileSync(
      join(copy, "select.js"),
      readFileSync(join(copy, "select.js"), "utf8") + "\n",
    );
    rmSync(join(copy, "NOTICE"));
    writeFileSync(join(copy, "chunk-OLD.js"), "");
    assert.deepEqual(compareDirs(dir, copy), [
      "missing: NOTICE",
      "differs: select.js",
      "extra: chunk-OLD.js",
    ]);
  } finally {
    rmSync(copy, { recursive: true, force: true });
  }
});
