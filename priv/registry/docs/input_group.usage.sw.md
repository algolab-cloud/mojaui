## Matumizi

Weka kidhibiti kimoja na viambatisho vingi upendavyo ndani ya `input_group/1`. `align` inaweka kiambatisho `inline-start`, `inline-end`, `block-start` au `block-end`.

```heex
<.input_group>
  <.input_group_addon><.input_group_text>TZS</.input_group_text></.input_group_addon>
  <.input_group_input name="price" aria-label="Bei" />
  <.input_group_addon align="inline-end">
    <.input_group_button>Tumia</.input_group_button>
  </.input_group_addon>
</.input_group>
```

## Muundo

```text
input_group
├── input_group_input au input_group_textarea
└── input_group_addon
    ├── input_group_button
    └── input_group_text
```

## Ufikivu

Kidhibiti bado kinahitaji jina lake; maandishi ya kiambatisho si lebo. Kipe `input_group_button/1` chenye aikoni tu `label`.
