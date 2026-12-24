## Matumizi

```heex
<.select id="branch" name="branch" label="Tawi" placeholder="Chagua tawi" options={[{"Katikati ya mji", "centre"}]} />
```

Au andika vipengee mwenyewe kwa `select_item/1`, `select_group/1`, `select_label/1` na `select_separator/1`.

## Muundo

```text
select
├── select_group
│   ├── select_label
│   └── select_item
└── select_separator
```

## Majaribio

`form/3` ya LiveViewTest haioni kidhibiti hiki; tuma thamani kwa `render_change/2`.
