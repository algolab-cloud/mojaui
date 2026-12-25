## Usage

```heex
<.radio_group name="delivery" value="standard" aria-label="Delivery">
  <:item value="standard" label="Standard" />
  <:item value="same_day" label="Same day" />
</.radio_group>
```

## Composition

```text
radio_group
└── item (value, label, description)
```

## Radio group, select or segmented

Use radios for up to about five choices worth seeing together. For more, use `select/1`.
