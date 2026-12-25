## Usage

```heex
<.panel>
  <:header title="This month" description="Up to today" />
  <.facts>
    <:row label="Plan">Standard</:row>
  </.facts>
  <:footer>Prices include tax.</:footer>
</.panel>
```

## Composition

```text
panel (:header, :footer)
├── facts (:row)
└── band

frame
└── frame_panel
    ├── frame_header: frame_title, frame_description
    └── frame_footer
```

## Panel or card

Use `framed={false}` when the page already has enough boxes. Use a `card/1` for a thing that stands alone.
