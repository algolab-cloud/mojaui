## Usage

```heex
<.calendar id="due" value={@due} on_change="due_changed" />
```

`value` is an ISO date string or a `Date`. `month` picks the month shown first.

## Accessibility

The grid is one tab stop: the arrows move by day and week, `PageUp` and `PageDown` by month.

## Calendar or date picker

Use `calendar` when the month should stay on the page. Use `date_picker` for a field that opens it, and `date_input` when people type the date.
