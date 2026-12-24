## Usage

```heex
<.button_group label="Message actions">
  <.button variant="outline">Reply</.button>
  <.button variant="outline">Forward</.button>
</.button_group>
```

## Composition

```text
button_group
├─ button | input | select
├─ button_group_separator
└─ button_group_text
```

## Accessibility

Give the group a `label`; it has `role="group"`. Each button is its own tab stop.

## Button group or toggle group

A `button_group` holds actions. A `toggle_group` holds a choice that stays selected.
