# Porting a component

How a component of the LiveView edition (`priv/registry/components/<name>.ex`) gets its Go edition. Read
`CONVENTIONS.md` and `go/README.md` first. The models are `number_input` (a form control with a script), `dialog` (a
widget of UI SDK that stays open while the page changes), `select` (one that the browser owns), `card` (plain parts)
and `copy_button` (the smallest with a script). Read the ones that are like yours, in all four places.

## The files of a component

| File | Holds |
|---|---|
| `go/ui/<name>.templ` | The component |
| `go/cmd/demo/examples/<name>.templ` | Its examples, at the same addresses and with the same ids as on the docs site |
| `go/parity/cases/<name>.exs` | Cases for the LiveView edition |
| `go/parity/<name>.templ` | The same cases in Go |
| `go/parity/<name>.skip` | Only if needed: `example rtl: why it cannot be the same` |
| `e2e/go/skips/<name>.json` | Only if needed: a browser test that has no meaning without LiveView, `[{"title": "...", "why": "..."}]` |

Long ones may be split: `<name>__<part>.templ` or `<name>__<part>.go`. **Edit no other file.** When something shared is
missing or wrong (`moja/`, `ui/ui.go`, another component, `examples.go`, `parity_test.go`), do not work around it with a
copy: finish what you can and say in your report what is needed.

All components share the Go packages `ui`, `examples` and `parity`. So **every name that you declare at the top of a file
begins with the component's name**: `sliderTrack`, `type sliderForm struct`, `templ sliderBasic()`.

**Never write a generated file** (`*_templ.go`, `golden/*.json`, `docs/priv/go/*.json`, `moja/js/hooks/*.js`, `*_gen.go`). There is no second copy of a
script: the one in the `.ex` file is taken out by `go generate ./moja` and runs unchanged.

## Check

```sh
cd go && go run ./internal/check <name> [<name> ...]
```

With `-all` it compares every example, also those that are not kept in the golden file: run it once at the end.

When it is good, `go run ./internal/site` writes what the docs site shows of it (`docs/priv/go/<name>.json`): the code of
each example as a file of its own, and the fields of the props with your comments. An example that needs another one's
declarations gets them too, so keep examples small and apart.

The check renders the LiveView edition (`golden/<name>.json`), formats, generates, vets, compares and draws every example, in a
folder of its own: what someone else is writing at the same time does not disturb it. It is done when it says `all good`.

The comparison is strict: elements, attributes, classes, ids and texts. Every example that the golden file names has to be
there. Read a difference as a mistake in your port, never as one in the test. Do not weaken a case to make it pass.

A test is trusted only after you have seen it fail: change a class in your component, run the check, see it named, put it
back.

## The component

Copy the markup and the class strings exactly. The words of the doc comments are yours: short, for a Go programmer, in
the plain English of the models. Do not copy the long module documentation.

| LiveView | Go |
|---|---|
| `attr :size, default: "md"` | A field of `<Name>Props`. The zero value is the default |
| `attr :show_close, default: true` | The other way round, so that `false` is the default: `HideClose bool` |
| `attr :class`, `attr :rest` | `Class string`, `Attrs templ.Attributes`, spread last, where `@rest` goes |
| `attr :max, default: nil` (a number that may be missing) | `*float64` or `*int`; callers write `new(3.0)` |
| `id`, `name`, `value`, `disabled` and errors of a form control | Embed `Control`. Spread `aria-describedby` and `aria-invalid` from it as `Input` does |
| `attr :on_change` (an event or `%JS{}`) | `OnChange moja.JS`; `moja.On("change", p.OnChange)` or `RootProps.OnChange` |
| `slot :inner_block` | `{ children... }`; a field `Label` or `Content templ.Component` when the markup depends on whether it was given |
| `:erlang.phash2(x)` in an id | `moja.Hash(x)` |
| a part component (`dialog_title`) | A templ of its own: `DialogTitle(p DialogPartProps)`, or `PartProps` when it has only a class |
| a slot that stands once (`:header`) | A field `Header templ.Component`; `if p.Header != nil` |
| a slot that is repeated, with attributes (`:item`) | A slice of structs: `Items []TabsItem`, each with `Content templ.Component` |
| a slot with `:let` | `func(row Row) templ.Component` |
| a list of maps | A slice of a struct of your own, with named fields |
| a map whose order does not matter | Write it in a fixed order: Go's maps have none |
| `variants/2` | `moja.Variants` |
| `cn/1` | `moja.CN` |
| `dgettext("moja_ui", …)`, `dngettext` | `moja.T(ctx, "Page %{page}", "page", 3)`, `moja.TN(ctx, one, other, count)` |
| `raise ArgumentError` | `return failed(fmt.Errorf("Slider %q: …", p.ID))`: no panic |
| `sdk_root` | `moja.Root`. `remount` is `Remount: []any{…}` with the same things in it |
| `MojaUI.SDK.part_attrs()` | `{ moja.PartAttrs()... }` |
| `phx-hook=".Slider"` | The same |
| `phx-click={JS.push(…) \|> …}` | `{ moja.OnClick(moja.Post("…").Then(…))... }` |
| an event name that gets `value: %{id: id}`; a value put into every `push` | `p.OnSelect.From(p.ID)`; `js.EachValue("emoji", "👍")` |
| `MojaUI.JS.open("#x")` | `moja.Open("x")` |
| `phx-mounted={JS.ignore_attributes(…)}` | `{ moja.On("mounted", moja.IgnoreAttributes(…))... }` |
| `phx-update="ignore"`, `phx-debounce="300"`, `phx-value-id`, `data-*` | The same attributes |
| `phx-update="stream"` and a stream | `moja.Stream`, `moja.StreamAt`, `moja.StreamDelete`, on the list and its children |
| `phx-target={@myself}` | Leave it out |
| `<.link navigate={x}>` | `<a href={ x }>` and a field `Href` |
| `<.link patch={x}>` | `<a { moja.PatchLink(x)... }>` and a field `Patch` |
| `Date.utc_today()`, `DateTime.utc_now()` | `moja.Now(ctx)`, never `time.Now()` |
| `Date`, `Time`, `NaiveDateTime` | `time.Time`, with the zero value for none |
| `to_string/1` of a float, `Float.round/2` | `precise(n)` (2.0), `roundTo(n, 2)`: both as Elixir does it |
| `to_string/1` of a number | `decimal(n)` (2.5, 2) or `strconv.Itoa` |
| a number with commas, rounded | `grouped(rounded(n, 2))`, `grouped(strconv.Itoa(n))` |
| `<.icon name="x" />` | `@Icon(IconProps{Name: "x"})` |

- A component that checks its props is a plain `func Name(p NameProps) templ.Component`, which calls a small templ. One with
  nothing to check is a templ.
- A value of an enumeration is checked as in the `.ex` file, and the error names the allowed ones.
- **No package is added.** The standard library and templ are all there is. An app that wants to sort, search or write a
  file does it in Go's own library.
- An address from a caller is written as it is, `href={ p.Href }`: templ refuses `javascript:`. Never `templ.SafeURL` around it. In an
  `<img>` it is `src={ picture(p.Src) }`, which also takes `data:image/…`, and `sound(p.Src)` for a recording. An example writes
  `templ.SafeURL` around a picture of its own, and `drawing(svg)` makes the address of an SVG.
- A hidden input that stands in for a box or a choice that is not ticked comes **after** it (checkbox, rating): `r.FormValue`
  takes the first of a name, where LiveView takes the last. The check does not look at where hidden inputs stand.
- No `templ.Raw` with anything that came from a caller. No `<script>` in a component.
- A `style` that holds a number: `style={ templ.SafeCSS("--value: " + decimal(n)) }` is right only for what the component has
  computed itself.
- Rules of `CONVENTIONS.md` that hold as they are: tokens and no colours, logical directions, every announced text
  translated, no name of a product, a customer or a person.

## The examples

`examples/<name>.templ` has every example of the golden file, with the markup, the ids and the texts of the `.ex` one.
`@id` is `"example"`: the outermost element is `<div id="example" …>`.

- It only shows something: `static("slider/basic", sliderBasic)`.
- It has events: `live("slider/form", func() Example { return &sliderForm{value: "20"} })`. The struct is what the
  assigns were. `handle(e *Event)` is `handle_event`: `e.Name`, `e.get("value")`, `e.int`, `e.all("tags[]")` or `e.all("tags")`
  for a list of plain values (the browser sends several of one name), and `e.json` for an object or a list of objects. `tick(n int)` is there when `tick?` is true. `params(query url.Values)` hears `patch` links.
- `send_update_after(…, [step: 2], 400)` is `e.after(400*time.Millisecond, "step", map[string]any{"step": 2})`, and `handle`
  hears the event `step`.
- `push_event(socket, "name", payload)` is `e.push("name", payload)`.
- The address of a `moja.Post` is the name of the event: `moja.Post("validate")`.
- `tr(ctx, "…")` for `dgettext("examples", …)`, and `trn` for `dngettext`.
- Errors of a field show once it was used: keep the form (`f.form = e.Form`) and ask `moja.Used(f.form, "order[quantity]")`.
- `this_page` and `next_page` are `place(ctx).This` and `place(ctx).Next`.
- Data of an example (a list of orders) is a variable or a function of that file, with the values of the `.ex` one.

## The cases

The golden file compares the examples by itself, in Kiswahili. The cases are for what no example shows: every variant
with every size, every state, each optional slot and attribute left out and given, no items, one item. 5 to 30 cases are
usual. Write `cases/<name>.exs` and `<name>.templ` side by side, with the same names.

## The report

Say, in this order: the files you changed; the last lines of the check, as printed; the test that you saw fail; what was
wrong or impossible; every deviation, with the reason; what someone else has to do in a shared file. A known failure is
never reported as done.
