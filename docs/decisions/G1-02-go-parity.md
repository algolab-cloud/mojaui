# G1-02: all of mojaui for Go

Date: 2 Jan 2027. It goes on from G1-01 and replaces some of its choices.

## The question

The pilot had six components, each with an htmx solution of its own. Can every component have a Go edition that looks
and behaves the same, without writing 160 of them twice?

## Decision

**The Go components write the markup of LiveView, with its `phx-*` attributes, and a small layer over htmx gives those
attributes the same meaning.** So the scripts inside the components, the widgets of UI SDK, the stylesheet, the texts and
the browser tests are the LiveView edition's own files. What is written twice is the markup alone, and a test compares it.

| Part | Where |
|---|---|
| A click, a change, a key, a submit; debounce and throttle | `moja/js/bindings.js` |
| The commands (`push`, `focus`, `show`, `add_class` …). `moja.JS` writes them in Go | `moja/js/commands.js` |
| `hx-swap="patch"`: an answer changes the page in place. Elements are matched by id; the field in use, open widgets, ignored parts and streams stay | `moja/js/patch.js`, `keep.js` |
| `phx-hook`: the scripts of the components, taken out of the `.ex` files by `go generate ./moja` | `moja/js/hooks.js`, `hooks/` |
| Files: chosen, sent in pieces, drawn by the server | `moja/js/uploads.js`, `moja/upload.go` |

The layer needs no package. htmx still sends every request, so an app's own `hx-*` attributes, extensions and headers
work beside it.

## Choices

- **Requests for one target wait for each other**, so that answers come in the order of the presses, as over a socket.
- **The server speaks back in a header of our own**, `Moja-Trigger`, with the same commands. `HX-Trigger` of the pilot
  could only fire events.
- **Our own patch and not idiomorph.** It has to know what the browser owns: the attributes a widget wrote, a
  `phx-update="ignore"`, a class that a command added. That is most of the work, and a package does not do it.
- **A file goes in pieces, one request each.** The server then refuses a file before it arrives, and every answer draws the
  progress. `moja.Receive` reads no request larger than one piece.
- **Parity by the registry's own examples.** `go/parity/export.exs` renders the examples of the docs site and hand-written
  cases with the real LiveView components. The Go test compares elements, attributes, classes, ids and texts. The export
  is the same each time: attributes are sorted and random ids are replaced.
- **Every component and every example is ported**, 165 components with all attributes and slots. The repository keeps the
  golden files of the examples that a browser test opens or that come first, and `internal/check -all` compares the
  rest against LiveView on the spot.
- **The address of an event is relative**: `moja.Post("save")` goes to `save` beside the page.

- **The module holds all that an app needs.** Go fetches the folder `go/` alone, so `go generate ./moja` copies the built
  widgets and the theme into it, and htmx is in `moja/js/vendor/`. `cmd/moja` writes the theme and a list of the
  components' classes into the app, because Tailwind reads files and the module is in Go's cache, at another place on each
  computer.

- **The docs site shows both.** A component page has the code and the reference of LiveView and of Go, and a choice that
  stays. `go/internal/site` takes each example out of the demo as a file that builds alone, with plain texts, and reads
  the props from the Go code. What no Go comment says is taken from the attribute of the same name, unless it speaks of
  LiveView.

## Known differences

| Difference | Why |
|---|---|
| After a lost connection nothing is replayed, and there is no "reconnecting" state | There is no connection. A request that fails is one that failed |
| Nothing comes from the server unasked | The same. A page asks again (`hx-trigger="every 10s"`) or uses htmx's own extension for server-sent events |
| A change sends the part anew, not only what differs | LiveView remembers what it has sent. The Go server keeps nothing between requests; the browser applies only the difference |
| Of two icon sizes on one element the later one wins | In the LiveView edition both stay, because its class merge does not read that selector |
| A mistake in the props is an error from `Render`, not an exception | Go's way |

## How to check it again

```sh
cd go && go test ./... && go generate ./moja ./ui && go run ./internal/site && git diff --exit-code -- . ../docs/priv/go
cd docs && mix run --no-start ../go/parity/export.exs --check
cd e2e && npx playwright test -c playwright.go.config.ts
```
