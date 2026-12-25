## Usage

`kbd/1` draws one key. `kbd_group/1` keeps the keys of a shortcut together.

```heex
<.kbd_group>
  <.kbd>Ctrl</.kbd>
  <.kbd>K</.kbd>
</.kbd_group>
```

## Composition

```text
kbd_group
└── kbd
```

## Accessibility

When a key shows a symbol, give it a `label` with the key's name. A `kbd` only shows a shortcut; your code must still handle it.
