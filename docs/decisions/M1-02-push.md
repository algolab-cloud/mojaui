# M1-02: pushing UI SDK events to the server

Date: 19 Dec 2026. Card M1-02 (plan 6.2; card list, inconsistency 15).

## Decision

**`runtime.js` pushes with `liveSocket.execJS/2`, running the `JS.push` that
`sdk_root/1` renders, with the payload merged into the push's `value`.** No
hook is registered, and the host's `app.js` needs nothing beyond the
`import "./moja_ui"` line the installer writes.

How a change reaches the server:

1. `sdk_root/1` turns `on_change` and `on_open_change` into encoded JS
   commands on the wrapper:
   - an event name becomes `JS.push(name)`, or `JS.push(name, target: target)`
     when `target` is set;
   - a `%Phoenix.LiveView.JS{}` is kept as it is (it may hold other commands,
     such as `JS.hide/1`, and its own `target`).

   ```html
   <div id="fruit" data-moja-root="ignore" phx-update="ignore"
        data-moja-on-change='[["push",{"event":"picked","target":"#panel"}]]' …>
   ```

2. UI SDK fires `valuechange`, `checkedchange`, `pressedchange` or
   `openchange` on its element (M0-04, section 3e). These events do not
   bubble, so the runtime listens once per name on `window` in the capture
   phase and finds the nearest `[data-moja-root]` of `event.target`.
3. The events are requests that a listener may cancel. The runtime adds a
   one-time listener on the target, which runs after the element's own
   listeners, and relays only an event that was not cancelled.
4. It dispatches `moja:change` (`detail: {id, value}`) or `moja:open-change`
   (`detail: {id, open}`) on the wrapper, bubbling, for client code.
5. If the wrapper has `data-moja-on-change` (or `data-moja-on-open-change`),
   it parses the commands, merges the payload into the `value` of each `push`
   command, and calls `window.liveSocket.execJS(wrapper, json)`. LiveView runs
   them as if they came from a `phx-click` on the wrapper (the view, the
   target, `loading` and `page_loading` all work as usual).

The server receives:

```elixir
def handle_event("picked", %{"id" => id, "value" => value}, socket)    # on_change
def handle_event("toggled", %{"id" => id, "open" => open?}, socket)    # on_open_change, a boolean
```

`value` is UI SDK's `event.detail.value`: a string or `nil` for a single
choice, a list for `multiple`, a boolean for `checkedchange` and
`pressedchange`. Keys a `%JS{}` push already had in its `value` are kept; `id`
and `value` (or `open`) win over them.

A value the server sets never comes back: the runtime writes it to the
element's property, and a property write fires no UI SDK event (M0-04, 3e).
The runtime test checks that no event fires.

The server-searched combobox (M0-03, M3-03) uses the same path with
`data-moja-on-search`: the runtime pushes `%{"id" => id, "q" => query, "seq" => n}`
after the debounce (`data-moja-debounce`, 200 ms by default).

## Why

| Option | For | Against |
|---|---|---|
| **`liveSocket.execJS` with `JS.push`** (chosen) | Public LiveView API (`LiveSocket.execJS/3`, documented). Nothing for the host to wire. `on_change` takes a `%JS{}` like every other `on_<verb>` (plan D6), with `target`, `loading` and chained commands. One code path for every widget. | Needs the `LiveSocket` instance. The runtime reads `window.liveSocket`, which every generated Phoenix `app.js` sets; if a host removed that line, the runtime warns once in the console (developer-facing English) and pushes nothing. |
| A hook exported by the runtime (`phx-hook="MojaRoot"`) | `this.pushEvent` is the textbook API. | A global hook name, which `CONVENTIONS.md` forbids for components, and a second line in the host's `app.js` (`hooks: {...MojaHooks}`) that the installer would have to patch into `new LiveSocket(…)`. A colocated hook inside `MojaUI.SDK` would need the host to import `phoenix-colocated/moja_ui`, the same problem. |
| `phx-change` only (form-associated elements) | No JavaScript. | Covers value changes of form controls inside a form only. Not open state, not menus or tabs, not controls outside a form. Still works alongside, as M0-03 shows. |

## Two related choices in the same card

- **When UI SDK is defined.** Each widget entry (`js/src/select.js` and so on)
  calls `register("select", () => import("@ui-sdk/web/select"))`. The
  runtime calls the loaders on the first `phx:page-loading-stop`, or at once
  when the page has no LiveView or one has already joined (its container has
  `phx-connected`). This is M0-01's condition 1. The cost: `import()` keeps
  the whole module namespace, so UI SDK's controller exports stay in the
  bundle. Measured with the pin, minified and gzipped, a widget with the
  runtime costs 2.3 to 4.3 KB more than a bare static import
  (`select` 84.5 → 87.1 KB, `dialog` 59.8 → 64.1 KB; the runtime alone is
  2.5 KB).
- **Reconnect.** A rejoin renders the page from a new LiveView process, whose
  form recovery cannot read a custom element's value (M0-03, finding 2). The
  runtime marks every root stale on `phx:page-loading-start` with
  `kind: "initial"` once it has started, ignores `data-moja-value` while
  stale, and on the matching `phx:page-loading-stop` clears the flag in a
  microtask (after the observer has seen the join patch) and dispatches
  `input` on each named element that has a value, so the form's `phx-change`
  sends it again. Without a hook there are no `disconnected`/`reconnected`
  callbacks; the page-loading events are LiveView's public window events and
  bracket every join of the main view.

## How to check it again

```sh
cd js && pnpm install --frozen-lockfile && pnpm test
```

`js/test/runtime.test.mjs` runs `runtime.js` in happy-dom with a fake element:
the push payload and its merge into a `%JS{}`, a cancelled change not relayed,
no event on a server write, the search push and its sequence check, the
rejoin. Each was seen to fail with its guard removed. The browser behaviour
with the real widgets is checked by the component cards' Playwright tests
(M1-07, M1-08, M1-11, M1-12).
