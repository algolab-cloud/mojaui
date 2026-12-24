## Matumizi

`item/1` inapanga safu moja: picha, maudhui na vitendo. Ipe `navigate`, `patch` au `href` ili safu nzima iwe kiungo.

```heex
<.item variant="outline">
  <.item_content>
    <.item_title>Arifa</.item_title>
    <.item_description>Chagua tunachokujulisha.</.item_description>
  </.item_content>
  <.item_actions>Simamia</.item_actions>
</.item>
```

## Muundo

```text
item_group
├── item
│   ├── item_header
│   ├── item_media
│   ├── item_content
│   │   ├── item_title
│   │   └── item_description
│   ├── item_actions
│   └── item_footer
└── item_separator
```

## Item au field

Tumia `item/1` kuonyesha kitu. Tumia `field/1` safu inapobeba kidhibiti cha fomu chenye lebo na kosa.
