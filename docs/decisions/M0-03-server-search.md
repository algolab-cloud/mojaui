# M0-03: server-searched combobox

**Decision.** A server-searched combobox works behind `phx-update="ignore"`
with three pieces: a hook that pushes the query (debounced, with a sequence
number), a reply written by the server as one JSON `data-moja-items` attribute
on the wrapper, and a `MutationObserver` (the seed of `js/src/runtime.js`) that
writes the reply to the element's `items` property and drops any reply older
than the last one it applied. Two more rules came out of the proof and are
part of the protocol: the query input's own `input`/`change` events are
stopped at the wrapper, and the element re-sends its value after a reconnect
because LiveView's form recovery cannot read a custom element's value.

M1-02 (`runtime.js`) and M3-03 (`combobox`) build on this record.

## Versions

| | |
|---|---|
| UI SDK | `@ui-sdk/web` and `@ui-sdk/core` `0.1.0-beta.25` (the pin) |
| Phoenix / LiveView | 1.8.19 / 1.2.18 |
| Playwright | 1.66.1: Chromium 161.0.8219.4, WebKit 27.2 |
| Lab app | `proofs/combobox/` on port 4103 |

## The protocol

Markup (rendered by the server; everything inside the wrapper is fixed after
mount):

```heex
<form id="person-form" phx-change="validate" phx-submit="save">
  <div id="person-cb" phx-update="ignore" phx-hook=".ServerSearch"
       data-moja-root
       data-moja-value={@value}
       data-moja-value-label={@value_label}
       data-moja-items={@payload}
       data-moja-text={@texts}
       data-moja-search="search"
       data-moja-debounce="200">
    <ui-combobox data-moja-el name="person" filter="false" default-value={@value}>
      <ui-combobox-label>…</ui-combobox-label>
      <ui-combobox-input><input placeholder={dgettext(…)} /></ui-combobox-input>
      <ui-combobox-content hidden>
        <ui-combobox-empty>{dgettext("moja_ui", "No results")}</ui-combobox-empty>
        <ui-combobox-list></ui-combobox-list>
      </ui-combobox-content>
      <template><ui-combobox-item class="…"></ui-combobox-item></template>
    </ui-combobox>
  </div>
</form>
```

| Name | Where | Direction | Meaning |
|---|---|---|---|
| `data-moja-root` | wrapper | – | Marks a root the runtime watches. |
| `data-moja-el` | the `<ui-combobox>` | – | The element the runtime writes properties to. |
| `data-moja-value` | wrapper | server → client | Selected value. Written to `el.value` only when it differs. A property write fires no UI SDK event, so nothing is echoed. Absent means `null`. |
| `data-moja-value-label` | wrapper | server → client | The label of `data-moja-value`. The runtime keeps a value → label map (filled from this and from every item it receives) and sets `el.itemToLabel` to read it, so a value whose item is not in the current results still shows its label. Processed before `data-moja-value` in the same mutation batch. |
| `data-moja-items` | wrapper | server → client | `{"seq": n, "items": [{"value": "p-0001", "label": "Amani Mushi"}, …]}`. One attribute, so the sequence number and the items can never be applied from two different patches. Items use UI SDK's `ListData` shape (`value`, `label`, optional `keywords`, `disabled`, groups). |
| `data-moja-text` | wrapper | server → client | `{"results": "{count} results", "one_result": …, "no_results": …, "loading": …}`, all from `dgettext("moja_ui", …)`. The runtime sets `el.announcement` from it, so the count UI SDK announces after typing pauses is in the page's language. `{count}` is replaced on the client (the `dgettext` call passes `count: "{count}"` so Gettext leaves a placeholder). |
| `data-moja-search` | wrapper | – | The event name the hook pushes (`on_search` in M3-03). |
| `data-moja-debounce` | wrapper | – | Debounce in ms; 200 by default. |
| `filter="false"` | element | – | UI SDK must not filter again: the server already did. |
| `status` | element | client only | `loading` from the first keystroke until the reply for the newest `seq` is applied, then `idle`. UI SDK sets `aria-busy` on the list and `data-loading` on the empty part while loading. |

Client → server:

- **Search.** The hook listens to `querychange` on the element. It ignores
  `detail.composing === true` (IME) and any `reason` other than
  `input-change` (choosing an item also changes the query to the item's label;
  that must not search). After 200 ms without typing it increments
  `state.sent` and pushes `search` with `%{"q" => query, "seq" => n}`.
- **Value.** Nothing extra: `<ui-combobox name="person">` is form-associated,
  so choosing an item fires a native `input` on the element and the form's
  `phx-change` sends `%{"person" => value}`. `phx-submit` receives it the same
  way. A cleared value is absent from the form data; the server treats
  `_target == ["person"]` with no `person` key as `nil`.

Server:

- `handle_event("search", %{"q" => q, "seq" => seq})` searches and assigns the
  JSON envelope with the **client's** `seq` echoed back. The server keeps no
  sequence of its own. In the proof the reply is delayed with
  `Process.send_after/3` (random 0–600 ms, or a fixed cycle from
  `?delays=1600,1200,800,400,0`) so replies arrive out of order.

The sequence check (runtime):

```js
const seq = Number(payload.seq ?? 0)
if (seq < st.applied) { st.dropped += 1; return }  // older than the last applied
st.applied = seq
el.items = payload.items
if (seq >= st.sent) el.setAttribute("status", "idle")
```

A reply for an older query that arrives before the newest one is still
applied (it is newer than anything shown); the newest reply then replaces it,
and any older reply that lands later is dropped. The list therefore always
ends on the results for the last query typed.

## Two findings M1-02 must carry

1. **The query input leaks into `phx-change`.** The `<input>` inside
   `<ui-combobox-input>` has no `name`, but LiveView still sends the form's
   `phx-change` for its `input` and `change` events (`_target: ["undefined"]`),
   one push per keystroke. The hook stops `input` and `change` events whose
   target is an `<input>` inside the element at the wrapper. UI SDK's own
   listeners sit below the wrapper and are unaffected; the element's own
   `input` (a chosen value) is not stopped.
2. **Form recovery loses the value on reconnect.** LiveView recovers forms by
   cloning them (`form.cloneNode(true)`, `view.ts` `getFormsForRecovery`) and
   serialising the clone. A cloned `<ui-combobox>` is a fresh element with no
   value, so the recovery push carries no `person`; the new LiveView process
   renders `data-moja-value` empty and the observer would clear the user's
   choice. Fix: the hook's `disconnected()` marks the root stale; while stale
   the runtime ignores `data-moja-value`; `reconnected()` (called after the
   join patch, inside the same task) clears the flag in a microtask queued
   after the observer's, then dispatches `input` on the element so the form's
   `phx-change` re-sends the value. Without this the reconnect test fails in
   both engines (`#server-value` stays empty).

Also seen: the `<ui-combobox-empty>` part is always in the DOM and shows while
`data-empty` is present. A class like `block` overrides that; use
`hidden data-empty:not-data-loading:block`.

## Evidence

Spec: `e2e/proofs/combobox.spec.ts`, 7 tests:

| Test | Checks |
|---|---|
| random delays | fast burst then slow typing (`ama` + `ni m`, ≥ 4 searches); once every search is answered, every option contains the last query and `applied == sent` |
| reverse order | `?delays=1600,1200,800,400,0`: every older reply lands after a newer one; the list shows only `neema` results, before and after the stale replies land; `dropped > 0` |
| APG keys | `role=combobox`, `aria-autocomplete=list`, `aria-labelledby`, `aria-controls`, `aria-expanded`; ArrowDown/ArrowDown/ArrowUp move `aria-activedescendant` with focus kept in the input; Enter chooses, closes, value reaches the server; typing reopens; Escape closes and restores the chosen label |
| form submit | a clicked option is in `phx-submit`'s params |
| server-set value | the server sets `p-0042`; the input shows its label (an item never in the list) and `el.value === "p-0042"`; `validate` pushes and value-change pushes stay the same |
| reconnect | `liveSocket.disconnect(); liveSocket.connect()` after a choice: the server learns the value again, the input keeps the label |
| empty result | `?locale=sw`: "Hakuna matokeo" from the server; no "No results" on the page; the result count is announced as "Matokeo 50", not "50 results" |

Runs (lab app on 4103, from `e2e/`):

```
E2E_BASE_URL=http://localhost:4103 ./node_modules/.bin/playwright test \
  --config=../proofs/combobox/playwright.config.ts \
  --project=chromium --project=webkit --repeat-each=10
Running 140 tests using 5 workers
  140 passed (1.1m)
```

| Engine | Result |
|---|---|
| Chromium 161 | 70/70 (7 tests × 10) |
| WebKit 27.2 | 70/70 |
| Firefox | **Not run locally, CI only.** Playwright's Firefox does not start on the development Mac ("Could not find profile folder"), a machine problem outside this card. The CI `e2e` job must run this spec in Firefox before the Phase 0 gate. |

Seen to fail (each change made, run, then put back):

| Change | Result |
|---|---|
| Sequence check removed (`if (seq < st.applied)` disabled) | reverse-order test fails 3/3 in Chromium and 3/3 in WebKit (the list shows `amani mushi`, the results for `n`, after typing `neema`); the random-delay test also failed once in WebKit in 3 runs |
| Stale guard removed (`if (st.stale) return` disabled) | reconnect test fails in Chromium and WebKit (`#server-value` empty) |
| Runtime dispatches `input` after writing `value` | server-set test fails (value-change pushes 0 → 1) |
| `el.announcement` not set | empty-result test fails: announcer reads "50 results" |
| `name="person"` removed | APG and submit tests fail (server never gets the value) |

## How to run it again

```
cd proofs/combobox && mix deps.get && mix assets.setup && mix compile --warnings-as-errors
PORT=4103 mix phx.server        # or just mix phx.server: 4103 is the default here
cd ../../e2e && E2E_BASE_URL=http://localhost:4103 ./node_modules/.bin/playwright test \
  --config=../proofs/combobox/playwright.config.ts --repeat-each=10
```

`proofs/combobox/playwright.config.ts` exists because `e2e/playwright.config.ts`
sets `testDir: "./tests"`, so `npx playwright test proofs/combobox.spec.ts`
finds no test. Run the binary directly or with `npx --`: plain `npx` takes
`-c`, `--config` and `--project` as its own options.

On this Mac the downloaded Tailwind binary
(`_build/tailwind-macos-arm64-4.3.0`) was killed at start (exit 137) until it
was re-signed with `codesign --force -s -`. This is a machine problem, not a
proof result.
