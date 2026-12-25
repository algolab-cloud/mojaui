## Usage

```heex
<.field :let={c} id="email" name="email" label="Email">
  <.input {c} type="email" />
</.field>
```

Spread `{c}` onto the control; it carries the id, value and ARIA attributes.

## Composition

```text
field
└─ input | textarea | select | checkbox | switch | slider
```

## Accessibility

An error is announced when it appears and marks the control `aria-invalid`.
