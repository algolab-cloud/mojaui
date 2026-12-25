## Usage

```heex
<div>
  Turn the beans often in the first days.
  <.hover_card id="cite-1">
    <.hover_card_trigger>
      <.badge variant="secondary" href="#source-1" aria-label="Source 1: Drying coffee">1</.badge>
    </.hover_card_trigger>
    <.hover_card_content>Drying coffee on raised beds</.hover_card_content>
  </.hover_card>
</div>
```

Keep a list of the sources under the text. The number is a link to it, so nothing is lost where nothing can hover.

Put the sentence in a `div`. The card is a `div` too, and a browser ends a `p` where one begins.

## Composition

```text
hover_card
├── hover_card_trigger
│   └── badge (a link to the source)
└── hover_card_content
```

## Accessibility

A number alone says nothing: name the link by its source with `aria-label`.
