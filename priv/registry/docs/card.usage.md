## Usage

```heex
<.card>
  <.card_header>
    <.card_title>Balance</.card_title>
    <.card_description>Owed on the account</.card_description>
  </.card_header>
  <.card_content>TZS 1,240,000</.card_content>
</.card>
```

## Composition

```text
card
├─ card_header
│  ├─ card_title
│  ├─ card_description
│  └─ card_action
├─ card_content
└─ card_footer
```

Use only the parts you need.

## Accessibility

The title is a `div`. Where it is a heading of the page, add `role="heading"` and `aria-level`.
