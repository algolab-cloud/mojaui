## Usage

A `hover_card/1` previews what is behind a link. The trigger should be a real link or button, so the card also opens from the keyboard.

```heex
<.hover_card id="profile">
  <.hover_card_trigger>
    <a href="/team">Front desk</a>
  </.hover_card_trigger>
  <.hover_card_content>Answering calls until 18:00.</.hover_card_content>
</.hover_card>
```

## Composition

```text
hover_card
├── hover_card_trigger
└── hover_card_content
```

## Hover card, tooltip or popover

A tooltip names a control in a few words. A hover card previews where a link leads. A popover holds things to press or fill in. Never put the only copy of something important in a hover card: touch screens may not show it.
