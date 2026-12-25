## Matumizi

```heex
<div>
  Geuza buni mara nyingi siku za kwanza.
  <.hover_card id="cite-1">
    <.hover_card_trigger>
      <.badge variant="secondary" href="#source-1" aria-label="Chanzo 1: Kukausha kahawa">1</.badge>
    </.hover_card_trigger>
    <.hover_card_content>Kukausha kahawa kwenye vichanja</.hover_card_content>
  </.hover_card>
</div>
```

Weka orodha ya vyanzo chini ya maandishi. Namba ni kiungo cha orodha hiyo, kwa hiyo hakuna kinachokosekana pasipo na kiashiria.

Weka sentensi ndani ya `div`. Kadi nayo ni `div`, na kivinjari hufunga `p` pale `div` inapoanza.

## Muundo

```text
hover_card
├── hover_card_trigger
│   └── badge (kiungo cha chanzo)
└── hover_card_content
```

## Ufikikaji

Namba peke yake haisemi kitu: kipe kiungo jina la chanzo kwa `aria-label`.
