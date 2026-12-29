Safu inayoonyesha kitu kimoja: faili, mtu, mpangilio, arifa.

Maandishi ya HTML tu, hakuna JavaScript. `item` ya shadcn/ui new-york v4 na sehemu zake. Item ni safu inayoweza kubadilika yenye kigae cha picha ukipenda, kichwa na maelezo, na vitendo mwishoni.

```heex
<.item_group>
  <.item variant="outline">
    <.item_media variant="icon"><.icon name="bell" /></.item_media>
    <.item_content>
      <.item_title>Arifa</.item_title>
      <.item_description>Chagua tunachokuambia.</.item_description>
    </.item_content>
    <.item_actions><.button size="sm" variant="outline">Fungua</.button></.item_actions>
  </.item>
  <.item_separator />
  <.item navigate="/billing">…</.item>
</.item_group>
```

## Viungo

`navigate`, `patch` au `href` vinaifanya item nzima kuwa kiungo, kama kwenye `Phoenix.Component.link/1`: madarasa yale yale kwenye `<a>`, inayofifia kielekezi kikipita (`hover:bg-accent/50`). Item ya kiungo isiwe na kiungo kingine au kitufe ndani yake. shadcn hufanya hivi kwa `asChild`.

`hover="lift"` huinua mstari kidogo, na `hover="nudge"` husogeza mshale ulio mwisho wake.

## Orodha

`item_group` ni chombo cha kawaida. shadcn inaipa `role="list"`, lakini orodha inaweza kuwa na `listitem` tu, na item ni `div` au kiungo, ambacho axe huripoti kama orodha iliyovunjika. Ili kutangaza orodha, weka `role="list"` kwenye kikundi na ufunike kila item kwa kipengele chenye `role="listitem"` (usiweke jukumu hilo kwenye item ya kiungo: lingebadilisha kiungo).

## Sifa

- `variant`: `default`, `outline` au `muted`.
- `size`: `default` (`p-4`) au `sm` (`px-4 py-3`).
- `navigate`: inafanya item kuwa kiungo kinachohamia LiveView mpya.
- `patch`: inafanya item kuwa kiungo kinachosasisha LiveView ya sasa.
- `href`: inafanya item kuwa kiungo cha kawaida.
- `hover`: mwendo chini ya kielekezi: `none`, `lift` (mstari unapanda kidogo) au `nudge` (mshale wa mwisho unasogea).
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye item au kiungo: `id`, `phx-click`, `aria-*`, `target`.
- `inner_block`: maudhui ya item.

### item_media

- `variant`: `default`, `icon` (kigae `size-8`) au `image` (`size-10`).
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: aikoni au `img`.

### item_content

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: `item_title` na `item_description`.

### item_title

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: kichwa cha item.

### item_description

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: maelezo ya item.

### item_actions

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: vitufe au viungo mwishoni mwa safu.

### item_header

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: maudhui ya safu ya juu.

### item_footer

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: maudhui ya safu ya chini.

### item_group

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine. Weka `role="list"` hapa kutangaza orodha.
- `inner_block`: item na vitenganishi.

### item_separator

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Item ya kawaida haipati kitovu cha kibodi; item ya kiungo ni kiungo, na vitendo vyake ni vitufe au viungo, kwa hiyo `Tab` na `Enter` vinafanya kazi kama kawaida.
