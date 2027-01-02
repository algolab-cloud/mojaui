package parity

import (
	"bufio"
	"context"
	"encoding/json"
	"encoding/xml"
	"errors"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"regexp"
	"slices"
	"strings"
	"testing"
	"time"

	"github.com/a-h/templ"

	"github.com/algolab-cloud/mojaui/go/cmd/demo/examples"
	"github.com/algolab-cloud/mojaui/go/moja"
)

func TestSameAsLiveView(t *testing.T) {
	files, _ := filepath.Glob("golden/*.json")
	if len(files) == 0 {
		t.Fatal("no files in golden")
	}
	for _, file := range files {
		component := strings.TrimSuffix(filepath.Base(file), ".json")
		t.Run(component, func(t *testing.T) { sameAsLiveView(t, file, component) })
	}
}

func sameAsLiveView(t *testing.T, file, component string) {
	raw, err := os.ReadFile(file)
	if err != nil {
		t.Fatal(err)
	}
	var golden struct {
		Now   time.Time
		Cases []struct{ Name, Locale, HTML string }
	}
	if err := json.Unmarshal(raw, &golden); err != nil {
		t.Fatal(err)
	}
	if len(golden.Cases) == 0 {
		t.Fatal("no cases")
	}
	left := leftOut(t, component)
	for _, c := range golden.Cases {
		t.Run(c.Name+" "+c.Locale, func(t *testing.T) {
			if why := left[c.Name]; why != "" {
				delete(left, c.Name)
				if draw(component, c.Name) != nil {
					t.Fatalf("it is here now: take it out of %s.skip", component)
				}
				t.Skip(why)
			}
			drawing := draw(component, c.Name)
			if drawing == nil {
				t.Fatalf("not in the Go edition: port it, or say why not in %s.skip", component)
			}
			ctx := moja.WithLocale(context.Background(), c.Locale)
			if !golden.Now.IsZero() {
				ctx = moja.WithNow(ctx, golden.Now)
			}
			if example, ok := strings.CutPrefix(c.Name, "example "); ok {
				at := "/examples/" + component + "/"
				ctx = examples.WithPlace(ctx, examples.Place{This: at + example, Next: at + examples.Last(component)})
			}
			var out strings.Builder
			if err := drawing.Render(ctx, &out); err != nil {
				t.Fatal(err)
			}
			want, got := outline(t, c.HTML), outline(t, out.String())
			if diff := difference(want, got); diff != "" {
				t.Errorf("not the LiveView edition's markup:\n%s", diff)
			}
		})
	}
	for name := range left {
		t.Errorf("%s.skip: no case is called %q", component, name)
	}
}

// An example that the LiveView edition is not compared for still has to draw, in
// both languages, and again after a second.
func TestExamplesDraw(t *testing.T) {
	for name := range examples.Names() {
		for _, locale := range []string{"en", "sw"} {
			one := examples.Open(name)
			ctx := moja.WithLocale(context.Background(), locale)
			if err := examples.View(one).Render(ctx, io.Discard); err != nil {
				t.Errorf("%s %s: %v", name, locale, err)
			}
			if examples.Ticks(one) {
				examples.Tick(one, 1)
				if err := examples.View(one).Render(ctx, io.Discard); err != nil {
					t.Errorf("%s %s, after a tick: %v", name, locale, err)
				}
			}
		}
	}
}

func draw(component, name string) templ.Component {
	if example, ok := strings.CutPrefix(name, "example "); ok {
		one := examples.Open(component + "/" + example)
		if one == nil {
			return nil
		}
		return examples.View(one)
	}
	if cases := drawn[component]; cases != nil {
		return cases(name)
	}
	return nil
}

// leftOut reads <component>.skip: `example rtl: why it is not in the Go edition`.
func leftOut(t *testing.T, component string) map[string]string {
	t.Helper()
	left := map[string]string{}
	file, err := os.Open(component + ".skip")
	if errors.Is(err, os.ErrNotExist) {
		return left
	}
	if err != nil {
		t.Fatal(err)
	}
	defer file.Close()
	for lines := bufio.NewScanner(file); lines.Scan(); {
		name, why, _ := strings.Cut(lines.Text(), ": ")
		if left[name] = strings.TrimSpace(why); left[name] == "" {
			t.Fatalf("%s.skip: no reason in %q", component, lines.Text())
		}
	}
	return left
}

// Where an id has a hash of what is inside: it only has to differ from others,
// and the two editions do not count it in the same way.
var (
	hashed = regexp.MustCompile(`-[0-9A-Z]{5,9}(-|$)`)
	whole  = regexp.MustCompile(`^(p[xy]?-[0-9.]+|(size|[wh])-\S+)$`)
	named  = regexp.MustCompile(`^(id|name|for|aria-(labelledby|describedby|controls))$`)
)

// outline writes one line for each element and each text, without what
// belongs to LiveView alone.
func outline(t *testing.T, source string) []string {
	t.Helper()
	page := xml.NewDecoder(strings.NewReader("<body>" + source + "</body>"))
	page.Strict, page.AutoClose, page.Entity = false, xml.HTMLAutoClose, xml.HTMLEntity
	var lines, hidden []string
	depth := 0
	exact := 0 // how deep the element is in which each space shows, as in a <pre>
	for {
		token, err := page.Token()
		if err == io.EOF {
			return append(lines, hidden...)
		}
		if err != nil {
			t.Fatalf("%v in %s", err, source)
		}
		pad := strings.Repeat("  ", depth)
		switch token := token.(type) {
		case xml.StartElement:
			if slices.Contains(token.Attr, xml.Attr{Name: xml.Name{Local: "name"}, Value: "_csrf_token"}) {
				depth++ // LiveView's guard for a form that is sent without it
				continue
			}
			// The value of a box without its tick stands before it in LiveView, where
			// the last of a name counts, and after it in Go, where the first does.
			if slices.Contains(token.Attr, xml.Attr{Name: xml.Name{Local: "type"}, Value: "hidden"}) {
				hidden = append(hidden, "hidden "+strings.Join(attributes(token.Name.Local, token.Attr), " "))
				depth++
				continue
			}
			lines = append(lines, pad+token.Name.Local)
			for _, a := range attributes(token.Name.Local, token.Attr) {
				lines = append(lines, pad+"  @"+a)
			}
			depth++
			if exact == 0 && spaced(token) {
				exact = depth
			}
		case xml.EndElement:
			if exact == depth {
				exact = 0
			}
			depth--
		case xml.CharData:
			if exact > 0 {
				lines = append(lines, fmt.Sprintf("%s%q", pad, string(token)))
				continue
			}
			if text := strings.Join(strings.Fields(string(token)), " "); text != "" {
				lines = append(lines, pad+text)
			}
		}
	}
}

func spaced(e xml.StartElement) bool {
	return e.Name.Local == "pre" || slices.ContainsFunc(e.Attr, func(a xml.Attr) bool {
		return a.Name.Local == "class" && strings.Contains(a.Value, "whitespace-pre")
	})
}

var (
	// What belongs to one edition alone: how LiveView and htmx find their way.
	liveViewOnly = regexp.MustCompile(`^(phx-r|phx-target|phx-auto-recover|data-phx-.*|hx-.*|data-stream-.*)$`)
	// An attribute that holds commands, or the name of an event.
	command = regexp.MustCompile(`^(phx-(click|click-away|change|submit|blur|focus|keydown|keyup|mounted|remove|` +
		`viewport-top|viewport-bottom|connected|disconnected|auto-recover|window-.*)|data-(moja-)?on-.*)$`)
)

// commands writes them in one way. An event's name is a push of it, and a target
// is the LiveView component that hears it.
func commands(value string) string {
	all := [][]any{{"push", map[string]any{"event": value}}}
	if strings.HasPrefix(value, "[") {
		if err := json.Unmarshal([]byte(value), &all); err != nil {
			return value
		}
	}
	for _, one := range all {
		if args, ok := one[1].(map[string]any); ok && one[0] == "push" {
			delete(args, "target")
		}
	}
	written, _ := json.Marshal(all)
	return string(written)
}

func attributes(tag string, given []xml.Attr) []string {
	id := ""
	for _, a := range given {
		if a.Name.Local == "data-moja-id" {
			id = a.Value
		}
	}
	var all []string
	seen := map[string]bool{}
	for _, a := range given {
		if seen[a.Name.Local] {
			continue // a browser reads the first of two
		}
		seen[a.Name.Local] = true
		name, value := a.Name.Local, a.Value
		switch {
		case liveViewOnly.MatchString(name), name == "phx-hook" && strings.HasPrefix(value, "Phoenix."):
			continue
		case tag == "input" && name == "value" && value == "":
			continue // nothing typed yet
		case name == "value" && value == "false" && slices.ContainsFunc(given, func(a xml.Attr) bool { return a.Name.Local == "data-many" }):
			// filter_builder's box for "No" says "true" in LiveView. It is never
			// shown: a field of yes or no has no "any of".
			value = "true"
		case name == "phx-hook":
			value = value[strings.LastIndexByte(value, '.'):]
		case command.MatchString(name), strings.HasPrefix(value, `[["push",`):
			value = commands(value)
		case strings.HasPrefix(value, "{"), strings.HasPrefix(value, "["):
			// The order of the keys means nothing.
			var content any
			if err := json.Unmarshal([]byte(value), &content); err == nil {
				same, _ := json.Marshal(content)
				value = string(same)
			}
		case name == "class":
			// The order of classes means nothing to a browser.
			classes := strings.Fields(value)
			if len(classes) == 0 {
				continue
			}
			// A known difference: of two such classes, `data-[state=on]:p-2
			// data-[state=on]:p-4`, the LiveView edition keeps both, where the later
			// one should replace the earlier. (Its class merge does not read them.)
			// It also keeps the p-2 of `p-2 px-4 py-2`, which px-4 and py-2 replace, and
			// so the size-9 of `size-9 h-7 w-8`. Both look the same.
			var plain, bracketed []string
			for _, c := range classes {
				if tag == "svg" && c == "heart" {
					continue // the LiveView icon writes this one name as a class too
				}
				if strings.Contains(c, "]:") || whole.MatchString(c) {
					bracketed = append(bracketed, c)
				} else {
					plain = append(plain, c)
				}
			}
			classes = append(plain, strings.Fields(moja.CN(bracketed...))...)
			slices.Sort(classes)
			value = strings.Join(classes, " ")
		case name == "id" && id != "" && value != id:
			// An id with a hash of what is inside: it only has to differ.
			value = "(another id)"
		case name == "data-flash-sig":
			value = "(hash)"
		case named.MatchString(name):
			value = hashed.ReplaceAllString(value, "-(hash)$1")
		case name == "style":
			value = strings.TrimSuffix(strings.TrimSpace(value), ";") // templ ends it with one
			value = strings.NewReplacer(`url("`, "url(", `")`, ")").Replace(value)
		}
		all = append(all, fmt.Sprintf("%s=%q", name, value))
	}
	slices.Sort(all)
	return all
}

func difference(want, got []string) string {
	var out strings.Builder
	for i := range max(len(want), len(got)) {
		w, g := "(nothing)", "(nothing)"
		if i < len(want) {
			w = want[i]
		}
		if i < len(got) {
			g = got[i]
		}
		if w != g {
			fmt.Fprintf(&out, "  LiveView: %s\n  Go:       %s\n", w, g)
			if strings.Contains(w, "@class") && strings.Contains(g, "@class") {
				a, b := strings.Fields(strings.Trim(w, ` @"`)), strings.Fields(strings.Trim(g, ` @"`))
				fmt.Fprintf(&out, "  only LiveView: %v\n  only Go: %v\n", less(a, b), less(b, a))
				continue
			}
			break // what follows is only out of step
		}
	}
	return out.String()
}

func less(a, b []string) []string {
	return slices.DeleteFunc(slices.Clone(a), func(s string) bool { return slices.Contains(b, s) })
}
