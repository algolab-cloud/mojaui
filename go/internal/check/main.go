// Command check checks components on their own, while others are being written in
// the same folders:
//
//	go run ./internal/check number_input copy_button
//
// It copies the core, these components and what they need to a folder of its
// own, formats and generates the templ files there, and runs go vet, the
// comparison with the LiveView edition and a render of every example. Then it
// brings the formatted files and the generated ones back. -all compares every
// example, also those that golden/ does not keep. It changes no other
// file, except golden/<component>.json, which it writes first (that needs
// Elixir; -golden=false leaves it as it is).
//
// The files of a component are <component>.templ or .go, or
// <component>__<part>.templ or .go when there are more, in ui, in
// cmd/demo/examples and in parity.
package main

import (
	"bytes"
	"encoding/json"
	"flag"
	"fmt"
	"io/fs"
	"log"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"slices"
	"strings"
)

const templ = "github.com/a-h/templ/cmd/templ@v0.3.1118"

const registry = "../priv/registry"

// Where the parts of a component are.
var folders = []string{"ui", "cmd/demo/examples", "parity"}

// What the demo's own pages show.
var base = []string{"button", "card", "dialog", "field", "input", "label", "select", "sonner"}

// The examples that a golden file names.
var compared = regexp.MustCompile(`"name":"example (\w+)"`)

var imported = regexp.MustCompile(`(?:import|alias) MojaUI\.Components\.(\w+|\{[^}]*\})`)

func main() {
	log.SetFlags(0)
	golden := flag.Bool("golden", true, "write golden/<component>.json first")
	all := flag.Bool("all", false, "compare every example (needs Elixir)")
	flag.Parse()
	names := flag.Args()
	if len(names) == 0 {
		log.Fatal("usage: go run ./internal/check [-golden=false] component ...")
	}
	for _, name := range names {
		if _, err := os.Stat(filepath.Join(registry, "examples", name)); err != nil {
			log.Fatalf("no component is called %s", name)
		}
	}

	if *golden {
		export := exec.Command("mix", append([]string{"run", "--no-start", "../go/parity/export.exs"}, names...)...)
		export.Dir = "../docs"
		run("golden files", export)
	}

	needs, missing := closure(names)
	if len(missing) > 0 {
		log.Fatalf("not in the Go edition yet, and needed: %s", strings.Join(missing, ", "))
	}
	room, err := os.MkdirTemp("", "mojaui-check-")
	if err != nil {
		log.Fatal(err)
	}
	defer os.RemoveAll(room)
	before := fill(room, names, needs)
	if *all {
		out, err := filepath.Abs(filepath.Join(room, "parity", "golden"))
		if err != nil {
			log.Fatal(err)
		}
		export := exec.Command("mix", append([]string{"run", "--no-start", "../go/parity/export.exs", "--all", "--out=" + out}, names...)...)
		export.Dir = "../docs"
		run("every example", export)
	}

	do := func(what, name string, args ...string) bool {
		c := exec.Command(name, args...)
		c.Env = append(os.Environ(), "GOFLAGS=-trimpath") // so that the next room finds what this one built
		c.Dir = room
		return run(what, c)
	}
	ok := do("templ fmt", "go", "run", templ, "fmt", ".") &&
		do("templ generate", "go", "run", templ, "generate") &&
		do("gofmt", "gofmt", "-l", "-w", "ui", "cmd", "parity")
	if ok {
		bringBack(room, names, before)
		ok = do("go vet", "go", "vet", "./...")
		tests := "^(" + strings.Join(names, "|") + ")$"
		ok = do("same as LiveView", "go", "test", "./parity", "-run", "TestSameAsLiveView/"+tests) && ok
		ok = do("examples draw", "go", "test", "./parity", "-run", "TestExamplesDraw") && ok
	}
	if !ok {
		os.RemoveAll(room)
		os.Exit(1)
	}
	fmt.Println("all good:", strings.Join(names, ", "))
}

func run(what string, c *exec.Cmd) bool {
	var out bytes.Buffer
	c.Stdout, c.Stderr = &out, &out
	err := c.Run()
	if err == nil {
		fmt.Println("ok   ", what)
		return true
	}
	fmt.Printf("FAIL  %s: %v\n%s\n", what, err, strings.ReplaceAll(out.String(), c.Dir+"/", ""))
	return false
}

// closure is the components that these need: what each depends on, and for these
// what their examples show as well.
func closure(names []string) (needs, missing []string) {
	todo := slices.Concat(base, names)
	for _, name := range names {
		todo = append(todo, imports(filepath.Join("parity", "cases", name+".exs"))...)
		golden, _ := os.ReadFile(filepath.Join("parity", "golden", name+".json"))
		for _, example := range compared.FindAllSubmatch(golden, -1) {
			todo = append(todo, imports(filepath.Join(registry, "examples", name, string(example[1])+".ex"))...)
		}
		// The other examples may wait for a component that is not here yet.
		others, _ := filepath.Glob(filepath.Join(registry, "examples", name, "*.ex"))
		for _, other := range others {
			for _, used := range imports(other) {
				if len(files("ui", used)) > 0 {
					todo = append(todo, used)
				}
			}
		}
	}
	for len(todo) > 0 {
		name := todo[0]
		todo = todo[1:]
		if slices.Contains(needs, name) {
			continue
		}
		needs = append(needs, name)
		var entry struct {
			DependsOn []string `json:"depends_on"`
		}
		raw, err := os.ReadFile(filepath.Join(registry, "components", name+".json"))
		if err != nil {
			continue // only examples of how to build one
		}
		if err := json.Unmarshal(raw, &entry); err != nil {
			log.Fatal(err)
		}
		todo = append(todo, entry.DependsOn...)
		if !slices.Contains(names, name) && len(files("ui", name)) == 0 {
			missing = append(missing, name)
		}
	}
	return needs, missing
}

func imports(path string) []string {
	source, err := os.ReadFile(path)
	if err != nil {
		return nil
	}
	var names []string
	for _, found := range imported.FindAllStringSubmatch(string(source), -1) {
		for _, name := range strings.Split(strings.Trim(found[1], "{}"), ",") {
			names = append(names, snake(strings.TrimSpace(name)))
		}
	}
	return names
}

var hump = regexp.MustCompile(`([a-z0-9])([A-Z])`)

func snake(name string) string { return strings.ToLower(hump.ReplaceAllString(name, "${1}_${2}")) }

// files are those of a component in a folder, without the generated ones.
func files(folder, name string) []string {
	var all []string
	for _, pattern := range []string{"%s.templ", "%s.go", "%s__*.templ", "%s__*.go", "%s.skip", "golden/%s.json"} {
		found, _ := filepath.Glob(filepath.Join(folder, fmt.Sprintf(pattern, name)))
		all = append(all, found...)
	}
	return slices.DeleteFunc(all, func(path string) bool { return strings.HasSuffix(path, "_templ.go") })
}

// fill copies what is needed, and gives the component's files as they were.
func fill(room string, names, needs []string) map[string][]byte {
	before := map[string][]byte{}
	take := func(path string) {
		content, err := os.ReadFile(path)
		if err != nil {
			log.Fatal(err)
		}
		before[path] = content
		to := filepath.Join(room, path)
		if err := os.MkdirAll(filepath.Dir(to), 0o755); err != nil {
			log.Fatal(err)
		}
		if err := os.WriteFile(to, content, 0o644); err != nil {
			log.Fatal(err)
		}
	}
	for _, shared := range []string{
		"go.mod", "go.sum", "ui/ui.go", "ui/icons_gen.go",
		"cmd/demo/main.go", "cmd/demo/layout.templ",
		"parity/parity.templ", "parity/parity_test.go",
	} {
		take(shared)
	}
	for _, folder := range []string{"moja", "cmd/demo/assets"} {
		err := filepath.WalkDir(folder, func(path string, entry fs.DirEntry, err error) error {
			if err == nil && !entry.IsDir() && !strings.HasSuffix(path, "_test.go") {
				take(path)
			}
			return err
		})
		if err != nil {
			log.Fatal(err)
		}
	}
	shared, _ := filepath.Glob("cmd/demo/examples/*")
	for _, path := range shared {
		switch filepath.Base(path) {
		case "examples.go", "write.go", "messages_gen.go", "htmx.go", "htmx.templ", "home.templ":
			take(path)
		}
	}
	for _, name := range needs {
		for _, folder := range folders {
			// The examples of what is only needed may need more themselves.
			if folder == "ui" || slices.Contains(names, name) || folder == "cmd/demo/examples" && slices.Contains([]string{"dialog", "select"}, name) {
				for _, path := range files(folder, name) {
					take(path)
				}
			}
		}
	}
	return before
}

// bringBack copies the formatted and the generated files of the components back,
// unless they were changed in the meantime.
func bringBack(room string, names []string, before map[string][]byte) {
	for _, name := range names {
		for _, folder := range folders {
			for _, path := range files(folder, name) {
				if filepath.Ext(path) != ".templ" && filepath.Ext(path) != ".go" {
					continue
				}
				now, err := os.ReadFile(path)
				if err != nil || !bytes.Equal(now, before[path]) {
					fmt.Printf("%s was changed in the meantime: run this again\n", path)
					continue
				}
				back(room, path)
				if generated, ok := strings.CutSuffix(path, ".templ"); ok {
					back(room, generated+"_templ.go")
				}
			}
		}
	}
}

func back(room, path string) {
	content, err := os.ReadFile(filepath.Join(room, path))
	if err != nil {
		log.Fatal(err)
	}
	if old, err := os.ReadFile(path); err == nil && bytes.Equal(old, content) {
		return
	}
	if err := os.WriteFile(path, content, 0o644); err != nil {
		log.Fatal(err)
	}
}
