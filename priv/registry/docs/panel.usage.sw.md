## Matumizi

```heex
<.panel>
  <:header title="Mwezi huu" description="Hadi leo" />
  <.facts>
    <:row label="Kifurushi">Kawaida</:row>
  </.facts>
  <:footer>Bei zinajumuisha kodi.</:footer>
</.panel>
```

## Muundo

```text
panel (:header, :footer)
├── facts (:row)
└── band

frame
└── frame_panel
    ├── frame_header: frame_title, frame_description
    └── frame_footer
```

## Panel au card

Tumia `framed={false}` ukurasa ukiwa tayari na visanduku vya kutosha. Tumia `card/1` kwa kitu kinachosimama peke yake.
