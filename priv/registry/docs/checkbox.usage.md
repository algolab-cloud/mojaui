## Usage

```heex
<.field :let={c} id="news" name="news" orientation="horizontal" label="Send me news">
  <.checkbox {c} />
</.field>
```

Unticked, a single box sends `"false"`, so the field is always present.

## Accessibility

Always give a box a label, or `aria-label` in a table. `Space` ticks it.

## Checkbox or switch

A `checkbox` is chosen and then submitted. A `switch` takes effect at once.
