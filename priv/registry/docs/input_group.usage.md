## Usage

Put one control and any number of addons inside `input_group/1`. `align` places an addon at the `inline-start`, `inline-end`, `block-start` or `block-end`.

```heex
<.input_group>
  <.input_group_addon><.input_group_text>TZS</.input_group_text></.input_group_addon>
  <.input_group_input name="price" aria-label="Price" />
  <.input_group_addon align="inline-end">
    <.input_group_button>Apply</.input_group_button>
  </.input_group_addon>
</.input_group>
```

## Composition

```text
input_group
├── input_group_input or input_group_textarea
└── input_group_addon
    ├── input_group_button
    └── input_group_text
```

## Accessibility

The control still needs its own name; addon text is not a label. Give an icon-only `input_group_button/1` a `label`.
