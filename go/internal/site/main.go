// Command site writes what the docs site shows of the Go edition: for each
// component the code of its examples, each as a file of its own, and its Go
// reference (docs/priv/go/<component>.json). Run it in the folder go:
// `go run ./internal/site`. With -check it writes nothing and fails when a file
// is not current; with -out it also writes the examples as Go packages, to see
// that they build.
package main

import (
	"bytes"
	"encoding/json"
	"flag"
	"log"
	"maps"
	"os"
	"path/filepath"
	"slices"
	"strings"
)

const folder = "../docs/priv/go"

// Page is what the page of a component shows.
type Page struct {
	Examples map[string]string `json:"examples"`
	Parts    []Part            `json:"parts"`
	Types    []Type            `json:"types"`
	Funcs    []Func            `json:"funcs"`
}

func main() {
	log.SetFlags(0)
	check := flag.Bool("check", false, "fail when a file is not current")
	out := flag.String("out", "", "also write each example as a package into this folder")
	flag.Parse()

	pages := map[string]*Page{}
	for name, code := range examples("cmd/demo/examples") {
		component, example, _ := strings.Cut(name, "/")
		if component == "htmx" { // of the Go edition alone: the site has no page for it
			continue
		}
		if pages[component] == nil {
			pages[component] = &Page{Examples: map[string]string{}, Parts: []Part{}, Types: []Type{}, Funcs: []Func{}}
		}
		pages[component].Examples[example] = code
		if *out != "" {
			write(filepath.Join(*out, component+"_"+example, example+".templ"), []byte(code))
		}
	}
	reference("ui", pages)

	old, _ := filepath.Glob(folder + "/*.json")
	for _, path := range old {
		if pages[strings.TrimSuffix(filepath.Base(path), ".json")] != nil {
			continue
		}
		if *check {
			log.Fatalf("%s is of no component (run `go run ./internal/site`)", path)
		}
		if err := os.Remove(path); err != nil {
			log.Fatal(err)
		}
	}
	for _, component := range slices.Sorted(maps.Keys(pages)) {
		var content bytes.Buffer
		encoder := json.NewEncoder(&content)
		encoder.SetEscapeHTML(false)
		encoder.SetIndent("", " ")
		if err := encoder.Encode(pages[component]); err != nil {
			log.Fatal(err)
		}
		path := filepath.Join(folder, component+".json")
		if now, err := os.ReadFile(path); err == nil && bytes.Equal(now, content.Bytes()) {
			continue
		}
		if *check {
			log.Fatalf("%s is not current (run `go run ./internal/site`)", path)
		}
		write(path, content.Bytes())
	}
}

func write(path string, content []byte) {
	if err := os.MkdirAll(filepath.Dir(path), 0o755); err != nil {
		log.Fatal(err)
	}
	if err := os.WriteFile(path, content, 0o644); err != nil {
		log.Fatal(err)
	}
}
