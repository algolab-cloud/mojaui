## Usage

```heex
<.toggle_group id="align" type="single" value="start" label="Alignment">
  <:item value="start">Start</:item>
  <:item value="end">End</:item>
</.toggle_group>
```

`type` is `single` or `multiple`.

## Composition

```text
toggle_group
└── item (value, label, icon)
```
