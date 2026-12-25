## Usage

```heex
<.calendar id="due" value={@due} on_change="due_changed" />
```

`value` is an ISO date string or a `Date`. `month` picks the month shown first.

```heex
<.calendar id="stay" mode="range" months={2} value={@stay} on_change="stay_changed" />
```

`mode="multiple"` and `mode="range"` take and send a list of dates: `["2026-10-12", "2026-10-16"]`. A range may also be a `Date.Range` or `{from, to}`. The server hears of a range once, when both ends are chosen.

## Accessibility

The grid is one tab stop: the arrows move by day and week, `PageUp` and `PageDown` by month. In a range, `Escape` drops a first day that has no last day yet. `show_week_numbers` also names each row for screen readers.

## Calendar or date picker

Use `calendar` when the month should stay on the page. Use `date_picker` for a field that opens it, and `date_input` when people type the date.
