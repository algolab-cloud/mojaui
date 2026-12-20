# M2-10: Phase 2 gate (technical)

Date: 20 Dec 2026. Card M2-10. Checked at `c74fa3a`.

The Phase 2 gate of plan 12: every class A and B component is in the registry
with a test in both languages, an example and no serious axe finding; lint is
clean; the fresh install passes with every component. Nothing was pushed or
published, and no CI run is part of this record. The suites ran on one machine
(macOS, Apple silicon), Firefox and the screenshots in the Playwright container.

## Result

| Check | Command | Result |
|---|---|---|
| Core | `mix check` | exit 0; **257 (12 doctests, 245 tests)** tests (were 229 at the Phase 1 gate); lint clean; registry `--check` current |
| Components | `cd docs && mix precommit` | exit 0; **1199** tests (were 223) |
| Contract and JS build | `cd js && pnpm test`, `pnpm build --check` | **53** tests (were 44), 0 skipped; build current |
| Browser, Chromium | whole suite | **1595 passed, 0 failed, 0 skipped** |
| Browser, WebKit | whole suite at `f9ae377`; only tests and their harness changed since | **1595 passed, 0 failed** |
| Browser, Firefox | whole suite at `780efdc`, then what failed again at `c74fa3a` | **1592 passed, 2 failed, 1 accepted skip; see "Firefox" below for the two** |
| Screenshots | the 148 tests of the changed components, remade and looked at; the other images were not compared again | **148 remade; 1108 images in the repository** |
| Install | `bash scripts/install-check.sh --all` | exit 0 at `780efdc`: 81 components and all 281 examples copied into a fresh app; 24 install tests in Chromium and WebKit, **1497** suite tests in Chromium against the installed components, 12 install tests in Firefox |
| Clean checkout | clone, `deps.get`, `registry.build --check` twice, `pnpm build --check`, docs compile | current each time |
| Name gate | `bash scripts/name-gate.sh` | exit 0; a planted word, in a new file and in a tracked one, gave exit 1 |
| Registry lint | `mix moja_ui.lint --registry` | clean; a planted component gave 5 problems and exit 1 |
| Hook grep | `git grep -nE 'phx-hook="[A-Z]' -- priv/registry` | nothing; a planted one was found |
| Secrets | a script for key shapes, private keys and the values of the `.env` files near the checkout, over the tree and the history since `audit/mojaui-phase-1` | nothing; a planted key and a planted value were found (gitleaks is not installed here) |

## Components covered

81 entries. Class A (51): accordion, alert, aspect_ratio, attachment, avatar,
badge, bar_list, breadcrumb, bubble, button, button_group, card, checkbox,
collapsible, data_list, data_table, empty, field, filter_chip, form (a guide),
funnel_chart, icon, input, input_group, item, kbd, label, list_state, marker,
message, meter, native_select, pagination, panel, progress, radio_group,
scroll_area, segmented, separator, skeleton, slider, spinner, stat, switch,
table, textarea, time_chart, toggle, toolbar, trace, typography.
Class B (10): carousel, chart, code_block, input_otp, message_scroller,
number_input, questionnaire, resizable, sidebar, sonner.
The class C components are in the Phase 3 record. The data components of Phase 4
are in the registry already and were checked with the rest.

## Faults found at this gate, and fixed

- The toolbar laid a select over the search field at 390 px.
- A pie, a donut and a rose were drawn sweeping in, and their baselines showed
  half a chart.
- The bars of a bar list did not start at the same place from row to row.
- The unit of a time chart stood after the legend and read as a series.
- A wide `table` could not be scrolled from the keyboard: it takes `label`.
- A destructive `bubble` had under 4.5:1 contrast in the light theme.
- The form examples showed an error on a field nobody had touched after a lost
  connection.
- The chart's "library is not loaded" text was in no host's template.
  `registry.build` now refuses a text missing from the English part, lists every
  clash between parts at once, and refuses contexts.
- Words with two meanings ("Done", "Line", "Missed", "Answered", "Phone", "Paid")
  have their own English text for each meaning.
- `pagination_link` and `data_list_item` take `current`, as `sidebar` and
  `navigation_menu` do (they took `is_active` and `active`).

`e2e/tests/every_example.spec.ts` now opens every example at 390 px in both
languages, runs axe in both themes, and drops and restores the connection.
`install-check.sh --all` copies every example into the fresh app and runs the
browser suite against the installed components.

## Firefox

Firefox never had one whole run with no failure at this gate. The two that failed
were pages of `input_otp` that took more than 5 s to connect. 100 timed page loads
showed no component slower than another and none that failed to connect: Firefox in
the container now and then opens a socket seconds late on a busy machine. Three
changes to the harness, none to a component: Firefox no longer holds sockets back
after a page is left; the wait for a connected page is 15 s; Firefox's messages
about a socket given up while it opened are not errors of an example. After them
`every_example` and `input_otp` gave 375 passed and 1 failed (such a message), and
the test that failed passed with the 80 others of its kind.

## Open

1. Firefox: the accepted skip in `dropdown_menu.spec.ts` (see the Phase 1 record).
2. A destructive menu item under the pointer is `text-destructive` on a 10 % tint,
   as in shadcn/ui: under 4.5:1 in the light theme. At rest it passes.
3. Matters of taste, not changed: the radar is small; `time_chart` labels are 10 px
   and `chart`'s 12 px; `empty` is a text in `bar_list` and a slot elsewhere;
   `chart` and `time_chart` have no loading state of their own (use `list_state`);
   the tone names of `stat` and `meter` differ.
