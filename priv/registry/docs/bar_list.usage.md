## Usage

```heex
<.bar_list
  id="channels"
  title="Calls by channel"
  items={[%{label: "Phone", value: 18}, %{label: "Web", value: 7}]}
/>
```

Each item takes `:label`, `:value`, and optionally `:display` and `:tone`.

## Accessibility

The title names the list and every row carries its value and share as text; the bars are decoration.

## Bar list or chart

Use `bar_list` for a ranking of a few named things. Use `chart` for trends over time.
