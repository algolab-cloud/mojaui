## Usage

```heex
<.field :let={c} id="email" name="email" label="Barua pepe">
  <.input {c} type="email" />
</.field>
```

Eneza `{c}` kwenye kidhibiti; inabeba kitambulisho, thamani na sifa za ARIA.

## Composition

```text
field
└─ input | textarea | select | checkbox | switch | slider
```

## Ufikikaji

Kosa linatangazwa linapotokea na kidhibiti kinawekwa `aria-invalid`.
