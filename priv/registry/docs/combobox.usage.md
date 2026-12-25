## Usage

```heex
<.combobox id="fruit" name="fruit" label="Fruit" options={[{"Mango", "mango"}]} />
```

With `on_search` the server searches; `multiple` takes a list. `clearable` adds a button that empties it.

## Two shapes

The default is a button that opens a search. `variant="input"` puts the text field on the page; with `multiple`, the choices are chips in it.

```heex
<.combobox
  id="towns"
  name="towns"
  variant="input"
  multiple
  label="Towns"
  options={[{"Arusha", "arusha"}, {"Mwanza", "mwanza"}]}
/>
```

## Composition

```text
combobox
├─ :leading
└─ :item
```

An `:item` slot draws an option and is given what you passed for it, so an option may be a map with a picture or a second line. Results of a server search show their label only.

## Accessibility

Give it a `label`. The arrows move through the options and `Enter` chooses.

## Combobox or select

Use `select` for a short list and `combobox` when people need to search.
