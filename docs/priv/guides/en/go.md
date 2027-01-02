# Go and htmx

All the components of this site for a Go server, with templ and htmx in the place of LiveView.

They write the same HTML as the LiveView components and use the same stylesheet, scripts and texts, so they look and behave as on the pages of this site. A test compares every example of the two.

Nothing is released yet, and names may still change.

## What you need

- Go 1.26 or newer.
- The standalone program of Tailwind CSS 4, `tailwindcss`, from its releases on GitHub. No Node.
- templ (`templ.guide`), the one Go module that mojaui needs. `go get` brings it. htmx is in the package.

## A first page

### 1. Create the app

```sh
mkdir my_app && cd my_app
go mod init example.com/my_app
go get github.com/algolab-cloud/mojaui/go@main
mkdir assets
```

### 2. The server

```go
// main.go
package main

import (
	"log"
	"net/http"

	"github.com/algolab-cloud/mojaui/go/moja"
)

//go:generate go run github.com/a-h/templ/cmd/templ@v0.3.1118 generate
//go:generate go run github.com/algolab-cloud/mojaui/go/cmd/moja css assets

func main() {
	mux := http.NewServeMux()
	mux.Handle("GET /moja/", http.StripPrefix("/moja/", moja.Scripts()))
	mux.Handle("GET /assets/", http.StripPrefix("/assets/", http.FileServer(http.Dir("assets"))))

	mux.HandleFunc("GET /{$}", func(w http.ResponseWriter, r *http.Request) {
		page(greeting("Asha")).Render(r.Context(), w)
	})
	mux.HandleFunc("POST /name", func(w http.ResponseWriter, r *http.Request) {
		greeting(r.FormValue("name")).Render(r.Context(), w)
	})

	// Refuses a form that another site sends.
	log.Fatal(http.ListenAndServe("localhost:8080", http.NewCrossOriginProtection().Handler(mux)))
}
```

`moja.Scripts` serves the two scripts of the page. The second loads the others, each only when the page needs it.

### 3. The page

```go
// page.templ
package main

import (
	"github.com/algolab-cloud/mojaui/go/moja"
	"github.com/algolab-cloud/mojaui/go/ui"
)

templ page(content templ.Component) {
	<!DOCTYPE html>
	<html lang="en">
		<head>
			<meta charset="utf-8"/>
			<title>My app</title>
			<link rel="stylesheet" href="/assets/app.css"/>
			<script src="/moja/vendor/htmx.min.js" defer></script>
			<script type="module" src="/moja/htmx.js"></script>
		</head>
		<body hx-ext="moja" class="bg-background text-foreground">
			<main hx-target="this" hx-swap="patch" class="p-6">
				@content
			</main>
		</body>
	</html>
}

templ greeting(name string) {
	<div class="grid max-w-sm gap-4">
		<p>Hello, { name }</p>
		@ui.Dialog(ui.DialogProps{ID: "edit"}) {
			@ui.DialogTrigger(ui.DialogTriggerProps{For: "edit"}) {
				Change name
			}
			@ui.DialogContent(ui.DialogContentProps{For: "edit"}) {
				@ui.DialogTitle(ui.DialogPartProps{}) {
					Your name
				}
				<form class="grid gap-4" { moja.On("submit", moja.Post("/name").Then(moja.Close("edit")))... }>
					@ui.Input(ui.InputProps{Control: ui.Control{Name: "name", Value: name}, Attrs: templ.Attributes{"aria-label": "Name"}})
					@ui.Button(ui.ButtonProps{Type: "submit"}) {
						Save
					}
				</form>
			}
		}
	</div>
}
```

### 4. The stylesheet

```css
/* assets/input.css */
@import "tailwindcss" source(none);
@import "./moja_ui.css";
@import "./moja_components.css";
@source "..";
```

`go generate` writes the two files of mojaui that it imports. `moja_ui.css` is the theme: change its colours and its radius as you like, for it is written only once. The other is written each time.

### 5. Start it

```sh
go mod tidy
go generate ./...
tailwindcss --input assets/input.css --output assets/app.css --minify
go run .
```

Open `http://localhost:8080`, press the button and change the name. The dialog closes, and only the greeting is different.

## Events

An event is a request. What is drawn in the answer takes the place of the part around it, and `hx-swap="patch"` changes only what is different: an open menu stays open, and the field in use keeps its text.

```go
@ui.Select(ui.SelectProps{ID: "role", Label: "Role", OnChange: moja.Post("/role"), /* … */})
<button { moja.OnClick(moja.Post("/archive").Value("id", 3))... }>Archive</button>
<button { moja.OnClick(moja.Open("edit"))... }>Edit</button>
```

To do something in the browser with the answer, such as closing a dialog once the data was right, call `moja.Trigger` before you write it:

```go
moja.Trigger(w, moja.Close("edit"), moja.Focus("#new"))
```

Your own `hx-` attributes work beside all this.

## From the pages of this site to Go

On the page of each component, choose **Go** above the first example. Every example then shows its Go code, and the reference shows the components of the package `ui` with their fields. The choice stays for all pages.

The names follow from each other: the component `dialog_content` is `ui.DialogContent`, and its attributes are the fields of `ui.DialogContentProps`. An attribute that is on without being named is the other way round: `show_close={false}` is `HideClose: true`. Slots are fields or what stands between the braces.

The same reference is in your terminal:

```sh
go doc github.com/algolab-cloud/mojaui/go/ui.DialogContentProps
```

## Run an example in your app

Put the code of an example beside `main.go`, as a file such as `basic.templ`. One that only shows something is a component:

```go
page(sliderBasic()).Render(r.Context(), w)
```

One that answers events is a type with `view` and `handle`. This file serves it:

```go
// live.go
package main

import (
	"context"
	"encoding/json"
	"net/http"
	"net/url"
	"strconv"
	"sync"
	"time"

	"github.com/a-h/templ"

	"github.com/algolab-cloud/mojaui/go/moja"
)

// An Example is a part of a page with what it knows.
type Example interface{ view() templ.Component }

// An Event is what the person did, with the fields that were sent.
type Event struct {
	Name string
	Form url.Values
	// JS is done in the browser once the answer is there.
	JS moja.JS
	// Flash are messages for the page that is opened next: keep them in a cookie,
	// and give them to ui.Toaster there.
	Flash url.Values
	ctx   context.Context
}

func (e *Event) get(name string) string   { return e.Form.Get(name) }
func (e *Event) has(name string) bool     { return e.Form.Has(name) }
func (e *Event) all(name string) []string { return e.Form[name] }
func (e *Event) then(js ...moja.JS)       { e.JS = e.JS.Then(js...) }

func (e *Event) int(name string) int {
	n, _ := strconv.Atoi(e.get(name))
	return n
}

func (e *Event) json(name string, into any) error {
	return json.Unmarshal([]byte(e.get(name)), into)
}

// after sends the example another event in a while.
func (e *Event) after(wait time.Duration, name string, value map[string]any) {
	e.then(moja.Dispatch("after", "", map[string]any{"wait": wait.Milliseconds(), "url": name, "values": value}))
}

// show serves the example at path, as in "/slider/", and its events under it.
func show(mux *http.ServeMux, path string, example Example) {
	var one sync.Mutex
	ticks := 0
	mux.HandleFunc("GET "+path+"{$}", func(w http.ResponseWriter, r *http.Request) {
		one.Lock()
		defer one.Unlock()
		if e, ok := example.(interface{ params(url.Values) }); ok {
			e.params(r.URL.Query())
		}
		if r.Header.Get("HX-Request") != "" {
			example.view().Render(r.Context(), w)
			return
		}
		page(example.view()).Render(r.Context(), w)
	})
	mux.HandleFunc("POST "+path+"{event}", func(w http.ResponseWriter, r *http.Request) {
		one.Lock()
		defer one.Unlock()
		var files []*moja.Upload
		if e, ok := example.(interface{ uploads() []*moja.Upload }); ok {
			files = e.uploads()
		}
		if err := moja.Receive(r, files...); err != nil {
			http.Error(w, err.Error(), http.StatusBadRequest)
			return
		}
		event := &Event{Name: r.PathValue("event"), Form: r.Form, Flash: url.Values{}, ctx: r.Context()}
		if e, ok := example.(interface{ tick(int) }); ok && event.Name == "tick" {
			ticks++
			e.tick(ticks)
		} else if e, ok := example.(interface{ handle(*Event) }); ok {
			e.handle(event)
		}
		moja.Trigger(w, event.JS)
		example.view().Render(r.Context(), w)
	})
}
```

In `main.go`:

```go
show(mux, "/slider/", openSliderRange())
```

There is one state for all visitors, which is enough to try an example. In an app, a request reads its data and draws from that.

Some examples show a message, send themselves an event after a while (`after`) or change each second (`tick`). For those, put this at the end of the page's `<body>`, the last line only when there is a `tick`:

```templ
@ui.Toaster(ui.ToasterProps{ID: "toaster"})
<script>
	addEventListener("after", ({ detail: { wait, url, values } }) =>
		setTimeout(() => htmx.ajax("POST", url, { target: "main", swap: "patch", values }), wait));
</script>
<div hx-post="tick" hx-trigger="every 1s" hx-target="main" hx-swap="patch"></div>
```

## Language

The components speak English and Kiswahili. Choose one for each request, and add others with `moja.AddMessages`:

```go
ctx := moja.WithLocale(r.Context(), "sw")
```

## Charts

As with LiveView, the library is not in the package. See [Charts](/docs/charts) for what to put on `window.echarts`.

## What is different from LiveView

- There is no open connection. Nothing comes from the server unasked; a page asks again with `hx-trigger="every 10s"`, or uses htmx's extension for server-sent events.
- The server keeps nothing of the page. Each request draws its part from your data.
- A mistake in the fields, such as an icon button without a `Label`, is an error from `Render`. Render into a buffer first, and answer with an error page.

## After an update

```sh
go get github.com/algolab-cloud/mojaui/go@main
go generate ./...
```

Then build your stylesheet again.
