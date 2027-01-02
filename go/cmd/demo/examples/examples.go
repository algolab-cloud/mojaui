// Package examples holds the examples of the docs site in Go, at the same
// addresses and with the same ids, so that its browser tests run here as well.
//
// An example is a part of its own: <component>.templ and, when there is more to
// it, <component>.go. Each registers itself: a page that only shows something
// with static, one that answers the person with live.
package examples

import (
	"context"
	"encoding/json"
	"errors"
	"net/http"
	"net/url"
	"strconv"
	"strings"
	"time"

	"github.com/a-h/templ"

	"github.com/algolab-cloud/mojaui/go/moja"
)

// Example is an example that someone has open.
type Example interface {
	view() templ.Component
}

// A live example changes with what the person does. Each of these methods may
// be left out.
type (
	// handle does what an event asks for: the last part of the address of a
	// moja.Post, as in moja.Post("save").
	handler interface{ handle(e *Event) }
	// tick is called once a second.
	ticker interface{ tick(n int) }
	// params hears the query of the address, at first and after a patch link.
	navigator interface{ params(query url.Values) }
	// uploads are its file fields. The event "upload", a piece of a file, needs
	// no handling: it draws the example again.
	uploader interface{ uploads() []*moja.Upload }
)

var all = map[string]func() Example{}

func live(name string, open func() Example) {
	if all[name] != nil {
		panic("examples: two of " + name)
	}
	all[name] = open
}

type page func() templ.Component

func (p page) view() templ.Component { return p() }

func static(name string, view func() templ.Component) {
	live(name, func() Example { return page(view) })
}

// Routes are the requests of examples that write their htmx by hand.
var Routes = map[string]http.HandlerFunc{}

// Open gives a new one of the example "button/basic", or nil.
func Open(name string) Example {
	if open := all[name]; open != nil {
		return open()
	}
	return nil
}

// Names are the examples there are.
func Names() map[string]bool {
	names := map[string]bool{}
	for name := range all {
		names[name] = true
	}
	return names
}

// Last is the last example of a component: the "next page" of each.
func Last(component string) string {
	last := ""
	for name := range all {
		if of, example, _ := strings.Cut(name, "/"); of == component && example > last {
			last = example
		}
	}
	return last
}

// View draws the example.
func View(e Example) templ.Component { return e.view() }

// Receive reads the request of an event, with the files in it.
func Receive(example Example, r *http.Request) error { return moja.Receive(r, uploadsOf(example)...) }

// Close removes the files that an example still holds.
func Close(example Example) {
	for _, u := range uploadsOf(example) {
		u.Close()
	}
}

func uploadsOf(example Example) []*moja.Upload {
	if u, ok := example.(uploader); ok {
		return u.uploads()
	}
	return nil
}

// Live says whether the example answers the person.
func Live(example Example) bool { _, ok := example.(handler); return ok }

// Handle gives the event to the example. Without an answer to it, it is false.
func Handle(example Example, e *Event) bool {
	h, ok := example.(handler)
	if ok {
		h.handle(e)
	}
	return ok || e.Name == "upload" && uploadsOf(example) != nil
}

// Ticks says whether the example wants a tick each second.
func Ticks(example Example) bool { _, ok := example.(ticker); return ok }

func Tick(example Example, n int) { example.(ticker).tick(n) }

func Navigate(example Example, query url.Values) {
	if n, ok := example.(navigator); ok {
		n.params(query)
	}
}

// Event is what the person did, with what was sent.
type Event struct {
	Name string
	Form url.Values
	ctx  context.Context
	// JS is done in the browser once the answer is there.
	JS moja.JS
	// Flash are messages for the page that is opened next.
	Flash url.Values
}

func NewEvent(name string, r *http.Request) *Event {
	return &Event{Name: name, Form: r.Form, ctx: r.Context(), Flash: url.Values{}}
}

func (e *Event) get(name string) string   { return e.Form.Get(name) }
func (e *Event) has(name string) bool     { return e.Form.Has(name) }
func (e *Event) all(name string) []string { return e.Form[name] }

// int is 0 for what is no number.
func (e *Event) int(name string) int {
	n, _ := strconv.Atoi(e.get(name))
	return n
}

func (e *Event) float(name string) float64 {
	n, _ := strconv.ParseFloat(e.get(name), 64)
	return n
}

// json reads a value that was a list of objects or an object: the browser sends
// those as JSON. A list of plain values is sent as several of one name: all.
func (e *Event) json(name string, into any) error {
	if !e.has(name) {
		return errors.New("no " + name)
	}
	return json.Unmarshal([]byte(e.get(name)), into)
}

// then adds to what the browser does.
func (e *Event) then(js ...moja.JS) { e.JS = e.JS.Then(js...) }

// after sends the example another event in a while, as send_update_after does.
func (e *Event) after(wait time.Duration, name string, value map[string]any) {
	e.then(moja.Dispatch("demo:after", "", map[string]any{"wait": wait.Milliseconds(), "event": name, "value": value}))
}

// push tells a script of the page something, as push_event does.
func (e *Event) push(name string, payload any) { e.then(moja.Event(name, payload)) }

// drawing is the address of an SVG picture that stands in the address itself.
func drawing(svg string) string {
	return "data:image/svg+xml," + strings.ReplaceAll(url.QueryEscape(svg), "+", "%20")
}

// tr is a text of an example, from the same .po files as the docs site. The
// pairs fill it in.
func tr(ctx context.Context, text string, pairs ...any) string {
	return messages[moja.Locale(ctx)].Text(text, pairs...)
}

// trn is tr for a count.
func trn(ctx context.Context, one, other string, count int, pairs ...any) string {
	return messages[moja.Locale(ctx)].Count(one, other, count, pairs...)
}

type placeKey struct{}

// Place is where the example is shown.
type Place struct {
	// This is the address of the page, Next of another one.
	This, Next string
	Query      url.Values
}

func WithPlace(ctx context.Context, p Place) context.Context {
	return context.WithValue(ctx, placeKey{}, p)
}

func place(ctx context.Context) Place {
	p, _ := ctx.Value(placeKey{}).(Place)
	return p
}

// Write answers a request of an example that writes its htmx by hand.
func write(w http.ResponseWriter, r *http.Request, js moja.JS, parts ...templ.Component) {
	if err := Write(w, r, js, parts...); err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
	}
}
