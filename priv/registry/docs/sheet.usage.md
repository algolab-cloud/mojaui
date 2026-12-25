## Usage

Every part takes `for` with the sheet's id.

```heex
<.sheet id="details">
  <.sheet_trigger for="details">Details</.sheet_trigger>
  <.sheet_content for="details">
    <.sheet_header>
      <.sheet_title for="details">Order 1042</.sheet_title>
      <.sheet_description for="details">Placed this morning.</.sheet_description>
    </.sheet_header>
  </.sheet_content>
</.sheet>
```

## Composition

```text
sheet
├── sheet_trigger
└── sheet_content
    ├── sheet_header: sheet_title, sheet_description
    ├── sheet_footer
    └── sheet_close
```
