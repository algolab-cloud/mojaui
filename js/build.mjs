// Builds the widget entries of js/src into priv/static/moja_ui (plan 6.3).
//
//   node build.mjs           build into priv/static/moja_ui
//   node build.mjs --check   build into a temporary folder; exit 1 if it
//                            differs from the committed priv/static/moja_ui
//
// Every js/src/*.js except runtime.js is an entry. The output is ES modules
// with shared chunks, so a host that imports two widgets bundles UI SDK's core
// once (docs/decisions/M0-02-js-through-deps.md). Next to the entries it
// writes manifest.json and UI SDK's LICENSE and NOTICE (plan 11).
import { build } from "esbuild";
import {
  copyFileSync,
  existsSync,
  mkdirSync,
  mkdtempSync,
  readFileSync,
  readdirSync,
  rmSync,
  writeFileSync,
} from "node:fs";
import { tmpdir } from "node:os";
import { basename, dirname, join, relative, resolve } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { gzipSync } from "node:zlib";

export const JS_DIR = dirname(fileURLToPath(import.meta.url));
export const ROOT = resolve(JS_DIR, "..");
export const OUT = join(ROOT, "priv/static/moja_ui");
const SRC = join(JS_DIR, "src");
const SDK = join(JS_DIR, "node_modules/@ui-sdk/web");

/** The entry files: js/src/*.js except the runtime (and not contract/). */
export function entries() {
  return readdirSync(SRC, { withFileTypes: true })
    .filter((f) => f.isFile() && f.name.endsWith(".js"))
    .map((f) => f.name)
    .filter((name) => name !== "runtime.js")
    .sort();
}

// `@ui-sdk/core/renderer` re-exports the parts of the select, the combobox and
// the menu beside its small helpers, and every widget imports it. esbuild
// splits by file, so one shared chunk would hold those parts and a page with a
// dialog would download the menu too. This names the file behind each import
// instead: the same code, but each widget's parts land in its own chunks.
const CORE = join(JS_DIR, "node_modules/@ui-sdk/core/dist");

export function rendererSources() {
  const code = readFileSync(join(CORE, "renderer.js"), "utf8");
  const sources = new Map();
  for (const [, names, from] of code.matchAll(
    /import \{([^}]*)\} from "([^"]+)"/g,
  ))
    for (const name of names.split(",").map((n) => n.trim()))
      if (from.startsWith("./") && /^\w+$/.test(name)) sources.set(name, from);
  return sources;
}

const directRenderer = {
  name: "direct-renderer",
  setup(pluginBuild) {
    const sources = rendererSources();
    pluginBuild.onLoad(
      { filter: /@ui-sdk[\\/]web[\\/]dist[\\/].*\.js$/ },
      ({ path }) => ({
        loader: "js",
        contents: readFileSync(path, "utf8").replace(
          /import \{([^}]*)\} from "@ui-sdk\/core\/renderer";/g,
          (_all, names) =>
            names
              .split(",")
              .map((n) => n.trim())
              .filter(Boolean)
              .map((name) => {
                const from = sources.get(name.split(/\s+as\s+/)[0]);
                const target = from
                  ? join(CORE, from)
                  : "@ui-sdk/core/renderer";
                return `import { ${name} } from ${JSON.stringify(target)};`;
              })
              .join(" "),
        ),
      }),
    );
  },
};

export function versions() {
  const mix = readFileSync(join(ROOT, "mix.exs"), "utf8");
  const version = mix.match(/@version "([^"]+)"/)?.[1];
  const pkg = JSON.parse(readFileSync(join(JS_DIR, "package.json"), "utf8"));
  const sdkVersion = pkg.dependencies["@ui-sdk/web"];
  if (!version || !sdkVersion) throw new Error("version not found");
  return { version, sdkVersion };
}

// What one widget costs a host that imports only it: the entry bundled alone
// (UI SDK and the runtime inlined), minified, gzipped at level 9. This is how
// docs/decisions/M0-04-inventory.md measures, and what the host's own
// esbuild does with it.
async function gzKb(name) {
  const result = await build({
    absWorkingDir: JS_DIR,
    entryPoints: [join("src", name)],
    bundle: true,
    format: "esm",
    target: "es2022",
    minify: true,
    write: false,
    logLevel: "warning",
  });
  const gz = gzipSync(result.outputFiles[0].contents, { level: 9 }).length;
  return Math.round(gz / 100) / 10;
}

export async function buildInto(outDir) {
  rmSync(outDir, { recursive: true, force: true });
  mkdirSync(outDir, { recursive: true });
  const names = entries();
  await build({
    absWorkingDir: JS_DIR,
    entryPoints: names.map((n) => join("src", n)),
    bundle: true,
    splitting: true,
    format: "esm",
    target: "es2022",
    minify: true,
    outdir: outDir,
    entryNames: "[name]",
    chunkNames: "chunk-[hash]",
    plugins: [directRenderer],
    logLevel: "warning",
  });

  const { version, sdkVersion } = versions();
  // Every entry must come out under its own name (UI SDK's import() targets
  // are entry points too, but land in chunk-*.js files).
  for (const name of names) {
    if (!existsSync(join(outDir, name)))
      throw new Error(`esbuild wrote no ${name}`);
  }
  const widgets = {};
  for (const name of names) {
    widgets[basename(name, ".js")] = { file: name, gz_kb: await gzKb(name) };
  }
  const manifest = {
    version,
    sdk_version: sdkVersion,
    compatible: [sdkVersion],
    widgets,
  };
  writeFileSync(
    join(outDir, "manifest.json"),
    JSON.stringify(manifest, null, 2) + "\n",
  );

  // UI SDK is Apache-2.0: its licence travels with the build (plan 11).
  copyFileSync(join(SDK, "LICENSE"), join(outDir, "LICENSE"));
  if (existsSync(join(SDK, "NOTICE"))) {
    copyFileSync(join(SDK, "NOTICE"), join(outDir, "NOTICE"));
  } else {
    writeFileSync(join(outDir, "NOTICE"), notice(sdkVersion));
  }
  return manifest;
}

// UI SDK ships no NOTICE file of its own (checked for each pin); this one
// records what the folder holds and where its licence is.
// Tiptap and ProseMirror (MIT), which `rich_text` brings, are named in it as well.
function notice(sdkVersion) {
  const license = readFileSync(join(SDK, "LICENSE"), "utf8");
  const copyright = license.match(/^\s*(Copyright \d{4}.*)$/m)?.[1].trim();
  return [
    `This folder holds a build of UI SDK (@ui-sdk/web and @ui-sdk/core ${sdkVersion}),`,
    copyright ? `${copyright},` : null,
    "licensed under the Apache License, Version 2.0 (see LICENSE in this folder).",
    "It was bundled and minified with esbuild by js/build.mjs; the UI SDK code is",
    "otherwise unchanged. The UI SDK packages ship no NOTICE file of their own.",
    "",
    ...tiptapNotice(),
    ...unicodeNotice(),
  ]
    .filter((l) => l !== null)
    .join("\n");
}

// The editor of `rich_text`: the licence text must go with every copy.
function tiptapNotice() {
  const dir = join(JS_DIR, "node_modules/@tiptap/core");
  const { version } = JSON.parse(
    readFileSync(join(dir, "package.json"), "utf8"),
  );
  return [
    `rich_text.js and its chunk hold Tiptap ${version} (Copyright (c) 2025, Tiptap GmbH) and`,
    "ProseMirror (Copyright (C) 2015-2017 by Marijn Haverbeke and others), bundled and",
    "minified, under the MIT License:",
    "",
    MIT,
    "",
  ];
}

// The emoji of `emoji_picker`: their list, names and search words are data of Unicode.
function unicodeNotice() {
  return [
    "emoji.js and its chunks hold the list of emoji of Unicode, and their names and search",
    "words from Unicode CLDR, in another form, under the Unicode License v3:",
    "",
    UNICODE,
    "",
  ];
}

const UNICODE = `UNICODE LICENSE V3

COPYRIGHT AND PERMISSION NOTICE

Copyright © 2001–2026 Unicode, Inc.

NOTICE TO USER: Carefully read the following legal agreement. BY
DOWNLOADING, INSTALLING, COPYING OR OTHERWISE USING DATA FILES, AND/OR
SOFTWARE, YOU UNEQUIVOCALLY ACCEPT, AND AGREE TO BE BOUND BY, ALL OF THE
TERMS AND CONDITIONS OF THIS AGREEMENT. IF YOU DO NOT AGREE, DO NOT
DOWNLOAD, INSTALL, COPY, DISTRIBUTE OR USE THE DATA FILES OR SOFTWARE.

Permission is hereby granted, free of charge, to any person obtaining a
copy of data files and any associated documentation (the "Data Files") or
software and any associated documentation (the "Software") to deal in the
Data Files or Software without restriction, including without limitation
the rights to use, copy, modify, merge, publish, distribute, and/or sell
copies of the Data Files or Software, and to permit persons to whom the
Data Files or Software are furnished to do so, provided that either (a)
this copyright and permission notice appear with all copies of the Data
Files or Software, or (b) this copyright and permission notice appear in
associated Documentation.

THE DATA FILES AND SOFTWARE ARE PROVIDED "AS IS", WITHOUT WARRANTY OF ANY
KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT OF
THIRD PARTY RIGHTS.

IN NO EVENT SHALL THE COPYRIGHT HOLDER OR HOLDERS INCLUDED IN THIS NOTICE
BE LIABLE FOR ANY CLAIM, OR ANY SPECIAL INDIRECT OR CONSEQUENTIAL DAMAGES,
OR ANY DAMAGES WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS,
WHETHER IN AN ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION,
ARISING OUT OF OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THE DATA
FILES OR SOFTWARE.

Except as contained in this notice, the name of a copyright holder shall
not be used in advertising or otherwise to promote the sale, use or other
dealings in these Data Files or Software without prior written
authorization of the copyright holder.

SPDX-License-Identifier: Unicode-3.0`;

const MIT = `Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.`;

function listFiles(dir, base = dir) {
  if (!existsSync(dir)) return [];
  return readdirSync(dir, { withFileTypes: true })
    .flatMap((f) =>
      f.isDirectory()
        ? listFiles(join(dir, f.name), base)
        : [relative(base, join(dir, f.name))],
    )
    .sort();
}

/** The differences between two folders: [] when they hold the same bytes. */
export function compareDirs(expected, actual) {
  const a = listFiles(expected);
  const b = listFiles(actual);
  const diffs = [];
  for (const f of a) {
    if (!b.includes(f)) diffs.push(`missing: ${f}`);
    else if (
      !readFileSync(join(expected, f)).equals(readFileSync(join(actual, f)))
    )
      diffs.push(`differs: ${f}`);
  }
  for (const f of b) if (!a.includes(f)) diffs.push(`extra: ${f}`);
  return diffs;
}

export async function check(outDir = OUT) {
  const tmp = mkdtempSync(join(tmpdir(), "moja_ui-build-"));
  try {
    await buildInto(tmp);
    return compareDirs(tmp, outDir);
  } finally {
    rmSync(tmp, { recursive: true, force: true });
  }
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) {
  if (process.argv.includes("--check")) {
    const diffs = await check();
    if (diffs.length) {
      console.error(
        "priv/static/moja_ui is not the current build (run `pnpm build`):",
      );
      for (const d of diffs) console.error(`  ${d}`);
      process.exit(1);
    }
    console.log("priv/static/moja_ui is current.");
  } else {
    const manifest = await buildInto(OUT);
    console.log(
      `Built ${Object.keys(manifest.widgets).length} widgets into priv/static/moja_ui.`,
    );
  }
}
