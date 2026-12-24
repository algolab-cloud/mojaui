## Usage

```heex
<.accordion :let={a} id="help" type="single" value="delivery">
  <.accordion_item {a} value="delivery">
    <.accordion_trigger>Uwasilishaji huchukua muda gani?</.accordion_trigger>
    <.accordion_content>Siku tatu hadi tano za kazi.</.accordion_content>
  </.accordion_item>
</.accordion>
```

`value` ni sehemu ambayo seva inaifungua. Kwa `type="multiple"` ni orodha.

## Composition

```text
accordion
└─ accordion_item
   ├─ accordion_trigger
   └─ accordion_content
```

Pitisha `{a}` kutoka `:let` kwa kila kipengee, ili kundi moja lifungue kimoja kwa wakati.

## Ufikikaji

Kila kipengee ni `<details>` ya kawaida: `Enter` na `Space` kwenye kichwa hufungua na kufunga. Fanya kichwa kiwe kifupi na kieleze kilicho ndani.

## Accordion au collapsible

Tumia `accordion` kwa vichwa kadhaa vinavyohusiana. Kwa sehemu moja inayofunguka yenyewe, tumia `collapsible`.
