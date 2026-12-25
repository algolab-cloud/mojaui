## Usage

```heex
<.select id="branch" name="branch" label="Branch" placeholder="Choose a branch" options={[{"City centre", "centre"}]} />
```

Or write the items yourself with `select_item/1`, `select_group/1`, `select_label/1` and `select_separator/1`.

## Composition

```text
select
├── select_group
│   ├── select_label
│   └── select_item
└── select_separator
```

## Testing

LiveViewTest's `form/3` does not see this control; send the value with `render_change/2`.
