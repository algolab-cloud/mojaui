# AGENTS.md

Instructions for coding agents working in this repository. People read
`CONTRIBUTING.md`.

## Read first

Read `CONVENTIONS.md` before you write or review any component. It is the
rulebook: names and attributes, parts, forms, accessibility, text in English and
Kiswahili, theme, shapes, the focus recipe, logical direction utilities, and the
pull request checklist. A rule there is not a suggestion.

## What this is

mojaui is a component library for Phoenix LiveView in the look of shadcn/ui
new-york v4. Components are copied into a host app (`mix moja_ui.add`), where the
host owns them. A small Hex package keeps the parts that must stay upgradable.
Interactive widgets (class C) get their behaviour from UI SDK (`@ui-sdk/web`).

## Repository map

Some entries appear only as the cards that build them land.

```
lib/                    The Hex package (the core): mojaui, MojaUI.CN (cn/1,
                        variants/2), MojaUI.Component, MojaUI.SDK (sdk_root/1),
                        MojaUI.JS, MojaUI.Test, MojaUI.Registry
lib/mix/tasks/          mix moja_ui.init, theme, add, list, diff, update, doctor, lint
dev_lib/                Development-only Mix tasks (moja_ui.registry.build);
                        never shipped
priv/registry/          registry.json (generated), components/, examples/,
                        gettext/ (parts, plus generated .pot and .po),
                        theme/moja_ui.css
priv/static/moja_ui/    The built JavaScript (generated, committed)
js/                     The only folder that imports @ui-sdk/*. src/, test/,
                        build.mjs. Never published, never read by a host
docs/                   The Phoenix app moja_ui_docs (the docs site and the
                        component render tests, docs/test/)
docs/decisions/         Decision records, one file per decision
e2e/                    Playwright Test: behaviour, axe, screenshots
go/                     The Go edition (templ and htmx): moja/ (core), ui/ (components),
                        parity/, cmd/demo/. See go/README.md and go/PORTING.md
proofs/                 Throwaway lab apps for the phase 0 proofs
test/                   ExUnit for the core and the installer
scripts/                Shell scripts (name gate, install check, e2e in Docker)
.github/                CI workflows, pull request and issue templates
```

## Commands

Run these from the repository root unless a `cd` says otherwise.

| What | Command |
|---|---|
| Core: format, compile with warnings as errors, test | `mix check` |
| Docs app and component render tests | `cd docs && mix precommit` |
| JavaScript tests (contract, runtime, build) | `cd js && pnpm test` |
| Browser tests, three engines | `cd e2e && npx playwright test` |
| Go edition: core and parity with LiveView | `cd go && go test ./...` |
| Go edition: one component, after a change to it in either edition | `cd go && go run ./internal/check <name>` |
| Go edition on the docs site, after a change to its examples or props | `cd go && go run ./internal/site` (`-check` to check) |
| Go edition in the browser | `cd e2e && npx playwright test -c playwright.go.config.ts` |
| Rebuild generated files | `mix moja_ui.registry.build` and `cd js && pnpm build` |
| Check generated files are current | `mix moja_ui.registry.build --check` and `cd js && pnpm build --check` |
| Lint the registry sources | `mix moja_ui.lint --registry` |
| Name and identity gate | `bash scripts/name-gate.sh` |

The Mix tasks, `registry.build` and the scripts arrive in Phase 1; until then the
first four rows are what exists. Tool versions are in `.tool-versions`.

## Working in parallel

Several agents may work in this checkout at once. To keep out of each other's way:

- **Own files.** Edit only the files your card lists. If the work needs another
  file, stop and say so in your report. Never edit `mix.exs`, `docs/mix.exs`,
  `js/package.json`, `e2e/package.json`, `.github/workflows/*`,
  `docs/lib/moja_ui_docs_web/router.ex`, `docs/assets/js/app.js` or
  `docs/assets/css/app.css` unless the card lists them.
- **Own build root and port.** Use `MIX_BUILD_ROOT=_build_<card-id>`,
  `MIX_TEST_PARTITION=<n>` and `E2E_PORT=41<nn>` (`nn` is the card number), as
  given when the card is handed out. Run only your own tests; the full suite runs
  once, at the wave gate.
- **Generated files** are built, never edited by hand, and do not count against
  your scope: `priv/registry/registry.json`, `priv/registry/gettext/moja_ui.pot`,
  `priv/registry/gettext/*/LC_MESSAGES/*.po`, `js/src/sdk-contract.json`, and
  everything under `priv/static/moja_ui/` and `docs/priv/go/`. Any card may regenerate them.
- **Parts, not shared files.** A component owns its own `.ex`, `.json`, `en` and
  `sw` `.po` parts, examples, render test, Playwright file and, for class C, its
  widget entry and contract part (`CONVENTIONS.md`, "Parts"). Two cards in one
  wave never share a file.
- **No commits.** Do not commit, push, tag or publish unless your task says so.
  After your own changes, run `mix format` on your Elixir files and
  `npx prettier --write` on your JavaScript and TypeScript files.

## Hard rules

- **Never write `<ui-` outside `priv/registry/components`.** Examples, docs
  pages, tests and host screens never write a UI SDK tag. Inside a component, a
  `<ui-*>` root is rendered only through `MojaUI.SDK.sdk_root/1`. Only `js/src/`
  imports `@ui-sdk/*`.
- **Never name a product or a customer.** No company, product, customer or person
  name, colour, route, module, e-mail address or text appears anywhere in the
  tree: not in tests, examples, comments, decision records or commit messages.
  Write "the spike" or "an earlier prototype". `scripts/name-gate.sh` checks this.
- **Every visible or announced string is translated.** `dgettext("moja_ui", …)`
  in components, `dgettext("examples", …)` in examples, `dgettext("docs", …)` in
  the docs app. That includes `aria-label`, `sr-only` text, `title` and
  placeholders. Write both the English and Kiswahili part files.
- **Shapes and colours from the registry and the tokens.** No hex value, no
  Tailwind palette colour, no bare `rounded` or `rounded-[…]`, no `ring-ring/50`,
  no physical direction utility (`ml-`, `pl-`, `left-`, `text-left`) where a
  logical one exists.
- **No new dependency** (Hex, npm, Playwright) unless your card names it.
- **A test is trusted only after you have seen it fail.** Break the code briefly,
  watch the test fail, then restore it.
- **A known failure is never reported as done.** Fix it, or say plainly what is
  left.
- Read-only: anything outside this repository that your card names as read-only.

## When you report

List the files you changed, each command you ran with its real result, anything in
the card that was wrong or impossible, and any deviation with the reason.
