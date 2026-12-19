Paneli inayopanda kutoka chini ya skrini na inayoweza kuvutwa chini kuifunga.

Daraja C: droo ya UI SDK (`import "moja_ui/drawer"`). Mkakati: attrs, kwa hiyo fomu, safu zinazoingia na masasisho ya seva ndani yake yanafanya kazi ikiwa wazi (`docs/decisions/M0-01-container-strategy.md`).

```heex
<.drawer id="goal" open={@editing} on_open_change="editing">
  <.drawer_trigger for="goal" variant="outline">Weka lengo</.drawer_trigger>
  <.drawer_content for="goal">
    <.drawer_header>
      <.drawer_title for="goal">Lengo la mazoezi</.drawer_title>
      <.drawer_description for="goal">Weka lengo lako la kila siku.</.drawer_description>
    </.drawer_header>
    …
    <.drawer_footer>
      <.button phx-click="save">Wasilisha</.button>
      <.drawer_close for="goal"><.button variant="outline">Ghairi</.button></.drawer_close>
    </.drawer_footer>
  </.drawer_content>
</.drawer>
```

Hii ni paneli ya chini ya droo ya shadcn: ina upana wa ukurasa, pembe za juu zilizopinda (`rounded-t-lg`), urefu usiozidi asilimia 80 ya skrini, na kishikio juu yake. Kishikio kinaonyesha tu kwamba paneli inaweza kuvutwa; si kidhibiti. Kwa paneli kutoka ukingo mwingine tumia `sheet`.

Kila sehemu inapokea `for`, yaani `id` ya `drawer` yake, na kutengeneza `id` yake kutoka kwake (`goal-content`, `goal-title`…), kwa sababu UI SDK inahitaji `id` thabiti kutoka kwa seva kwenye kila sehemu. Maudhui yamo ndani ya eneo (`goal-viewport`) linalotolewa na seva; vinginevyo UI SDK ingeweka eneo lake, na sasisho linalofuata lingeyatoa maudhui humo.

`drawer_title` inahitajika ndani ya `drawer_content`: UI SDK inaelekeza `aria-labelledby` ya maudhui kwake. `drawer_description` inakuwa `aria-describedby`.

## Kufungua na kufunga

- Mtumiaji huifungua kwa kitufe cha kufungua, na huifunga kwa Escape, kubofya nje, kuivuta chini au `drawer_close`.
- Seva ndiyo inayomiliki `open`. Ikibadilisha, paneli hufunguka au hufungwa bila tukio lolote kurudi. `MojaUI.JS.open("#goal")` na `MojaUI.JS.close("#goal")` hufanya hivyo hivyo kwenye kivinjari tu.
- Mtumiaji akiifungua au kuifunga, `on_open_change` inapokea `%{"id" => "goal", "open" => false}`.

## Sifa

### drawer

- `id`: `id` ya paneli. Kila sehemu inaipokea kama `for` na kutengeneza `id` yake kutoka kwake.
- `open`: kama paneli iko wazi. Seva ndiyo inayoimiliki; ikibadilisha, hakuna tukio linalorudi.
- `on_open_change`: jina la tukio au `%JS{}`, linalotumwa mtumiaji akifungua au kufunga: `%{"id" => id, "open" => boolean}`.
- `target`: `phx-target` ya `on_open_change`.
- `class`: madarasa ya ziada kwenye kifuniko, ambacho ni `display: contents`.
- `rest`: sifa nyingine kwenye kifuniko.
- `inner_block`: sehemu za paneli.

### drawer_trigger

- `for`: `id` ya `drawer` ambayo sehemu hii ni yake.
- `variant`: mwonekano wa kitufe, kama kwenye `button`: `default`, `outline`, `secondary`, `ghost`…
- `size`: ukubwa wa kitufe, kama kwenye `button`.
- `label`: jina la kitufe kwa teknolojia saidizi. Linahitajika kitufe kikionyesha aikoni tu.
- `class`: madarasa ya ziada kwenye kitufe.
- `rest`: sifa nyingine kwenye kitufe.
- `inner_block`: maudhui ya kitufe.

### drawer_close

- `for`: `id` ya `drawer` ambayo sehemu hii ni yake.
- `id`: kwa kawaida ni `"<for>-close"`. Kila `drawer_close` nyingine ndani ya paneli moja ipewe `id` yake.
- `class`: madarasa ya ziada kwenye sehemu.
- `rest`: sifa nyingine kwenye sehemu.
- `inner_block`: kitufe kimoja (`<.button>` au `<button>`), kinachofunga paneli.

### drawer_content

- `for`: `id` ya `drawer` ambayo sehemu hii ni yake.
- `show_close`: huonyesha kitufe cha kufunga pembeni. Droo ya shadcn haina; `drawer_close` hufanya kazi hiyo.
- `close_label`: jina la kitufe cha kufunga kwa teknolojia saidizi. Kwa kawaida ni neno "Funga" lililotafsiriwa.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine kwenye maudhui.
- `inner_block`: maudhui ya paneli.

### drawer_header

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: kichwa na maelezo.

### drawer_footer

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: vitufe vya mwisho.

### drawer_title

- `for`: `id` ya `drawer` ambayo sehemu hii ni yake.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: kichwa cha paneli.

### drawer_description

- `for`: `id` ya `drawer` ambayo sehemu hii ni yake.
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
