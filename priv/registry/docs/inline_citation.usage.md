## Usage

```heex
<p>
  Turn the beans often in the first days.
  <.hover_card id="cite-1">
    <.hover_card_trigger>
      <.badge variant="secondary" href="#source-1" aria-label="Source 1: Drying coffee">1</.badge>
    </.hover_card_trigger>
    <.hover_card_content>Drying coffee on raised beds</.hover_card_content>
  </.hover_card>
</p>
```

Keep a list of the sources under the text. The number is a link to it, so nothing is lost where nothing can hover.

## Composition

```text
hover_card
├── hover_card_trigger
│   └── badge (a link to the source)
└── hover_card_content
```

## Accessibility

A number alone says nothing: name the link by its source with `aria-label`.
