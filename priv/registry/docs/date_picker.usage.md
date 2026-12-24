## Usage

```heex
<.date_picker id="due" name="due" label="Due date" />
```

Add `:preset` slots for common choices. There is no range mode: use two pickers.

## Composition

```text
date_picker
└─ :preset
```

## Accessibility

Give it a `label`; the button reads the chosen date.
