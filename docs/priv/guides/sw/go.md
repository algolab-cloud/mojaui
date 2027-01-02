# Go na htmx

Vijenzi vyote vya tovuti hii kwa seva ya Go, kwa templ na htmx badala ya LiveView.

Vinaandika HTML ile ile ya vijenzi vya LiveView na vinatumia stylesheet, skripti na maandishi yale yale, kwa hiyo vinaonekana na kufanya kazi kama kwenye kurasa za tovuti hii. Jaribio linalinganisha kila mfano wa pande zote mbili.

Hakuna kilichotolewa bado, na majina yanaweza kubadilika.

## Unachohitaji

- Go 1.26 au mpya zaidi.
- Programu inayojitegemea ya Tailwind CSS 4, `tailwindcss`, kutoka matoleo yake kwenye GitHub. Node haihitajiki.
- templ (`templ.guide`), moduli pekee ya Go ambayo mojaui inahitaji. `go get` inaileta. htmx imo ndani ya kifurushi.

## Ukurasa wa kwanza

### 1. Tengeneza programu

```sh
mkdir my_app && cd my_app
go mod init example.com/my_app
go get github.com/algolab-cloud/mojaui/go@main
mkdir assets
```

### 2. Seva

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

`moja.Scripts` inatoa skripti mbili za ukurasa. Ya pili inapakia nyingine, kila moja pale tu ukurasa unapoihitaji.

### 3. Ukurasa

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

### 4. Stylesheet

```css
/* assets/input.css */
@import "tailwindcss" source(none);
@import "./moja_ui.css";
@import "./moja_components.css";
@source "..";
```

`go generate` inaandika faili mbili za mojaui zinazoingizwa hapo. `moja_ui.css` ni mandhari: badilisha rangi zake na mviringo wake upendavyo, kwa kuwa inaandikwa mara moja tu. Nyingine inaandikwa kila mara.

### 5. Ianzishe

```sh
go mod tidy
go generate ./...
tailwindcss --input assets/input.css --output assets/app.css --minify
go run .
```

Fungua `http://localhost:8080`, bonyeza kitufe na ubadilishe jina. Dirisha linafungwa, na salamu pekee ndiyo inabadilika.

## Matukio

Tukio ni ombi. Kinachochorwa kwenye jibu kinachukua nafasi ya sehemu inayolizunguka, na `hx-swap="patch"` inabadilisha tu kilicho tofauti: menyu iliyo wazi inabaki wazi, na sehemu inayotumika inabaki na maandishi yake.

```go
@ui.Select(ui.SelectProps{ID: "role", Label: "Role", OnChange: moja.Post("/role"), /* … */})
<button { moja.OnClick(moja.Post("/archive").Value("id", 3))... }>Archive</button>
<button { moja.OnClick(moja.Open("edit"))... }>Edit</button>
```

Ili kufanya jambo kwenye kivinjari pamoja na jibu, kama kufunga dirisha data ikiwa sahihi, ita `moja.Trigger` kabla ya kuliandika:

```go
moja.Trigger(w, moja.Close("edit"), moja.Focus("#new"))
```

Sifa zako mwenyewe za `hx-` zinafanya kazi pamoja na haya yote.

## Kutoka kurasa za tovuti hii hadi Go

Kwenye ukurasa wa kila kijenzi, chagua **Go** juu ya mfano wa kwanza. Kila mfano unaonyesha msimbo wake wa Go, na marejeo yanaonyesha vijenzi vya kifurushi `ui` pamoja na sehemu zake. Chaguo linabaki kwa kurasa zote.

Majina yanafuatana: kijenzi `dialog_content` ni `ui.DialogContent`, na sifa zake ni sehemu za `ui.DialogContentProps`. Sifa ambayo imewashwa bila kutajwa inageuzwa: `show_close={false}` ni `HideClose: true`. Slot ni sehemu za muundo huo, au kilicho kati ya mabano.

Marejeo yale yale yapo kwenye terminal yako:

```sh
go doc github.com/algolab-cloud/mojaui/go/ui.DialogContentProps
```

## Endesha mfano kwenye programu yako

Weka msimbo wa mfano kando ya `main.go`, kama faili kwa mfano `basic.templ`. Ule unaoonyesha tu kitu ni kijenzi:

```go
page(sliderBasic()).Render(r.Context(), w)
```

Ule unaojibu matukio ni aina yenye `view` na `handle`. Faili hii inauhudumia:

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

Kwenye `main.go`:

```go
show(mux, "/slider/", openSliderRange())
```

Kuna hali moja kwa wageni wote, na hiyo inatosha kujaribu mfano. Kwenye programu, ombi linasoma data yake na kuchora kutoka hapo.

Baadhi ya mifano inaonyesha ujumbe, inajitumia tukio baada ya muda (`after`) au inabadilika kila sekunde (`tick`). Kwa hiyo, weka hiki mwishoni mwa `<body>` ya ukurasa, mstari wa mwisho ukiwepo `tick` tu:

```templ
@ui.Toaster(ui.ToasterProps{ID: "toaster"})
<script>
	addEventListener("after", ({ detail: { wait, url, values } }) =>
		setTimeout(() => htmx.ajax("POST", url, { target: "main", swap: "patch", values }), wait));
</script>
<div hx-post="tick" hx-trigger="every 1s" hx-target="main" hx-swap="patch"></div>
```

## Lugha

Vijenzi vinazungumza Kiingereza na Kiswahili. Chagua moja kwa kila ombi, na uongeze nyingine kwa `moja.AddMessages`:

```go
ctx := moja.WithLocale(r.Context(), "sw")
```

## Chati

Kama ilivyo kwa LiveView, maktaba haimo ndani ya kifurushi. Angalia [Chati](/docs/charts) kujua cha kuweka kwenye `window.echarts`.

## Tofauti na LiveView

- Hakuna muunganisho ulio wazi. Hakuna kinachotoka kwenye seva bila kuombwa; ukurasa unauliza tena kwa `hx-trigger="every 10s"`, au unatumia kiendelezi cha htmx cha matukio yanayotumwa na seva.
- Seva haitunzi chochote cha ukurasa. Kila ombi linachora sehemu yake kutoka kwenye data yako.
- Kosa kwenye sehemu za muundo, kama kitufe cha ikoni kisicho na `Label`, ni hitilafu kutoka `Render`. Chora kwanza kwenye buffer, na ujibu kwa ukurasa wa hitilafu.

## Baada ya kusasisha

```sh
go get github.com/algolab-cloud/mojaui/go@main
go generate ./...
```

Kisha jenga stylesheet yako tena.
