# mojaui for Go

The components of mojaui for [templ](https://templ.guide) and [htmx](https://htmx.org). They write the same HTML as the
LiveView edition and use its stylesheet, widgets, scripts and texts. Nothing is released, and names may change.

```go
templ orderForm(errs map[string][]string) {
	{{ email := ui.FieldProps{ID: "email", Name: "email", Label: "Email", Errors: errs["email"]} }}
	<form id="order" { moja.On("submit", moja.Post("/orders"))... }>
		@ui.Field(email) {
			@ui.Input(ui.InputProps{Control: email.Control(), Type: "email"})
		}
		@ui.Button(ui.ButtonProps{Type: "submit"}) {
			Save
		}
	</form>
}
```

## Packages

One Go module is needed: `github.com/a-h/templ`. What an app links of it uses only Go's standard library. htmx, the
widgets and the theme are in this folder, so nothing comes from npm.

| Folder | Holds |
|---|---|
| `moja/` | The core: class merging, variants, texts in English and Kiswahili, commands for the browser, uploads, and the script beside htmx |
| `ui/` | The components, one file each, to import or to copy |
| `parity/` | The test that both editions write the same HTML |
| `cmd/moja/` | The command that writes the stylesheets into an app |
| `cmd/demo/` | A server with the examples, also used by the browser tests |

## In an app

```sh
go get github.com/algolab-cloud/mojaui/go@main
go run github.com/algolab-cloud/mojaui/go/cmd/moja css assets   # the theme and the classes, for Tailwind 4
```

```css
/* assets/input.css */
@import "tailwindcss" source(none);
@import "./moja_ui.css";          /* the theme, yours to change */
@import "./moja_components.css";  /* written again by `moja css` after an update */
@source "..";
```

```go
mux.Handle("GET /moja/", http.StripPrefix("/moja/", moja.Scripts()))
```

```html
<link rel="stylesheet" href="/assets/app.css">
<script src="/moja/vendor/htmx.min.js" defer></script>
<script type="module" src="/moja/htmx.js"></script>
<body hx-ext="moja">
  <main hx-target="this" hx-swap="patch"> … </main>
</body>
```

The guide "Go and htmx" of the docs site builds a whole small app (`docs/priv/guides/en/go.md`).

- **An event is a request.** `moja.OnClick(moja.Post("archive").Value("id", 3))` posts to `archive`. Its answer goes where
  `hx-target` and `hx-swap` around it say. A component takes the same: `OnChange: moja.Post("pick")`.
- **Answer with the part drawn again.** `hx-swap="patch"` changes only what is different: an open dialog stays open, the
  field in use keeps its text, a list keeps its place.
- **The server does something in the browser** with its answer: `moja.Trigger(w, moja.Close("edit"), moja.Focus("#new"))`.
- **Without the server:** `moja.OnClick(moja.Open("edit"))`, `moja.ToggleClass`, `moja.Show`. `Then` puts commands in a row.
- **A form** sends each change with `moja.On("change", moja.Post("validate"))`. Show the error of a field once
  `moja.Used(r.Form, "email")` is true.
- **Your own `hx-*` attributes** work beside all this.
- **Files.** `moja.NewUpload` and `moja.Receive`: see `go doc moja.Upload`. What a browser says of a file is not proof.
- **Lists that grow.** `moja.Stream` on the list; an answer then holds only what is new, changed or gone.
- **Language.** `moja.WithLocale(ctx, "sw")` in a middleware. `moja.AddMessages` adds another language.
- **Requests from other sites.** Wrap the server in `http.CrossOriginProtection` of Go's standard library.
- **A mistake in the props**, such as an icon button without a `Label`, is an error from `Render`. Render into a buffer
  first, so that the answer is an error page and not half a page (`Write` in the demo).

- **Scripts come when they are needed.** `htmx.js` loads a dialog, a calendar, the text editor or the names of the emoji
  once a page has one. For charts the app sets `window.echarts`, as in the LiveView edition; the
  demo borrows the library that the docs app has built (`-charts`).

## Same as the LiveView edition

| | |
|---|---|
| Components | All 165, with every attribute and slot |
| Examples | All, compared in Kiswahili; hand-written cases in both languages. Elements, attributes, classes, ids and texts |
| Browser tests | The LiveView edition's own, except the seven in `e2e/go/skips/`, each with its reason |
| Different | No connection: nothing to reconnect, and nothing comes unasked. A change sends the part anew. See [G1-02](../docs/decisions/G1-02-go-parity.md) |

## Commands

```sh
./demo.sh                                    # the demo on http://localhost:4150
go test ./...                                # core and parity
go run ./internal/check dialog               # one component: compared, drawn, generated
go run ./internal/check -all dialog          # the same with every example, also those not kept in golden/
go generate ./ui                             # after a change to a .templ file
go run ./internal/site                       # after a change to an example or the props: what the docs site shows of them
go generate ./moja                           # after a change to a .po file, a script in an .ex file, a widget or the theme
cd ../docs && mix run --no-start ../go/parity/export.exs    # after a change to a component in Elixir
cd ../e2e && npx playwright test -c playwright.go.config.ts # the browser tests
E2E_PORT=4150 bash ../scripts/e2e-docker.sh -c playwright.go.config.ts   # the same in a container
```

A change to a component is made in both editions. `go test ./parity` names what is left to do. `PORTING.md` says how.
