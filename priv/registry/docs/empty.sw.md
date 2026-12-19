Cha kuonyesha pale orodha, jedwali au ukurasa hauna kitu bado.

Daraja A: maandishi ya HTML tu, hakuna JavaScript. Sehemu za `empty` za shadcn/ui new-york v4: fremu ya mistari ya vipande, kigae cha picha ukipenda, kichwa, mstari wa maelezo na vitendo vinavyomtoa mtu kwenye hali tupu.

```heex
<.empty>
  <.empty_header>
    <.empty_media variant="icon"><.icon name="inbox" class="size-6" /></.empty_media>
    <.empty_title>Hakuna ujumbe bado</.empty_title>
    <.empty_description>Ujumbe mpya utaonekana hapa.</.empty_description>
  </.empty_header>
  <.empty_content>
    <.button>Andika ujumbe</.button>
  </.empty_content>
</.empty>
```

`empty_description` ni mstari chini ya kichwa, yaani `description` ya mpango (CONVENTIONS.md 5.1), unaoandikwa kama maudhui ya sehemu, kama `card_description` na `dialog_description`. Pitisha maandishi kupitia `dgettext`. Viungo ndani yake vimepigiwa mstari.

`empty_media` ina aina mbili: `default` (bila usuli, kwa picha ya kuchora au kikundi cha avatar) na `icon`, kigae cha `size-10` chenye `rounded-lg bg-muted` kinachoipa aikoni ndani yake `size-6`. `icon/1` inachora `size-4` isipoambiwa vinginevyo, jambo ambalo kanuni hiyo haligusi, kwa hiyo mpe aikoni `class="size-6"`. Aikoni peke yake ni mapambo (`aria-hidden`), kwa hiyo kichwa ndicho kinachobeba maana.

`empty_title` ni `div`, kama shadcn, si kichwa cha HTML: ukurasa unaamua kiwango cha kichwa. Kifunike, au weka `role="heading" aria-level="2"` pale kichwa kinapohitajika.

## Sifa

- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye kipengele.
- `inner_block`: maudhui ya sehemu.

### empty_media

- `variant`: `default` (bila usuli) au `icon` (kigae chenye `bg-muted`).
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: aikoni, picha au kikundi cha avatar.

### empty_description

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: mstari chini ya kichwa. Viungo ndani yake vimepigiwa mstari.

### empty_content

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: vitendo, kama kitufe au kiungo.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Haipati kitovu cha kibodi; vitendo vilivyo ndani yake vinapata.
