## Usage

```heex
<.date_picker id="due" name="due" label="Due date" />
```

Add `:preset` slots for common choices.

## Range

```heex
<.date_picker id="stay" name="stay" mode="range" periods={~w(this_month last_month)} label="Stay" />
```

The form sends `stay[from]` and `stay[to]`. With a changeset, give each end its own field: `field={@form[:starts_on]} end_field={@form[:ends_on]}`. The popup closes once the last day is chosen.

## Date and time

```heex
<.date_picker id="at" name="at" time label="Delivery" />
```

The value is `"2026-10-16T14:30"`, which a `:naive_datetime` field takes as it is.

## Composition

```text
date_picker
└─ :preset
```

## Accessibility

Give it a `label`; the button reads the chosen date.
