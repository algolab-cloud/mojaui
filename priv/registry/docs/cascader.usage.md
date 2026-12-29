## Usage

An option is `{label, value}`, or `{label, value, children}` for one with a level under it.

```heex
<.cascader
  id="place"
  name="place"
  label="Ward"
  levels={["Region", "District", "Ward"]}
  options={[
    {"Dar es Salaam", "dar", [{"Ilala", "ilala", [{"Upanga", "upanga"}, {"Kariakoo", "kariakoo"}]}]},
    {"Arusha", "arusha", [{"Karatu", "karatu", [{"Rhotia", "rhotia"}]}]}
  ]}
/>
```

## Levels side by side

```heex
<.cascader id="goods" name="goods" view="columns" any_level clearable label="Goods" options={[{"Roof", "roof", [{"Sheets", "sheets"}, {"Nails", "nails"}]}]} />
```

`any_level` lets a person choose a whole group too. On a phone the levels stay one after the other.

## One value, and only one of its kind

The form sends the `value` of the chosen option, not the levels above it; `path/2` gives those. Every value must be the only one of its kind in the whole tree, so use an id and not a name: two places may share a name.

## Very long lists

The whole tree goes to the browser. Past some thousands of options, search on the server with a `combobox/1`.
