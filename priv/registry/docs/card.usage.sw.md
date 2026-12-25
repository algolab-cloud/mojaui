## Usage

```heex
<.card>
  <.card_header>
    <.card_title>Salio</.card_title>
    <.card_description>Deni kwenye akaunti</.card_description>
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

Tumia sehemu unazohitaji tu.

## Ufikikaji

Kichwa ni `div`. Kikiwa ni kichwa cha ukurasa, ongeza `role="heading"` na `aria-level`.
