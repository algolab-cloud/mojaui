# G1-01: mojaui for Go, a pilot

Date: 2 Jan 2027. G1-02 goes on from here. Replaced there: `moja.Action` and the request on an element of its own,
`HX-Trigger` as the way back, and "no morphing swaps".

## The question

Can a Go app have the components of mojaui, without LiveView? The doubtful part was the widgets of UI SDK: their
script was written for LiveView's patches, and htmx replaces parts of the page instead.

## Decision

**templ for the markup, htmx for the requests, and one Go module as dependency (templ).** The pilot has six components:
`button`, `input`, `field`, `card`, `dialog` and `select`, with the `label` and `icon` they use. It is in `go/`. The
rest waits until names and attributes are settled, because from then on a change to a component is made twice.

## What was found

| Question | Answer |
|---|---|
| Does `runtime.js` need LiveView? | No. Without one on the page it starts at once. Only its pushes need a socket. It is used unchanged |
| How does a change reach the server? | The runtime already sends `moja:change` and `moja:open-change` up the page. htmx starts a request on them, and `moja/htmx.js` adds the payload |
| How does the server close a dialog? | With htmx's `HX-Trigger` header, which fires the runtime's `moja:close` on it. No script of ours |
| Does an open dialog survive an answer? | Yes, when what is inside it is replaced. Focus and its trap hold |
| Does a select survive one? | It is replaced with its form. Value and focus are kept: htmx gives the focus back by `id`, and every part has one |
| Is anything lost when an answer arrives while the person types? | It was: the field was drawn with the older text. `moja/htmx.js` now keeps what was typed after the request left, as LiveView does for the field in use. A choice in a select is not kept |
| Is a new form usable at once? | It was not. htmx connects new content 20 ms after it is on the page, and a form sent in that time loaded a new page. `moja/htmx.js` sets that delay to 0. An app that needs it for a CSS transition asks for it with `settle:20ms` in `hx-swap` |
| The Back button? | htmx restores the HTML as it was left. The select then showed a choice that it no longer held. `moja/htmx.js` turns that copy off, so the page comes from the server |

## Choices

- **The request of a widget is on an element of its own** inside the wrapper, not on the wrapper: htmx hands `hx-target`
  and `hx-swap` down, so a form in a dialog would have got the dialog's. It hears only its own widget
  (`target:[data-moja-id='…']`), for the events of a select in a dialog pass the dialog too.
- **Our own class merge** (`moja/cn.go`, `moja/tailwind.go`). `tailwind-merge-go` 0.2.3 was tried first. It knows Tailwind
  3, and it writes the classes in a random order, so merging twice let the wrong class win: an `underline` input lost
  its `border-t-0` in some runs.
- **Two editions, one result.** `go/parity/export.exs` renders cases with the real LiveView components, and the Go test
  compares elements, attributes, classes and texts. When an Elixir component changes, export again and the Go test names
  what is left to do.
- **`<ui-*>` tags are written in `go/ui`**, beside `priv/registry/components`. The rule is the same: only in a component,
  and only inside the wrapper (`moja.Root`).

## Not in the pilot

- `hover="light"` of `card`, which has a LiveView hook.
- Morphing swaps (idiomorph). They would take away the attributes that UI SDK wrote.
- A command that copies components into an app, and a release.
- CI: no workflow runs the Go tests yet.

## How to check it again

```sh
cd go && go test ./...
cd docs && mix run --no-start ../go/parity/export.exs --check
cd e2e && npx playwright test -c playwright.go.config.ts
```
