Paneli inayoingia kutoka ukingo wa skrini na inayoweza kuvutwa kuifunga.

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

Kutoka chini, ambako ndiyo kawaida, ina upana wa ukurasa, pembe za juu zilizopinda (`rounded-t-lg`), urefu usiozidi asilimia 80 ya skrini, na kishikio juu yake. Kishikio kinaonyesha tu kwamba paneli inaweza kuvutwa; si kidhibiti.

## Pande na ukubwa

`side` ni `bottom`, `top`, `start`, `end`, `left` au `right`; `start` na `end` hufuata mwelekeo wa ukurasa. Droo ya juu au ya chini ina urefu wa maudhui yake; ya pembeni ina urefu wa ukurasa na upana wa `w-3/4`, usiozidi `sm:max-w-sm`. Huvutwa kurudi kwenye ukingo wake. `size` kwenye `drawer_content` huifanya ndogo au kubwa: `sm`, `default`, `lg`, `full`.

## Urefu wa kupumzika

`snap_points` ni mahali ambapo droo inaweza kutulia, ndogo kwanza: sehemu ya skrini hadi `1`, pikseli zaidi ya hapo, au `"20rem"`, `"50%"`, `"content"`. Hufunguka kwenye `snap_point`, au kwenye ya kwanza. Yape maudhui `size="full"`, kwa kuwa haiwezi kutulia juu zaidi ya urefu wake, na `handle="button"`: kishikio kinakuwa kitufe, ili urefu ubadilishwe bila kuvuta.

`on_snap_change` hupokea `%{"id" => "places", "value" => "0.7"}` mtu akiisogeza. Seva huisogeza kwa kubadili `snap_point`, na hakuna tukio linalorudi.

## Dirisha kwenye skrini pana

Kwa `desktop="dialog"` droo ileile ni dirisha la katikati kuanzia px 768, na paneli ya chini kwenye simu. Ni kipengele kimoja chenye fomu moja, kwa hiyo hakuna kilichoandikwa kinachopotea upana wa dirisha ukibadilika. Dirisha halivutwi wala halina kishikio.

## Moja ndani ya nyingine

Droo iliyo ndani ya maudhui ya nyingine hufunguka juu yake; ya chini hurudi nyuma. `Escape` na kubofya nje hufunga ya juu tu; kufunga ya chini hufunga zote mbili.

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
- `side`: ukingo inakotoka. `start` na `end` hufuata mwelekeo wa ukurasa.
- `desktop`: `dialog` huifanya dirisha la katikati kuanzia px 768. Kwa `side="bottom"` tu.
- `snap_points`: mahali inapoweza kutulia, ndogo kwanza: `0.5` (sehemu ya skrini), `320` (pikseli), `"20rem"`, `"50%"`, `"content"`.
- `snap_point`: mojawapo ya `snap_points`, ambapo hufunguka. Ikibadilishwa, droo iliyo wazi husogea.
- `on_snap_change`: jina la tukio au `%JS{}`, linalotumwa mtu akiisogeza: `%{"id" => id, "value" => "0.5"}`.
- `dismissible`: kama Escape, kubofya nje na kuvuta huifunga.
- `target`: `phx-target` ya `on_open_change` na `on_snap_change`.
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
- `size`: urefu wake kutoka juu au chini, upana wake kutoka pembeni: `sm`, `default`, `lg` au `full`.
- `handle`: `bar` huonyesha tu kwamba inaweza kuvutwa. `button` pia hubadili urefu; itumie na `snap_points`. `none` huondoa kishikio.
- `handle_label`: jina la kitufe cha kishikio. Kwa kawaida ni "Badili urefu".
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
| `Enter`, `Space` | Kwenye kitufe cha kishikio, hupeleka droo kwenye urefu unaofuata; kutoka mkubwa zaidi, kwenye mdogo zaidi |
| `Arrow Up`, `Arrow Down` | Kwenye kishikio cha droo ya juu au chini, huisogeza urefu mmoja juu au chini |
| `Arrow Left`, `Arrow Right` | Kwenye kishikio cha droo ya pembeni, huisogeza upana mmoja |
| `Home`, `End` | Kwenye kishikio, huipeleka kwenye urefu mdogo zaidi au mkubwa zaidi |
