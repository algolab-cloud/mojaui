# M0-02: JavaScript shipped through `deps/`

Card M0-02, plan D2 and 6.3 ("To verify in M0-02"). Run on 19 Dec 2026.

## Decision

- **The installer writes `import "moja_ui/<widget>"`** (one line per widget in
  `assets/js/moja_ui.js`, plus `import "./moja_ui"` in `app.js`), as plan 6.3
  says. esbuild finds the package through `NODE_PATH`, reads its
  `package.json` and resolves the subpath through the `exports` map.
- **The `exports` map must list every entry.** esbuild enforces the map. The
  file-path form `moja_ui/priv/static/moja_ui/select.js` does **not** work as a
  fallback while an `exports` map is present, because that path is not exported.
- **Ship the widgets built with `--splitting`.** The host's second bundling
  keeps one copy of the shared UI SDK core (one copy with splitting, two
  without).
- **`ColocatedJS` can carry the import, but the default stays
  `assets/js/moja_ui.js`.** It works (see question 4), but it has two traps in
  LiveView 1.2.18 that break the generated `app.js`, and it ties the JavaScript
  build to `mix compile`. M1-16 may offer it later as an option.
- **Code splitting in the host works** with `--splitting --format=esm` and a
  `type="module"` script tag. The docs show it as the way to load widgets per
  page.
- **For M1-02 (the docs app, `{:moja_ui, path: ".."}`):** a `path:` dependency
  is not copied into `deps/`, and esbuild finds a package by its **directory
  name** on `NODE_PATH`. The repository directory is `mojaui`, not `moja_ui`,
  so the docs app's current `NODE_PATH` will not find `moja_ui/select`. Use one
  of the two forms measured below: a `NODE_PATH` directory that holds a
  `moja_ui` symlink to the repository root (keeps the `exports` map), or
  `--alias:moja_ui=<root>/priv/static/moja_ui` (skips the map).

## Set-up

| | |
|---|---|
| `proofs/deps-js/fake_pkg/` | A Mix project with no Elixir code, a `package.json` whose `exports` map has `./select` and `./menu`, and `priv/static/fake_pkg/*.js`. |
| `fake_pkg/build.sh` | `esbuild src/select.js src/menu.js --bundle --splitting --format=esm --target=es2022 --chunk-names=chunk-[hash]`, with the esbuild (0.28.2) and UI SDK pinned in `js/`. Output: `select.js` (10 KB), `menu.js` (13 KB) and ten shared chunks. Not minified. |
| `proofs/deps-js/host/` | `mix phx.new host --no-ecto --no-mailer --no-dashboard`, port 4102, `{:fake_pkg, path: "../fake_pkg"}`. **No `package.json`, no `node_modules`.** The default Phoenix esbuild (0.25.4, the binary `mix esbuild.install` downloads) and Tailwind (4.3.0). |
| Versions | Phoenix 1.8.19, LiveView 1.2.18 (from `phx_new` 1.8.9), UI SDK 0.1.0-beta.25, Elixir 1.20.4 / OTP 29. |
| `host/config/config.exs` | `NODE_PATH` = `deps/`, `proofs/deps-js/` (stand-in for `deps/`, see below), the build path (`phoenix-colocated`). Three esbuild profiles, one per page. |
| Pages | `/` loads `app.js` (`import "./moja_ui"`, the installer form). `/colocated` loads `app_colocated.js` (no `moja_ui.js`; the imports travel in the component files). `/split` loads the split ES module build (select imported statically, menu with `import()`). |
| `proofs/deps-js/measure.sh` | Prints every number in this record. Uses only the host's esbuild binary, never node. |

**Stand-in for `deps/`.** A `path:` dependency stays where it is; Mix does not
copy it into `deps/`. The host therefore puts `proofs/deps-js/` (the parent of
`fake_pkg/`) on `NODE_PATH`. To check that a real Hex install behaves the same,
`mix hex.build --unpack -o <tmp>/deps/fake_pkg` was run on the fake package:
the unpacked tree holds `package.json` and `priv/static/fake_pkg/*.js`, and the
host's esbuild with `NODE_PATH=<tmp>/deps` resolves `fake_pkg/select` and
`fake_pkg/menu` from it (one copy of the core marker).

## Question 1: does `import "fake_pkg/select"` resolve through the `exports` map?

**Yes.** Output of `measure.sh`:

```text
import "fake_pkg/select"                          -> resolves (exports map)
import "fake_pkg/priv/static/fake_pkg/select.js" -> FAILS:
    ✘ [ERROR] Could not resolve "fake_pkg/priv/static/fake_pkg/select.js"
      The path "./priv/static/fake_pkg/select.js" is not exported by package "fake_pkg":
import "fake_pkg/nope" -> FAILS (control: the exports map is enforced):
    ✘ [ERROR] Could not resolve "fake_pkg/nope"
      The path "./nope" is not exported by package "fake_pkg":
```

The installer writes **`import "moja_ui/<widget>"`**. The file-path form only
works if the package has no `exports` map, so it is not a fallback.

How esbuild finds the package (host esbuild 0.25.4):

| `NODE_PATH` holds | `import "fake_pkg/select"` |
|---|---|
| a directory named `fake_pkg` with the `package.json` (Hex unpack in `deps/`, or the stand-in) | resolves, through `exports` |
| a symlink named `fake_pkg` to the package | resolves, through `exports` |
| the same package in a directory named `other_name` | fails: lookup is by directory name |
| `--alias:fake_pkg=<pkg>` (package root) | fails: `<pkg>/select` is a plain path, `exports` is not read |
| `--alias:fake_pkg=<pkg>/priv/static/fake_pkg` | resolves, as file paths (`exports` not read) |

## Question 2: one copy of the shared core?

**Yes.** Two strings from `@ui-sdk/core` (`data-ui-sdk-announcer` from the
announcer, and the `waitUntil()` error message from the event kernel) counted
in each output:

| Output | `data-ui-sdk-announcer` | `waitUntil()` message |
|---|---:|---:|
| `fake_pkg/select.js` / `menu.js` | 0 / 0 | 0 / 0 |
| `fake_pkg` shared chunks, all | 1 | 1 |
| Host bundle importing select and menu | **1** | **1** |
| Host `app.js` (`/`) | 1 | 1 |
| Host `app_colocated.js` (`/colocated`) | 1 | 1 |
| Host split output, all files (`/split`) | 1 | 1 |
| Control: package built **without** `--splitting`, host imports both | **2** | **2** |

The control shows the markers do count copies: without splitting each entry
carries its own core, and the host ships it twice. With splitting both entries
import the same chunk file, and esbuild includes a module once per path.

## Question 3: sizes

Host esbuild 0.25.4, `--bundle --minify --target=es2022` (what
`mix assets.deploy` does), then `gzip -9`:

| Host bundle | Minified KB | Gzipped KB |
|---|---:|---:|
| select only | 226.4 | 82.4 |
| menu only | 199.1 | 72.3 |
| select and menu | 261.7 | 93.2 |
| whole `app.js` (LiveView, topbar, select, menu) | 412.8 | 139.6 |
| `app.js` with no widgets (LiveView, topbar) | 150.6 | 46.5 |

These match the spike's figures (select 82, menu 74, select plus menu 96 KB):
shipping through a prebuilt package costs nothing in size.

## Question 4: can `Phoenix.LiveView.ColocatedJS` carry the import?

**Yes, with two traps.** In `host/lib/host_web/components/widgets.ex` each
component holds its own import:

```heex
<script :type={Phoenix.LiveView.ColocatedJS} manifest="moja_ui.js">
  import "fake_pkg/select"
</script>
```

LiveView extracts it at compile time to
`_build/dev/phoenix-colocated/host/HostWeb.Widgets/<line>_<hash>.js`, and the
manifest lists it as `import "./HostWeb.Widgets/…js";`. esbuild resolves
`fake_pkg/select` from that file through the same `NODE_PATH`. The `/colocated`
page, whose `app_colocated.js` has no `moja_ui.js`, passes every check below.
(Without the `manifest` attribute the line lands in the default `index.js`,
which the generated `app.js` already imports, so `app.js` needs no change at
all. The proof uses a separate manifest only to keep `/` free of it.)

The traps, both seen in this proof with LiveView 1.2.18:

1. If an app's only colocated code is plain `ColocatedJS` in the default
   manifest, the generated `index.js` has no `hooks` export, and the generated
   `app.js` fails to bundle: `No matching export in
   ".../phoenix-colocated/host/index.js" for import "hooks"`. LiveView writes
   `export const hooks = {}` only when there is no colocated code at all, or
   when at least one `ColocatedHook` exists.
2. If every colocated script names a custom `manifest`, LiveView writes no
   `index.js`, and the generated `app.js` fails with `Could not resolve
   "phoenix-colocated/host"`.

The proof keeps one `ColocatedHook` (`.Bundle` in `ProofLive`) to stay clear
of both. Other costs: the JavaScript build now depends on `mix compile` having
run first (CI orders and `esbuild --watch` before compile both break), and a
widget's import is bundled whenever its component module is compiled, used or
not. So the default stays `assets/js/moja_ui.js`, written by the installer.

## Question 5: does the host bundle work with code splitting?

**Yes.** Profile `host_split`: `--bundle --splitting --format=esm
--target=es2022`, output in `priv/static/assets/split/`, loaded with
`<script phx-track-static type="module">`. Menu is loaded with
`import("fake_pkg/menu")`, so it arrives as its own chunk after the page loads.
The page connects, both elements are defined, and select and menu open (checks
below). Minified and gzipped:

| File | Gzipped KB |
|---|---:|
| `app_split.js` (LiveView, topbar, entry) | 48.1 |
| shared chunk (UI SDK core and select) | 74.3 |
| shared chunk (motion) | 15.3 |
| four small chunks | 3.1 in all |
| `menu-*.js` (loaded on demand) | 2.1 |

Note: `esbuild --watch` does not empty the output directory, so old chunks
pile up in `priv/static/assets/split/` during development; a clean build
leaves eight files.

## Browser checks

`e2e/proofs/deps-js.spec.ts`, for each of `/`, `/colocated` and `/split`: the
page connects, its own script is loaded (`type="module"` on `/split`), the
colocated hook ran, `customElements.get("ui-select")` and
`customElements.get("ui-menu")` are defined, a select opens on click, shows its
options, takes "Editor" and closes, and a menu opens on click.

| Engine | Result |
|---|---|
| chromium | 12 passed |
| webkit | 12 passed |
| firefox | not run on this machine: Playwright's Firefox cannot start on macOS 27.2 ("Could not find profile folder"), a machine problem. CI-only. |

Each check was seen to fail once: removing `import "fake_pkg/select"` from
`moja_ui.js` fails the select checks on `/` (and shows that `/` does not get
the widgets from the colocated manifest); removing the colocated script from
`select_demo/1` fails them on `/colocated`; removing `import("fake_pkg/menu")`
from `app_split.js` fails the menu checks on `/split`.

`e2e/playwright.config.ts` has `testDir: "./tests"`, so `npx playwright test
proofs/deps-js.spec.ts` finds no test. The run used a temporary config that
spreads the repository's config and sets `testDir` to `e2e/proofs`. The card
that owns the Playwright config should add the proofs folder.

## How to check again

```sh
cd proofs/deps-js/fake_pkg && ./build.sh            # needs js/ installed (pnpm)
cd ../host && test ! -e package.json && test ! -d node_modules
mix deps.get && mix assets.build                    # works with node off PATH
cd .. && ./measure.sh                               # every number above
cd host && PORT=4102 mix phx.server &
cd ../../../e2e && E2E_BASE_URL=http://localhost:4102 \
  npx playwright test proofs/deps-js.spec.ts        # see the testDir note
```

On macOS the Tailwind 4.3.0 binary that `mix tailwind.install` downloads may
be killed on start (exit 137, "invalid signature"). `codesign --force --sign -
_build/tailwind-macos-arm64-4.3.0` fixes it.
