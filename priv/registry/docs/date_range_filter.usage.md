## Usage

```heex
<.date_range_filter
  id="range"
  preset={@preset}
  from={@from}
  to={@to}
  options={[{"This month", "month"}, {"Custom", "custom"}]}
  on_change="range"
/>
```

The server turns a preset into `from` and `to`.

## Accessibility

Each control has its own name; keep the `summary` short.
