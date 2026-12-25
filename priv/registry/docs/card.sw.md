Uso wenye mpaka unaokusanya maudhui yanayohusiana.

Daraja A: HTML tu, hakuna JavaScript. Sehemu saba, kama shadcn/ui new-york v4: `card/1`, `card_header/1`, `card_title/1`, `card_description/1`, `card_action/1`, `card_content/1` na `card_footer/1`. Tumia unazohitaji.

```heex
<.card class="w-96">
  <.card_header>
    <.card_title>Salio</.card_title>
    <.card_description>Kinachodaiwa kwenye akaunti</.card_description>
    <.card_action><.button variant="link">Maelezo</.button></.card_action>
  </.card_header>
  <.card_content>TZS 1,240,000</.card_content>
  <.card_footer class="gap-2">
    <.button>Lipa</.button>
    <.button variant="outline">Taarifa ya akaunti</.button>
  </.card_footer>
</.card>
```

`card_action` iko mwishoni mwa kichwa, kando ya jina na maelezo. Kadi ina `rounded-xl`, mpaka na `shadow-sm`; kigezo kimoja, `--card-spacing`, ndicho nafasi ya juu, chini, kati na kando ya sehemu: 1.5rem, au 1rem kwa `size="sm"`. Weka yako kwa `class="[--card-spacing:1.25rem]"`. Sehemu unayoongeza mwenyewe hujipanga kwa `px-(--card-spacing)`.

Kichwa cha kadi ni `div`, kama kwenye shadcn. Pale ngazi ya kichwa inapohitajika kwa ukurasa, ipe: `<.card_title role="heading" aria-level="2">`.

## Sifa

- `size`: `sm` ina nafasi ndogo na kichwa kidogo, kwa ukurasa wenye kadi nyingi. Kwenye `card` tu.
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda. Inatumika kwenye kila sehemu.
- `rest`: sifa nyingine zinazopelekwa kwenye kipengele cha sehemu hiyo. Inatumika kwenye kila sehemu.
- `inner_block`: maudhui ya sehemu hiyo.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Haipati kitovu cha kibodi.
