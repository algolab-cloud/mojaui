// Command moja writes the stylesheets of mojaui into an app, for Tailwind 4:
//
//	go run github.com/algolab-cloud/mojaui/go/cmd/moja css assets
//
//	assets/moja_ui.css           the theme. It is yours to change, and is written only once
//	assets/moja_components.css   what the components need, written each time
//	assets/moja_components.txt   the classes of the components, for Tailwind to find
//
// The app's own stylesheet imports both, after Tailwind. Run it again after an
// update of mojaui.
package main

import (
	_ "embed"
	"fmt"
	"log"
	"maps"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"slices"
	"strconv"
	"strings"
	"unicode"
)

//go:embed moja_ui.css
var theme []byte

//go:embed components.css
var components []byte

const module = "github.com/algolab-cloud/mojaui/go"

func main() {
	log.SetFlags(0)
	if len(os.Args) != 3 || os.Args[1] != "css" {
		log.Fatal("usage: moja css FOLDER")
	}
	folder := os.Args[2]
	classes, err := classes()
	if err != nil {
		log.Fatal(err)
	}
	if err := os.MkdirAll(folder, 0o755); err != nil {
		log.Fatal(err)
	}
	for _, file := range []struct {
		name    string
		content []byte
		once    bool
	}{
		{"moja_ui.css", theme, true},
		{"moja_components.css", components, false},
		{"moja_components.txt", classes, false},
	} {
		path := filepath.Join(folder, file.name)
		if _, err := os.Stat(path); err == nil && file.once {
			fmt.Println("kept ", path)
			continue
		}
		if err := os.WriteFile(path, file.content, 0o644); err != nil {
			log.Fatal(err)
		}
		fmt.Println("wrote", path)
	}
}

// The texts of a Go or templ file.
var text = regexp.MustCompile("\"(?:[^\"\\\\\\n]|\\\\.)*\"|`[^`]*`")

// classes are the words in the texts of the components' source, and in their
// scripts. Tailwind passes over those that are no classes.
func classes() ([]byte, error) {
	out, err := exec.Command("go", "list", "-f", "{{.Dir}}", module+"/ui", module+"/moja").Output()
	if err != nil {
		return nil, fmt.Errorf("go list: %w (is %s in go.mod?)", err, module)
	}
	words := map[string]bool{}
	for dir := range strings.Lines(string(out)) {
		dir = strings.TrimSpace(dir)
		for _, pattern := range []string{"*.templ", "*.go", "js/*.js", "js/hooks/*.js"} {
			files, err := filepath.Glob(filepath.Join(dir, pattern))
			if err != nil {
				return nil, err
			}
			for _, file := range files {
				if generated.MatchString(file) {
					continue
				}
				source, err := os.ReadFile(file)
				if err != nil {
					return nil, err
				}
				for _, word := range wordsOf(file, string(source)) {
					words[word] = true
				}
			}
		}
	}
	return []byte(strings.Join(slices.Sorted(maps.Keys(words)), "\n") + "\n"), nil
}

var generated = regexp.MustCompile(`_(templ|gen|test)\.go$`)

func wordsOf(file, source string) []string {
	if strings.HasSuffix(file, ".js") {
		return strings.FieldsFunc(source, func(r rune) bool { return unicode.IsSpace(r) || strings.ContainsRune("\"'`", r) })
	}
	var words []string
	for _, one := range text.FindAllString(source, -1) {
		content, err := strconv.Unquote(one)
		if err != nil {
			content = one[1 : len(one)-1]
		}
		words = append(words, strings.Fields(content)...)
	}
	return words
}
