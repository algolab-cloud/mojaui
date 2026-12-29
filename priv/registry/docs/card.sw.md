Uso wenye mpaka unaokusanya maudhui yanayohusiana.

HTML tu, hakuna JavaScript, isipokuwa kwa `hover="light"`. Sehemu saba, kama shadcn/ui new-york v4: `card/1`, `card_header/1`, `card_title/1`, `card_description/1`, `card_action/1`, `card_content/1` na `card_footer/1`. Tumia unazohitaji.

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

`variant` hubadilisha uso: `outline` haina kivuli, `muted` ni rangi tulivu bila mstari, na `frame` ni sinia tulivu ambalo kila `card_content` ni paneli iliyoinuka, na kichwa na sehemu ya chini vikiwa juu ya sinia. `card_content` yenye `class="p-0"` huacha orodha au jedwali kujaza paneli yake.

`card_action` iko mwishoni mwa kichwa, kando ya jina na maelezo. Kadi ina `rounded-xl`, mpaka na `shadow-sm`; kigezo kimoja, `--card-spacing`, ndicho nafasi ya juu, chini, kati na kando ya sehemu: 1.5rem, au 1rem kwa `size="sm"` (1rem na 0.75rem ndani ya `frame`). Weka yako kwa `class="[--card-spacing:1.25rem]"`. Sehemu unayoongeza mwenyewe hujipanga kwa `px-(--card-spacing)`.

Kichwa cha kadi ni `div`, kama kwenye shadcn. Pale ngazi ya kichwa inapohitajika kwa ukurasa, ipe: `<.card_title role="heading" aria-level="2">`.

`tone` huchora mstari wa rangi kwenye kadi inayojitokeza, kama mpango unaoupendekeza: `primary`, `success` au `destructive`. Sema sababu kwa maneno pia. `animate` huifanya kadi iingie inapoonekana mara ya kwanza.

`hover` huifanya kadi isogee chini ya kielekezi, na vivyo hivyo kibodi ikiwa ndani yake: `lift` huiinua kidogo, na `light` huacha mwanga laini ufuate kielekezi. `light` ina script ndogo na inahitaji `id`. Kadi yenye `overflow-hidden` isiinuke: kata picha iliyo ndani yake.

## Kadi ambayo ni kiungo

Ipe `card_title` `navigate`, `patch` au `href` na kiungo chake hufunika kadi nzima. Ukiwa na `interactive` kadi hujibu kielekezi: mstari na kivuli chake huongezeka kidogo. Hubaki mahali pake.

```heex
<.card interactive>
  <.card_header>
    <.card_title navigate="/orders/1042">Oda 1042</.card_title>
    <.card_action><.button size="sm">Fuatilia</.button></.card_action>
  </.card_header>
</.card>
```

Vitufe vilivyo ndani ya `card_action` na `card_footer` hubaki juu ya kiungo hicho. Kidhibiti kilicho mahali pengine kwenye kadi kinahitaji `class="relative z-10"`.

## Sifa

- `variant`: uso: `default`, `outline`, `muted` au `frame`. `frame`: sinia tulivu lenye kila `card_content` kama paneli iliyoinuka. Kwenye `card` tu.
- `size`: `sm` ina nafasi ndogo na kichwa kidogo, kwa ukurasa wenye kadi nyingi. Kwenye `card` tu.
- `tone`: mstari wa rangi kwa kadi inayojitokeza: `none`, `primary`, `success` au `destructive`. Kwenye `card` tu.
- `interactive`: mstari na kivuli hujibu kielekezi. Kwa kadi ambayo kichwa chake ni kiungo. Kwenye `card` tu.
- `hover`: mwendo chini ya kielekezi na kitovu cha kibodi: `none`, `lift` au `light`. `light` inahitaji `id`. Kwenye `card` tu.
- `id`: inahitajika na `hover="light"`. Kwenye `card` tu.
- `animate`: kadi huingia inapoonekana mara ya kwanza. Kwenye `card` tu.
- `navigate`: kichwa ni kiungo kinachohamia LiveView mpya. Kwenye `card_title` tu.
- `patch`: kichwa ni kiungo kinachosasisha LiveView ya sasa. Kwenye `card_title` tu.
- `href`: kichwa ni kiungo cha kawaida. Kwenye `card_title` tu.
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda. Inatumika kwenye kila sehemu.
- `rest`: sifa nyingine zinazopelekwa kwenye kipengele cha sehemu hiyo. Inatumika kwenye kila sehemu.
- `inner_block`: maudhui ya sehemu hiyo.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Haipati kitovu cha kibodi.
