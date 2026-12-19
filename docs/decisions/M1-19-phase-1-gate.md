# M1-19: Phase 1 gate (technical)

Date: 19 Dec 2026. Card M1-19. Base: `7c12f7d` (wave 1.4).

The Phase 1 gate of plan 12, without the release line: nothing is pushed or
published, and no CI run is part of this record. Every command below was run on
the supervisor's machine (macOS, Apple silicon), with Firefox and the
screenshots in the Playwright container (`scripts/e2e-docker.sh`, Docker
through Kiri). Build root `_build_M1-19`, docs app on port 4119.

## Result

| Check | Command | Result |
|---|---|---|
| Core (8.1) | `mix check` | exit 0; **229** tests (11 doctests, 218 tests), was 226; lint clean; registry `--check` current |
| Components (8.2) | `cd docs && mix precommit` | exit 0; **223** tests |
| Contract (8.5) | `cd js && pnpm test` | exit 0; **44** tests, 0 skipped |
| JS build | `cd js && pnpm build --check` | `priv/static/moja_ui is current` |
| Registry | `mix moja_ui.registry.build` | nothing to change |
| Behaviour (8.3), Chromium | `npx playwright test --project=chromium --project=webkit` (Mac) | **143** passed, 0 skipped |
| Behaviour (8.3), WebKit | same run | **143** passed, 0 skipped |
| Behaviour (8.3), Firefox | `scripts/e2e-docker.sh --project=firefox` (container, linux/arm64) | **142** passed, **1 skipped** (see open issue 1) |
| Screenshots (8.6) | `scripts/e2e-docker.sh --project='visual-*'` (container, linux/amd64) | **128** passed against the new baselines |
| Install (8.4) | `bash scripts/install-check.sh` | exit 0: no-node build, 5 app tests, install spec 16 (Chromium, WebKit) + 8 (Firefox, container) |
| Name gate (8.7) | `bash scripts/name-gate.sh` | exit 0; a planted word in a scratch file made it print the hit and exit 1 |
| Registry lint | `mix moja_ui.lint --registry` | clean; a planted component (bare `rounded`, palette colour, global hook, bare text) gave 4 problems and exit 1 |
| Hook grep | `git grep -nE 'phx-hook="[A-Z]' -- priv/registry` | nothing; a planted `phx-hook="Foo"` was found |
| Secrets and identity | grep (gitleaks is not installed here) | clean, see below |
| Proofs deleted | `ls proofs` | `No such file or directory` |

The Playwright total in the container image for the whole suite is 557 tests
(three engines and the four visual projects). Running all of it in one amd64
container takes hours on this machine (one worker under emulation), so the gate
ran Chromium and WebKit on the Mac, Firefox in the native arm64 container and
the visual projects in the amd64 container, which is the CI runner's platform.

## Screenshot baselines

`e2e/tests/visual.spec.ts` shoots every example of the six components at rest
(button 5, input 3, field 3, label 1, select 5, dropdown_menu 5, dialog 5,
tooltip 3: 30 examples) in `visual-light-1440`, `visual-dark-1440`,
`visual-light-390` and `visual-dark-390`. With the two earlier visual tests (the
home page, the select open and closed) that is 132 PNG files, 1.9 MB, in
`e2e/__screenshots__/`. Made with
`scripts/e2e-docker.sh --project='visual-*' --update-snapshots` on linux/amd64.
A baseline swapped for another example's image made its test fail (8520 pixels
differ), then was restored.

`.github/workflows/ci.yml`: the `visual` job no longer has
`continue-on-error: true`, so a screenshot difference fails the run. Nothing ran
the workflow.

## Sizes

From `priv/static/moja_ui/manifest.json`, written into `registry.json`
(`js_gz_kb`) by `mix moja_ui.registry.build`, and as installed by
`install-check.sh`:

| Component | Class | Copied `.ex` | Widget JS, gzipped |
|---|---|---|---|
| button | A | 8.1 kB | none |
| input | A | 4.8 kB | none |
| select | C | 14.9 kB | select 87.1 kB |
| dropdown-menu | C | 12.3 kB | menu 78.1 kB |
| dialog | C | 11.7 kB | dialog 64.1 kB |
| tooltip | C | 6.2 kB | tooltip 50 kB |

The fresh app's bundle with all four widgets and LiveView: 779.5 kB, 200.9 kB
gzipped. The widgets share one UI SDK core, so the total is less than the sum.

## The six docs pages

`/components/{button,input,select,dropdown_menu,dialog,tooltip}`, read in
`?locale=en` and `?locale=sw`, light and dark, at 1440 px: `<html lang>` and
`data-theme` follow the switch, no console error. The `sw` pages read in
Kiswahili throughout; the only English left is the APG pattern's name
("Select-Only Combobox"), a proper name.

## Installer fixes (open items from M1-18)

- `mix moja_ui.add dropdown-menu` now means `dropdown_menu`: a name the
  registry does not have as given has its dashes read as underscores. Test: "a
  dashed name is the registry's snake-case name".
- When the components are translated into a locale the app has no
  `priv/gettext/<locale>` folder for, `add` prints one line naming the folder to
  create (`MojaUI.Installer.PoMerge.missing_locales/3`); it creates nothing.
  `en` never needs it (the library's English `msgstr` are empty). Tests: "a
  locale the host has no folder for is named, and not created", "no locale hint
  when the host has the folder, or the component has no text". Both new tests
  failed with the change reverted.
- `scripts/install-check.sh` now types `dropdown-menu`, checks that `add`
  printed the `sw` hint, creates `priv/gettext/sw/LC_MESSAGES` as the hint says
  (a documented step, 4b), runs `add` again and checks that "Funga" reached the
  app's `sw` file. The install spec still asserts "Funga" on the dialog's close
  button. New variable `INSTALL_DOCKER_IMAGE`, so an arm64 run has its own image
  tag.

## Files changed

Card files: `CHANGELOG.md`, this record, `e2e/__screenshots__/**` (new),
`proofs/` (deleted, 148 tracked files). The generated files did not change. No
`js/src/contract/*.json` or `priv/registry/components/*.json` needed a fix.

Added by the supervisor to this card: `.github/workflows/ci.yml` (visual job
required), `lib/mix/tasks/moja_ui.add.ex`, `lib/moja_ui/installer/po_merge.ex`,
`test/mix/tasks/moja_ui.add_test.exs`, `scripts/install-check.sh`.

Outside the card, needing a decision line:

- `e2e/tests/visual.spec.ts` (new). The card asks for baselines of every example,
  but only two `@visual` tests existed; the baselines need a spec that shoots
  them.
- `e2e/tests/select.spec.ts`: one line in "the list stays open across two server
  ticks". The test read the focused option right after ArrowDown, before focus
  had moved, and failed once in a full Chromium run (40 of 40 alone). It now
  waits for an option to have focus first.

## Secrets and identity scan

gitleaks is not installed on this machine, so the tree was searched with
`git grep --untracked` for e-mail addresses, AWS, GitHub, Slack and OpenAI key
shapes, private keys, `HEX_API_KEY`, `FLY_API_TOKEN`, personal and host names,
home-directory paths and `secrets.` in `.github`. A planted key and address were
found. Hits: test data (`a@b.co`, `jina@mfano.com`), and the docs app's
`phx.new` dev and test `secret_key_base` and signing salts (local-only defaults;
production reads `SECRET_KEY_BASE` from the environment). No workflow uses a
secret.

## Open issues

1. **Firefox: 1 skipped.** `dropdown_menu.spec.ts`, "reopening with ArrowDown
   right after Escape focuses the first item", is `test.fixme` in Firefox for a
   UI SDK `0.1.0-beta.25` bug (focus stays on the button). With the fixme
   removed it passed 5 of 5 alone but failed 3 of 10 under load in the
   container, so the bug is real and the skip stays. The card's "0 skipped" is
   not met for Firefox; it needs a decision (accept until a UI SDK update, or
   work around it in `menu.js`).
2. **Version.** `mix.exs` still says `0.0.0-dev` (and so does `manifest.json`).
   The tag `v0.1.0-alpha.1` will point at a tree that calls itself `0.0.0-dev`.
   `mix.exs` is not a file of this card.
3. **Stale mentions of `proofs/`.** `AGENTS.md` (repository layout) and
   `e2e/playwright.config.ts` (the `E2E_BASE_URL` branch) still describe the
   proof apps, and `e2e/proofs/*.spec.ts` stay with nothing to run against. The
   decision records keep their commands; the apps are in git history at
   `7c12f7d`.
4. **Docs rendering.** On the component pages the moduledoc's code samples
   show as plain paragraphs, not code blocks, and the dialog page's "Opening and
   closing" list breaks its items across lines. Slot tables have an empty
   "Attributes" column.
5. **Small things.** A type warning in `test/moja_ui_test.exs:19`
   (`sdk_version() == nil`) and the "files do not match `:test_load_filters`"
   warning for `test/fixtures/host_app` in `mix check`;
   `e2e/tests/button.spec.ts` is not Prettier-clean; the docs app's own
   `core_components.ex` uses `ml-1`; `moja_ui.lint` does not flag physical
   direction utilities (`ml-2` passed it); plan 9 says the registry is served at
   `/r/registry.json`, the docs app serves `/registry.json`; `diff`, `update`
   and `doctor` do not take dashed names yet.
6. **Load.** Under emulation, with other jobs in the container at the same
   time, the Firefox install spec timed out twice (30 s). Run container jobs
   one at a time, Firefox on linux/arm64.

## Next

The supervisor tags `audit/mojaui-phase-1` and `v0.1.0-alpha.1` in the private
repository; Fable audits the six APIs against plan 5.
## Decision (supervisor, 19 Dec 2026)
- Firefox fixme in dropdown_menu.spec.ts (UI SDK beta.25: reopen with ArrowDown right after Escape) accepted as a known upstream bug; revisit on the next UI SDK upgrade (M7-02). Gate passes with this one documented skip.
- e2e/tests/visual.spec.ts and the select.spec.ts focus-wait line accepted.
- Version set to 0.1.0-alpha.1 in mix.exs (manifest rebuilt) so the tag matches the tree.
