# M0-01: container strategy (`:attrs`)

Date: 19 Dec 2026. Card M0-01. Lab app: `proofs/containers/` (port 4101).
Browser checks: `e2e/proofs/containers.spec.ts`.

## Decision

**`:attrs` holds for every container widget, under four conditions.** No
fallback is needed: dialog, alert-dialog, sheet, drawer, popover, tabs and
command stay class C on UI SDK, with no `phx-update="ignore"`.

1. **UI SDK elements are defined only after the LiveView has joined.** The
   runtime imports or defines the widget modules on the first
   `phx:page-loading-stop`, not when `app.js` loads. A plain
   `import "@ui-sdk/web/dialog"` that runs before connect does not work: see
   "The hazard" below. This was the third remedy on the card's list.
2. **Every part has a stable `id` rendered by the server**, derived from the
   root id (`"#{@id}-content"`). This covers every `<ui-*>` part and every
   native element a part binds (trigger and close buttons, tab buttons).
   Without it UI SDK gives the part a generated id. The next patch removes
   that id. morphdom then treats the element as a different node and replaces
   it, and the new element has no UI SDK state.
3. **The ignore list is plan 6.1's list plus `style`:**
   `["role", "aria-*", "data-*", "tabindex", "popover", "open", "inert", "hidden", "style"]`.
   UI SDK positions popups with inline styles: `anchor-name` on the trigger;
   `position`, `inset`, `position-anchor` and the `--anchor-*` and
   `--available-*` variables on the content; the drawer's `translate` and
   `--drawer-*` variables. Without `style`, the first patch after a popover
   opens drops it to the top-left corner of the viewport in Chromium.
   UI SDK writes `anchor-name` back but not the content's styles. Parts
   therefore take no server-rendered `style`; use classes.
4. **Server-owned state goes on a plain wrapper, not on the `<ui-*>` root.**
   The root ignores every `data-*` attribute, so a `data-moja-open` placed on
   it would be ignored too. The lab uses
   `<div id=… data-lab-open=… data-lab-value=…>` around the root, which is
   what `sdk_root` renders in plan 6.2, minus `phx-update="ignore"`. A
   `MutationObserver` writes those attributes to the element's `open` or
   `value` property. A colocated hook pushes `openchange` and `valuechange`
   back to the server.

Two widget-specific rules came out of the proof:

- **Drawer (and sheet): render `<ui-drawer-viewport>` on the server** around
  `<ui-drawer-content>`. If the markup has none, UI SDK inserts its own
  viewport. The next patch then pulls the content back out of it, and the
  drawer loses its size: `--available-height` and `--available-width` go to
  `0px`. The same probably applies to `<ui-dialog-viewport>` if a dialog
  uses one. The lab dialog does not.
- **Command: the empty message is styled from `data-empty`**
  (`hidden data-empty:block`). UI SDK does not set `hidden` on it.

## The hazard, reproduced

The spike saw LiveView's first patch after connect strip `aria-labelledby`.
The lab reproduces this in full. With UI SDK defined before connect (`/?upgrade=eager`), the join
patch removes **every** attribute UI SDK wrote before connect, on every
widget. Examples: tabs lose `role="tablist"`, `role="tab"`, `aria-selected`,
`aria-controls` and `tabindex`; the tab panels lose `role="tabpanel"` and
`aria-labelledby`; the popover content loses `hidden` and becomes visible.

`phx-mounted` cannot prevent this. It runs at the end of the join patch, after
the patch has already compared the DOM with the server's HTML. Later patches
are protected. The spec test "hazard: UI SDK defined before connect loses its
attributes to the join patch" checks the loss. That test passes while the
loss happens; if a later LiveView or UI SDK version stops the loss, it fails,
and the remedy can be reviewed.

## Remedies tried, in the card's order

| # | Remedy | Result |
|---|---|---|
| 1 | `phx-mounted={JS.ignore_attributes(…)}` on the root as well as the parts | Already present on every root in the first run. **Did not help:** the join patch strips the attributes before any `phx-mounted` runs. |
| 2 | Render the UI SDK-owned attributes on the server with the values UI SDK writes | **Not built.** The first run's diff shows that about 55 attributes across the three widgets would have to be copied from UI SDK's internals (`data-slot`, `data-orientation`, `role="none"` on `ui-tabs-tab`, generated ids, and so on). They would also have to match exactly at join time. That ties every component to undocumented output, which plan 6.4 rules out ("never on `core` internals"), and it would break on every beta. Remedy 3 made it unnecessary. |
| 3 | Delay UI SDK's upgrade until `phx:page-loading-stop` | **Holds**, together with conditions 2 to 4 above, which the first delayed runs showed were needed. This is the decision. |

The card's fallbacks (native `<dialog>` with a hook; trigger and content split
for popover and tabs) were not built, because remedy 3 holds.

## Results per widget

Strategy for all seven: **`:attrs`**, with conditions 1 to 4. Final class:
**C** for all seven, as in plan 4.1.

Local runs on 19 Dec 2026: Chromium 161.0.8219.4 and WebKit 27.2 (Playwright
1.66.1), against LiveView 1.2.18 (Phoenix 1.8.19) and UI SDK `0.1.0-beta.25`.
Firefox could not be run on this machine. Its browser does not launch on this
Mac ("Could not find profile folder", a local Playwright problem with this
macOS version). It is to be run in CI.

| Widget | UI SDK element | Strategy | Chromium | WebKit | Firefox | Final class | Evidence |
|---|---|---|---|---|---|---|---|
| dialog | `ui-dialog` | `:attrs` | pass | pass | CI only | C | open across re-render, `push_patch`, reconnect and navigation; live form, caret and stream inside; focus trap; Escape returns focus; server opens and closes it |
| alert-dialog | `ui-alert-dialog` | `:attrs` | pass | pass | CI only | C | open across re-render, `push_patch`, reconnect and navigation (`role="alertdialog"`, `aria-labelledby`) |
| sheet | `ui-drawer` with `side` | `:attrs`, with a server-rendered viewport | pass (as drawer) | pass (as drawer) | CI only | C | Tested as the drawer from the bottom edge. A side sheet is the same element with `side="end"`; the side edge was not run separately. M3-02 must cover it |
| drawer | `ui-drawer` | `:attrs`, with a server-rendered viewport | pass | pass | CI only | C | open across re-render, `push_patch`, reconnect and navigation; the viewport stays around the content |
| popover | `ui-popover` | `:attrs`, with `style` in the ignore list | pass | pass | CI only | C | open across re-render, `push_patch`, reconnect and navigation; stays anchored under its trigger; Escape returns focus; server opens and closes it |
| tabs | `ui-tabs` | `:attrs` | pass | pass | CI only | C | selected tab across re-render, `push_patch`, reconnect and navigation; the server selects a tab; a user's selection reaches the server |
| command | `ui-command` | `:attrs` | pass | pass | CI only | C | filtered state (`hidden` on items, `aria-activedescendant`) across re-render, `push_patch`, reconnect and navigation |

Spec run, each engine: `12 passed` in Chromium and in WebKit. Firefox:
`12 failed`, all at browser launch. With `--repeat-each=3 --workers=3`:
`36 passed` in Chromium and in WebKit.

### What the spec checks

A "snapshot" maps each part to the attributes UI SDK owns on it (the ignore
list). Snapshots are compared exactly, after UI SDK's numbered anchor names
are normalised (`--ui-anchor-N`).

1. Closed, all widgets: the snapshot after UI SDK upgrades equals the one after
   the timer's patches, a server re-render, a `push_patch`, a forced reconnect
   (`liveSocket.disconnect(); liveSocket.connect()`, checked to remount), and
   live navigation away and back.
2. Open (dialog, alert-dialog, drawer, popover, command, tabs), with a
   counter on every part so that every part is patched each time: the same
   sequence with the widget open. After navigating back, opening it again
   gives the same snapshot. A sanity check that UI SDK really upgraded the
   parts guards against a vacuous pass.
3. In the open dialog: typing keeps focus and the caret across timer patches
   (it inserts at the start). Validation errors appear and disappear. The
   streamed rows keep arriving.
4. Focus stays in the dialog for 8 Tabs and 4 Shift+Tabs and across a server
   re-render; Escape closes the dialog and focuses the trigger. Escape on the
   popover focuses its trigger.
5. The server opens and closes the dialog and the popover, and selects a tab,
   by changing `data-lab-open` or `data-lab-value` on the wrapper. The user's
   own changes reach the server.

The widget state is kept in the URL, so that a reconnect, which mounts the
LiveView again, comes back with the widget still open.

### The spec can fail

- With `phx-mounted` removed from one part (`ui-tabs-panel` "account"), 2
  tests fail: the panel loses `role`, `aria-labelledby` and `data-*` on the
  first timer patch, and it stays visible next to the selected panel. The
  part was restored afterwards.
- With `style` removed from the ignore list, the popover test fails: the
  popover is no longer below its trigger.
- Without the server-rendered `<ui-drawer-viewport>`, the drawer test fails:
  `--available-height` changes from `720px` to `0px` on the first timer patch.

## What this means for later cards

- **M1-02 (`sdk_root`, `runtime.js`).**
  - `part_attrs/0` returns the ignore list above, with `style` included.
  - `runtime.js` defines or imports the widget modules after the first
    `phx:page-loading-stop`. M0-02 decides how the JavaScript ships. If the
    host writes static `import "moja_ui/dialog"` lines, those modules must not
    call `customElements.define` on import; they hand the definition to the
    runtime, or the runtime loads them with `import()`.
  - `sdk_root` with `strategy="attrs"` renders the plain wrapper that carries
    `data-moja-open`, `data-moja-value` and `data-moja-items`.
  - Every part id is derived from the root id.
- **Leaf widgets behind `:ignore`** are not affected by the join patch
  (LiveView does not look inside an ignored element). Delaying the
  definition does no harm to them.
- **Before connect** (the dead render), class C widgets are inert, because
  their elements are not defined yet. That matches the rest of a LiveView
  page, where `phx-*` bindings also wait for the connection.
- **Not tested here:** a nested or sticky LiveView (`live_render`) joining
  after the main view. If its widgets upgrade before that child view joins,
  its join patch could strip them. The runtime should wait for the child's
  own join, or M1-02 should test the case.

## How to check it again

```sh
cd proofs/containers && mix deps.get && mix compile --warnings-as-errors
PORT=4101 mix phx.server &          # the lab app
cd ../../e2e
E2E_BASE_URL=http://localhost:4101 npx playwright test -c proofs containers.spec.ts --browser=all
```

`e2e/playwright.config.ts` sets `testDir: "./tests"`. Until a later change to
that config also matches `proofs/`, the file runs with `-c proofs`. With that
option there is no config file, so the spec takes its `baseURL` from
`E2E_BASE_URL` itself, and `--browser=all` stands in for the three projects.

On this machine the downloaded Tailwind binary
(`_build/tailwind-macos-arm64-4.3.0`) was killed at launch with exit 137 (code
signature). Re-signing the proof app's own copy with `codesign --force -s -`
fixed it.
