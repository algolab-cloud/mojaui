// Command demo shows the components with htmx. Start it with ./demo.sh, which
// builds the stylesheet first.
package main

import (
	"cmp"
	"crypto/rand"
	"embed"
	"flag"
	"log"
	"net/http"
	"net/url"
	"os"
	"sync"

	"github.com/a-h/templ"

	"github.com/algolab-cloud/mojaui/go/cmd/demo/examples"
	"github.com/algolab-cloud/mojaui/go/moja"
)

//go:embed assets
var assets embed.FS

func main() {
	addr := flag.String("addr", "localhost:4150", "address to listen on")
	// From the docs app: its chart library and its pictures, unchanged.
	charts := flag.String("charts", "../docs/assets/js/load_echarts.js", "the script that loads the chart library")
	static := flag.String("static", "../docs/priv/static", "folder of the docs site's files")
	flag.Parse()

	mux := http.NewServeMux()
	mux.Handle("GET /assets/", http.FileServerFS(assets))
	mux.Handle("GET /moja/", http.StripPrefix("/moja/", moja.Scripts()))
	if _, err := os.Stat(*static); err == nil {
		mux.Handle("GET /", http.FileServer(http.Dir(*static)))
		mux.Handle("GET /assets/js/", http.FileServer(http.Dir(*static)))
	}
	// Fetches the chart library when a chart comes near.
	mux.HandleFunc("GET /assets/load_echarts.js", func(w http.ResponseWriter, r *http.Request) {
		http.ServeFile(w, r, *charts)
	})
	mux.HandleFunc("GET /{$}", func(w http.ResponseWriter, r *http.Request) {
		write(w, r, moja.JS{}, layout("mojaui", r.URL.Query().Get("theme"), examples.Home()))
	})
	for pattern, handle := range examples.Routes {
		mux.HandleFunc(pattern, handle)
	}
	s := &sessions{open: map[string]*session{}}
	mux.HandleFunc("GET /examples/{component}/{example}", s.show)
	mux.HandleFunc("POST /examples/{component}/{event}", s.event)

	log.Printf("http://%s", *addr)
	log.Fatal(http.ListenAndServe(*addr, withLocale(mux)))
}

// A session is one example in one window, as a LiveView is: it lives while the
// page is open. An app of your own keeps its state in a database.
type session struct {
	sync.Mutex
	name    string
	example examples.Example
	place   examples.Place
	ticks   int
}

type sessions struct {
	sync.Mutex
	open  map[string]*session
	order []string
}

const (
	pageHeader  = "Moja-Page"
	flashCookie = "flash"
	maxSessions = 2000
)

func (s *sessions) get(id string) *session {
	s.Lock()
	defer s.Unlock()
	return s.open[id]
}

func (s *sessions) add(one *session) string {
	s.Lock()
	defer s.Unlock()
	id := rand.Text()
	s.open[id] = one
	s.order = append(s.order, id)
	if len(s.order) > maxSessions {
		old := s.open[s.order[0]]
		delete(s.open, s.order[0])
		s.order = s.order[1:]
		go func() {
			old.Lock()
			defer old.Unlock()
			examples.Close(old.example)
		}()
	}
	return id
}

func (s *sessions) show(w http.ResponseWriter, r *http.Request) {
	name := r.PathValue("component") + "/" + r.PathValue("example")
	// One address, two answers: a cache must not mix them.
	w.Header().Set("Vary", "HX-Request, HX-History-Restore-Request, "+pageHeader)
	part := r.Header.Get("HX-Request") != "" && r.Header.Get("HX-History-Restore-Request") == ""
	// A patch link of the example: the same one goes on, at another address.
	if one := s.get(r.Header.Get(pageHeader)); part && one != nil && one.name == name {
		one.Lock()
		defer one.Unlock()
		one.place.Query = r.URL.Query()
		examples.Navigate(one.example, one.place.Query)
		one.write(w, r, moja.JS{})
		return
	}
	example := examples.Open(name)
	if example == nil {
		http.NotFound(w, r)
		return
	}
	one := &session{name: name, example: example, place: examples.Place{
		This: r.URL.Path, Next: "/examples/" + r.PathValue("component") + "/" + examples.Last(r.PathValue("component")), Query: r.URL.Query(),
	}}
	examples.Navigate(example, one.place.Query)
	r = r.WithContext(examples.WithPlace(r.Context(), one.place))
	content := exampleRoot(s.add(one), examples.Ticks(example), takeFlash(w, r), examples.View(example))
	if r.PathValue("component") == "htmx" && !examples.Live(example) { // its own hx-target
		content = plainRoot(examples.View(example))
	}
	if part {
		write(w, r, moja.JS{}, content)
		return
	}
	write(w, r, moja.JS{}, layout(name, r.URL.Query().Get("theme"), content))
}

func (s *sessions) event(w http.ResponseWriter, r *http.Request) {
	one := s.get(r.Header.Get(pageHeader))
	if one == nil {
		http.NotFound(w, r)
		return
	}
	one.Lock()
	defer one.Unlock()
	if err := examples.Receive(one.example, r); err != nil {
		http.Error(w, err.Error(), http.StatusBadRequest)
		return
	}
	name := r.PathValue("event")
	if name == "tick" && examples.Ticks(one.example) {
		one.ticks++
		examples.Tick(one.example, one.ticks)
		one.write(w, r, moja.JS{})
		return
	}
	r = r.WithContext(examples.WithPlace(r.Context(), one.place))
	event := examples.NewEvent(name, r)
	if !examples.Handle(one.example, event) {
		http.NotFound(w, r)
		return
	}
	if len(event.Flash) > 0 {
		http.SetCookie(w, &http.Cookie{Name: flashCookie, Value: event.Flash.Encode(), Path: "/", HttpOnly: true, SameSite: http.SameSiteLaxMode})
	}
	one.write(w, r, event.JS)
}

// takeFlash gives the messages for this page, once.
func takeFlash(w http.ResponseWriter, r *http.Request) map[string]string {
	cookie, err := r.Cookie(flashCookie)
	if err != nil {
		return nil
	}
	http.SetCookie(w, &http.Cookie{Name: flashCookie, Path: "/", MaxAge: -1})
	flash := map[string]string{}
	given, _ := url.ParseQuery(cookie.Value)
	for kind := range given {
		flash[kind] = given.Get(kind)
	}
	return flash
}

func (one *session) write(w http.ResponseWriter, r *http.Request, js moja.JS) {
	r = r.WithContext(examples.WithPlace(r.Context(), one.place))
	write(w, r, js, examples.View(one.example))
}

// withLocale takes the language from ?locale= of the page. A request of htmx
// says in a header which page it comes from.
func withLocale(next http.Handler) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		locale := r.URL.Query().Get("locale")
		if page, err := url.Parse(r.Header.Get("HX-Current-URL")); locale == "" && err == nil {
			locale = page.Query().Get("locale")
		}
		next.ServeHTTP(w, r.WithContext(moja.WithLocale(r.Context(), cmp.Or(locale, "en"))))
	})
}

func write(w http.ResponseWriter, r *http.Request, js moja.JS, parts ...templ.Component) {
	if err := examples.Write(w, r, js, parts...); err != nil {
		http.Error(w, err.Error(), http.StatusInternalServerError)
	}
}
