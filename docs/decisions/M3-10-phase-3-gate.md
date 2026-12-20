# M3-10: Phase 3 gate (technical)

Date: 20 Dec 2026. Card M3-10. Checked at `c74fa3a`. The commands, counts and
scans of the whole protocol are in `M2-10-phase-2-gate.md`; they were run once for
both gates.

## Components covered

Class C (20): alert_dialog, calendar, combobox, command, context_menu,
date_picker, date_range_filter, dialog, drawer, dropdown_menu,
dropdown_menu_extras, hover_card, menubar, navigation_menu, popover, select,
sheet, tabs, toggle_group, tooltip. They use 18 widgets. Each has a browser spec
for its keys, for a server patch while it is open, and for a value or open state
set by the server with no event sent back.

## Contract

`js/src/sdk-contract.json` has an entry for each of the 18 widgets, and
`pnpm test` compares it with the pinned UI SDK (`0.1.0-beta.25`).

## Sizes

Minified, gzip level 9, 1 kB = 1000 bytes. Alone, with UI SDK's core inside:

| Widget | Alone |
|---|---|
| alert_dialog | 48.8 kB |
| calendar | 37.2 kB |
| combobox | 91.5 kB |
| command | 44.7 kB |
| context_menu | 78.8 kB |
| date_picker | 82.7 kB |
| dialog | 64.4 kB |
| drawer | 65.8 kB |
| hover_card | 47.6 kB |
| menu | 78.3 kB |
| menu_extras | 78.8 kB |
| menubar | 82.5 kB |
| navigation_menu | 51.7 kB |
| popover | 67.9 kB |
| select | 87.3 kB |
| tabs | 34.1 kB |
| toggle_group | 29.8 kB |
| tooltip | 50.3 kB |

| Every widget | Size |
|---|---|
| One bundle, which is what a host's esbuild ships | **159.6 kB** (limit 180) |
| The 59 shipped files, each compressed on its own | 182.7 kB (178.3 KiB) |

The 179.1 reported before this gate was the second measure in KiB. The budget is
about what a page loads, so the first one counts, as in M0-04. It is now a test
(`js/test/build.test.mjs`), seen to fail with a lower limit. Nearly all of it is
UI SDK's shared core (about 86 kB in one chunk), which every widget needs; our own
code is about 12 kB. There is nothing to load later that would help a page that
uses one widget.

## Faults found at this gate, and fixed

- `date_range_filter`: after a lost connection LiveView's form recovery cannot read
  UI SDK's controls, and this form has no others, so the host's handler got params
  without `date_range` and crashed. The form opts out of that first push; the
  controls send their values themselves. The forms guide and `select` say when a
  host's own form needs the same.
- `date_range_filter` takes a JS command for `on_change` and global attributes.

## Open

**No screen reader was used.** Roles, names and focus were checked with axe and by
tests, not by listening. The audit of five widgets by hand with a keyboard and a
screen reader (VoiceOver in Safari, NVDA or Orca in Firefox) is still to be done,
from the tag `audit/mojaui-phase-3`.
