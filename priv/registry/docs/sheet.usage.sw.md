## Matumizi

Kila sehemu inapokea `for` yenye id ya sheet.

```heex
<.sheet id="details">
  <.sheet_trigger for="details">Maelezo</.sheet_trigger>
  <.sheet_content for="details">
    <.sheet_header>
      <.sheet_title for="details">Oda 1042</.sheet_title>
      <.sheet_description for="details">Imewekwa asubuhi hii.</.sheet_description>
    </.sheet_header>
  </.sheet_content>
</.sheet>
```

## Muundo

```text
sheet
├── sheet_trigger
└── sheet_content
    ├── sheet_header: sheet_title, sheet_description
    ├── sheet_footer
    └── sheet_close
```
