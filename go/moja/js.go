package moja

import (
	"encoding/json"
	"fmt"
	"maps"
	"net/http"
	"slices"
	"strings"
	"unicode/utf16"

	"github.com/a-h/templ"
)

// JS is what happens when the person does something, or what the server wants
// done with its answer: a request, a focus, an attribute that changes. It is
// made with the functions below and put together with Then:
//
//	moja.Post("/orders/3/pay")
//	moja.Close("edit").Then(moja.Post("/orders").Target("#orders"))
//
// Components take one as OnChange, OnSelect and so on. On puts one on any
// element. The empty JS does nothing.
type JS struct{ commands []command }

type command struct {
	name string
	args map[string]any
}

func do(name string, args map[string]any) JS { return JS{[]command{{name, args}}} }

// with is the command, and the elements it is for, when they are not the one
// that the JS is on.
func with(name, to string, args map[string]any) JS {
	if closest, ok := strings.CutPrefix(to, "closest "); ok {
		args["to"] = map[string]string{"closest": closest}
	} else if find, ok := strings.CutPrefix(to, "find "); ok {
		args["to"] = map[string]string{"inner": find}
	} else if to != "" {
		args["to"] = to
	}
	return do(name, args)
}

// Post sends a request to the address with htmx. The fields of the form around
// the element go with it, and what the component adds, such as id and value.
//
// The answer goes where hx-target and hx-swap say, on the element or around
// it, as for any request of htmx; Target and Swap say it here instead. With
// none of them nothing is replaced: the answer can still bring out-of-band
// parts and commands (Trigger).
func Post(address string) JS { return do("push", map[string]any{"event": address}) }

// Target is the CSS selector of what the answer of the last Post replaces.
func (j JS) Target(selector string) JS { return j.last("target", selector) }

// Swap is how: patch, innerHTML, outerHTML ... (hx-swap).
func (j JS) Swap(how string) JS { return j.last("swap", how) }

// Value is sent with the last Post.
func (j JS) Value(name string, value any) JS {
	values := map[string]any{}
	if n := len(j.commands); n > 0 {
		given, _ := j.commands[n-1].args["value"].(map[string]any)
		maps.Copy(values, given)
	}
	values[name] = value
	return j.last("value", values)
}

// EachValue is sent with every Post of j.
func (j JS) EachValue(name string, value any) JS {
	all := slices.Clone(j.commands)
	for i, c := range all {
		if c.name == "push" {
			all[i] = JS{[]command{c}}.Value(name, value).commands[0]
		}
	}
	return JS{all}
}

// From tells the server which component a Post comes from, unless the caller has
// said more about it than where it goes.
func (j JS) From(id string) JS {
	if len(j.commands) == 1 && j.commands[0].name == "push" && len(j.commands[0].args) == 1 {
		return j.Value("id", id)
	}
	return j
}

func (j JS) last(name string, value any) JS {
	n := len(j.commands) - 1
	if n < 0 || j.commands[n].name != "push" {
		panic("moja: Target, Swap and Value come after a Post")
	}
	args := maps.Clone(j.commands[n].args)
	args[name] = value
	return JS{append(slices.Clone(j.commands[:n]), command{"push", args})}
}

// Then does these after j.
func (j JS) Then(more ...JS) JS {
	all := slices.Clone(j.commands)
	for _, next := range more {
		all = append(all, next.commands...)
	}
	return JS{all}
}

// IsZero says that there is nothing to do.
func (j JS) IsZero() bool { return len(j.commands) == 0 }

// Open opens the widget with this id.
func Open(id string) JS { return Dispatch("moja:open", byID(id), nil) }

// Close closes the widget with this id.
func Close(id string) JS { return Dispatch("moja:close", byID(id), nil) }

// Toggle opens the widget with this id when it is closed, and closes it when
// it is open.
func Toggle(id string) JS { return Dispatch("moja:toggle", byID(id), nil) }

// SetValue gives a widget its value. An empty one clears it. The page sends no
// change back.
func SetValue(id string, value any) JS {
	return Dispatch("moja:set-value", byID(id), map[string]any{"value": value})
}

func byID(id string) string {
	for _, r := range id {
		if r != '-' && r != '_' && (r < '0' || r > '9') && (r < 'a' || r > 'z') && (r < 'A' || r > 'Z') {
			return fmt.Sprintf("[id=%q]", id)
		}
	}
	return "#" + id
}

// Dispatch sends an event of the browser to an element.
func Dispatch(event, to string, detail map[string]any) JS {
	args := map[string]any{"event": event}
	if len(detail) > 0 {
		args["detail"] = detail
	}
	return with("dispatch", to, args)
}

// Event tells the scripts of the page something, as push_event does in
// LiveView: a hook hears it with handleEvent, and any script as `phx:name` on
// the window.
func Event(name string, payload any) JS {
	return do("event", map[string]any{"name": name, "payload": payload})
}

// Focus, and the commands after it, take a CSS selector, as htmx does: "#id",
// or "closest li" and "find input" from the element that the JS is on. An empty
// one is that element.
func Focus(to string) JS { return with("focus", to, map[string]any{}) }

// FocusFirst focuses the first thing inside that can have the focus.
func FocusFirst(to string) JS { return with("focus_first", to, map[string]any{}) }

func SetAttribute(name, value, to string) JS {
	return with("set_attr", to, map[string]any{"attr": []string{name, value}})
}

func RemoveAttribute(name, to string) JS {
	return with("remove_attr", to, map[string]any{"attr": name})
}

// ToggleAttribute changes the attribute between two values, or with one value
// takes it away and gives it back.
func ToggleAttribute(name string, values []string, to string) JS {
	return with("toggle_attr", to, map[string]any{"attr": append([]string{name}, values...)})
}

// IgnoreAttributes keeps an answer from changing attributes that the browser
// owns. A name may hold one *. It belongs in phx-mounted.
func IgnoreAttributes(names ...string) JS { return ignoreAttributes("", names) }

func ignoreAttributes(to string, names []string) JS {
	return with("ignore_attrs", to, map[string]any{"attrs": names})
}

// Transition is the classes while something moves, at its start and at its end.
type Transition struct {
	Run, Start, End string
	// Milliseconds, 200 when it is 0.
	Time int
}

func (t Transition) args() map[string]any {
	args := map[string]any{}
	if t.Run != "" {
		args["transition"] = [][]string{strings.Fields(t.Run), strings.Fields(t.Start), strings.Fields(t.End)}
	}
	if t.Time != 0 {
		args["time"] = t.Time
	}
	return args
}

func Show(to string, t Transition) JS { return with("show", to, t.args()) }
func Hide(to string, t Transition) JS { return with("hide", to, t.args()) }

func AddClass(names, to string) JS {
	return with("add_class", to, map[string]any{"names": strings.Fields(names)})
}

func RemoveClass(names, to string) JS {
	return with("remove_class", to, map[string]any{"names": strings.Fields(names)})
}

func ToggleClass(names, to string) JS {
	return with("toggle_class", to, map[string]any{"names": strings.Fields(names)})
}

// Visit loads another page as a link with hx-push-url does.
func Visit(href string) JS {
	return do("navigate", map[string]any{"href": href, "replace": false})
}

// MarshalJSON writes what LiveView's JS writes, which the scripts of the
// components read and add to.
func (j JS) MarshalJSON() ([]byte, error) {
	all := make([][2]any, len(j.commands))
	for i, c := range j.commands {
		all[i] = [2]any{c.name, c.args}
	}
	return json.Marshal(all)
}

// String is the JS as an attribute holds it. The empty JS is "".
func (j JS) String() string {
	if j.IsZero() {
		return ""
	}
	out, err := json.Marshal(j)
	if err != nil {
		panic(fmt.Sprintf("moja: a value that is not JSON: %v", err))
	}
	return string(out)
}

// On is the attribute that runs js when the person does this to the element:
// click, change, submit, keydown, blur ..., or mounted and remove. Use it as
// the Attrs of a component, or spread it on an element of your own.
func On(event string, js JS) templ.Attributes {
	if js.IsZero() {
		return templ.Attributes{}
	}
	value := js.String()
	// A Post alone is its address: phx-click="save".
	if one := js.commands[0]; len(js.commands) == 1 && one.name == "push" && len(one.args) == 1 {
		value = one.args["event"].(string)
	}
	return templ.Attributes{"phx-" + event: value}
}

// OnClick is On("click", js).
func OnClick(js JS) templ.Attributes { return On("click", js) }

// Attrs puts attributes together. Of two with one name the later one counts.
func Attrs(all ...templ.Attributes) templ.Attributes {
	sum := templ.Attributes{}
	for _, one := range all {
		maps.Copy(sum, one)
	}
	return sum
}

// Trigger sends js with the answer to a request of htmx: it runs once the
// answer is on the page. Call it before the body is written. A second call
// adds to the first.
func Trigger(w http.ResponseWriter, js ...JS) error {
	const header = "Moja-Trigger"
	all := JS{}.Then(js...)
	if all.IsZero() {
		return nil
	}
	body, err := json.Marshal(all)
	if err != nil {
		return err
	}
	if before := w.Header().Get(header); before != "" {
		w.Header().Set(header, strings.TrimSuffix(before, "]")+","+strings.TrimPrefix(ascii(string(body)), "["))
		return nil
	}
	w.Header().Set(header, ascii(string(body)))
	return nil
}

// A header is read as Latin-1, so other letters are written as JSON escapes.
func ascii(s string) string {
	var out strings.Builder
	for _, r := range s {
		if r < 0x80 {
			out.WriteRune(r)
			continue
		}
		for _, unit := range utf16.Encode([]rune{r}) {
			fmt.Fprintf(&out, `\u%04x`, unit)
		}
	}
	return out.String()
}
