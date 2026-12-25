## Usage

`item/1` lays out one row: media, content and actions. Give it `navigate`, `patch` or `href` to make the whole row a link.

```heex
<.item variant="outline">
  <.item_content>
    <.item_title>Notifications</.item_title>
    <.item_description>Choose what we tell you about.</.item_description>
  </.item_content>
  <.item_actions>Manage</.item_actions>
</.item>
```

## Composition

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

## Item or field

Use `item/1` to show something. Use `field/1` when the row holds a form control with a label and an error.
