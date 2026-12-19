Paneli inayoteleza juu ya ukurasa kutoka ukingo mmoja wake.

Daraja C: droo ya UI SDK (`import "moja_ui/drawer"`) yenye `side`, kama `docs/decisions/M0-01-container-strategy.md` ilivyochagua kwa paneli hii. Mkakati: attrs, kwa hiyo fomu, safu zinazoingia na masasisho ya seva ndani yake yanafanya kazi ikiwa wazi.

```heex
<.sheet id="filters" side="end" open={@filtering} on_open_change="filtering">
  <.sheet_trigger for="filters" variant="outline">Vichujio</.sheet_trigger>
  <.sheet_content for="filters">
    <.sheet_header>
      <.sheet_title for="filters">Vichujio</.sheet_title>
      <.sheet_description for="filters">Punguza orodha.</.sheet_description>
    </.sheet_header>
    …
    <.sheet_footer>
      <.sheet_close for="filters"><.button variant="outline">Tayari</.button></.sheet_close>
    </.sheet_footer>
  </.sheet_content>
</.sheet>
```

`side` ni `start`, `end` (kwa kawaida), `top` au `bottom`. `start` na `end` hufuata mwelekeo wa ukurasa: kwenye ukurasa wa kulia-kwenda-kushoto `end` ni ukingo wa kushoto. Paneli ina pembe za mraba na inagusa ukingo wake, ikiwa na mpaka wa 1 px upande wa ndani tu. Paneli ya pembeni ni `w-3/4`, isiyozidi `sm:max-w-sm`; ya juu au ya chini ina upana wa ukurasa na urefu wa maudhui yake. Kubadilisha upana, tumia `data-[side=right]:sm:max-w-md` na `data-[side=left]:sm:max-w-md`.

Kila sehemu inapokea `for`, yaani `id` ya `sheet` yake, na kutengeneza `id` yake kutoka kwake (`filters-content`, `filters-title`…), kwa sababu UI SDK inahitaji `id` thabiti kutoka kwa seva kwenye kila sehemu. Maudhui yamo ndani ya eneo (`filters-viewport`) linalotolewa na seva; vinginevyo UI SDK ingeweka eneo lake, na sasisho linalofuata lingeyatoa maudhui humo.

`sheet_title` inahitajika ndani ya `sheet_content`: UI SDK inaelekeza `aria-labelledby` ya maudhui kwake. `sheet_description` inakuwa `aria-describedby`.

## Kufungua na kufunga

- Mtumiaji huifungua kwa kitufe cha kufungua, na huifunga kwa Escape, kubofya nje, kuivuta kuelekea ukingo wake, kitufe cha kufunga pembeni au `sheet_close`.
- Seva ndiyo inayomiliki `open`. Ikibadilisha, paneli hufunguka au hufungwa bila tukio lolote kurudi. `MojaUI.JS.open("#filters")` na `MojaUI.JS.close("#filters")` hufanya hivyo hivyo kwenye kivinjari tu.
- Mtumiaji akiifungua au kuifunga, `on_open_change` inapokea `%{"id" => "filters", "open" => false}`.

## Sifa

### sheet

- `id`: `id` ya paneli. Kila sehemu inaipokea kama `for` na kutengeneza `id` yake kutoka kwake.
- `side`: ukingo inakotokea. `start` na `end` hufuata mwelekeo wa ukurasa.
- `open`: kama paneli iko wazi. Seva ndiyo inayoimiliki; ikibadilisha, hakuna tukio linalorudi.
- `on_open_change`: jina la tukio au `%JS{}`, linalotumwa mtumiaji akifungua au kufunga: `%{"id" => id, "open" => boolean}`.
- `target`: `phx-target` ya `on_open_change`.
- `class`: madarasa ya ziada kwenye kifuniko, ambacho ni `display: contents`.
- `rest`: sifa nyingine kwenye kifuniko.
- `inner_block`: sehemu za paneli.

### sheet_trigger

- `for`: `id` ya `sheet` ambayo sehemu hii ni yake.
- `variant`: mwonekano wa kitufe, kama kwenye `button`: `default`, `outline`, `secondary`, `ghost`…
- `size`: ukubwa wa kitufe, kama kwenye `button`.
- `label`: jina la kitufe kwa teknolojia saidizi. Linahitajika kitufe kikionyesha aikoni tu.
- `class`: madarasa ya ziada kwenye kitufe.
- `rest`: sifa nyingine kwenye kitufe.
- `inner_block`: maudhui ya kitufe.

### sheet_close

- `for`: `id` ya `sheet` ambayo sehemu hii ni yake.
- `id`: kwa kawaida ni `"<for>-close"`. Kila `sheet_close` nyingine ndani ya paneli moja ipewe `id` yake.
- `class`: madarasa ya ziada kwenye sehemu.
- `rest`: sifa nyingine kwenye sehemu.
- `inner_block`: kitufe kimoja (`<.button>` au `<button>`), kinachofunga paneli.

### sheet_content

- `for`: `id` ya `sheet` ambayo sehemu hii ni yake.
- `show_close`: huonyesha kitufe cha kufunga pembeni.
- `close_label`: jina la kitufe cha kufunga kwa teknolojia saidizi. Kwa kawaida ni neno "Funga" lililotafsiriwa.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine kwenye maudhui.
- `inner_block`: maudhui ya paneli.

### sheet_header

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: kichwa na maelezo.

### sheet_footer

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: vitufe vya mwisho.

### sheet_title

- `for`: `id` ya `sheet` ambayo sehemu hii ni yake.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: kichwa cha paneli.

### sheet_description

- `for`: `id` ya `sheet` ambayo sehemu hii ni yake.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: maelezo ya paneli.

## Kibodi

Mtindo: Dialog (Modal)

| Kitufe | Kitendo |
| --- | --- |
| `Tab` | Huhamishia kitovu kwenye kipengele kinachofuata ndani ya paneli; kutoka cha mwisho, hurudi cha kwanza |
| `Shift + Tab` | Huhamishia kitovu kwenye kipengele kilichotangulia ndani ya paneli; kutoka cha kwanza, huenda cha mwisho |
| `Escape` | Hufunga paneli na kurudisha kitovu kwenye kitufe cha kufungua |
