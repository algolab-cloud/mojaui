## Usage

```heex
<.timeline id="history" label="Order history">
  <.timeline_item id="created" icon="check" title="Order placed" at={~U[2026-01-05 09:00:00Z]} />
</.timeline>
```

## Composition

```text
timeline
└── timeline_item (title, at, day_label, time_label, icon, avatar)
```

## Times

`at` takes a date and time. Pass `day_label` and `time_label` when you want your own words or the person's time zone.
