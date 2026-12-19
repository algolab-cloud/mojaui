Viungo vya kurasa za orodha, pamoja na kilichotangulia na kinachofuata.

Daraja A: maandishi ya HTML tu, hakuna JavaScript. Sehemu ni za shadcn/ui new-york v4, na kiungo cha ukurasa kinatumia madarasa ya `button/1` (`outline` kikiwa ukurasa wa sasa, `ghost` vinginevyo):

```heex
<.pagination>
  <.pagination_content>
    <.pagination_item><.pagination_previous patch="?page=1" /></.pagination_item>
    <.pagination_item><.pagination_link patch="?page=1">1</.pagination_link></.pagination_item>
    <.pagination_item>
      <.pagination_link patch="?page=2" is_active>2</.pagination_link>
    </.pagination_item>
    <.pagination_item><.pagination_ellipsis /></.pagination_item>
    <.pagination_item><.pagination_next patch="?page=3" /></.pagination_item>
  </.pagination_content>
</.pagination>
```

`<nav>` inaitwa "Kurasa" (`label` inabadilisha jina). Ukurasa wa sasa una `aria-current="page"`. Kila kiungo kinakubali `navigate`, `patch` au `href`, kama `Phoenix.Component.link/1`: ukitumia `patch`, namba ya ukurasa inaweza kukaa kwenye URL na LiveView inaibadilisha katika `handle_params/3`, bila kupakia ukurasa upya.

Kiungo cha kilichotangulia au kinachofuata kisicho na pa kwenda kinakuwa `disabled`: kinabaki mahali pake, kinapoteza `href`, na kina `role="link"` na `aria-disabled="true"`, kwa hiyo hakipati kitovu wala hakifuatwi. Maneno "Iliyotangulia" na "Inayofuata" yanafichwa kwenye skrini nyembamba; kiungo kinabaki na jina lake kwa teknolojia saidizi.

Nukta tatu zina maandishi yaliyofichwa "Kurasa zaidi". Kuamua ni kurasa zipi zionyeshwe ni kazi ya mwito: kijenzi hiki kinachora tu kile unachokipa.

## Sifa

### pagination

- `label`: jina la `<nav>` kwa teknolojia saidizi. Kawaida ni neno lililotafsiriwa la "Kurasa".
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye `<nav>`.
- `inner_block`: yaliyomo: `pagination_content`.

### pagination_content

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `<ul>`.
- `inner_block`: vipengee vya orodha.

### pagination_item

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `<li>`.
- `inner_block`: kiungo cha ukurasa, kilichotangulia, kinachofuata au nukta tatu.

### pagination_link

- `is_active`: ukurasa wa sasa: `aria-current="page"` na mwonekano wa `outline`.
- `size`: ukubwa wa kitufe. `icon` ni mraba wa 36 px.
- `disabled`: hakuna `href`, kuna `aria-disabled="true"` na hakipati kitovu.
- `navigate`: unatoa kiungo kinachohamia LiveView mpya.
- `patch`: unatoa kiungo kinachosasisha LiveView ya sasa.
- `href`: unatoa kiungo cha kawaida.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye kiungo: `aria-label`, `phx-click`, `target`.
- `inner_block`: namba ya ukurasa.

### pagination_previous

- `label`: jina la kiungo kwa teknolojia saidizi. Kawaida ni "Nenda kwenye ukurasa uliotangulia" (neno linalonekana hufichwa kwenye skrini nyembamba).
- `disabled`: hakuna `href`, kuna `aria-disabled="true"` na hakipati kitovu.
- `navigate`: unatoa kiungo kinachohamia LiveView mpya.
- `patch`: unatoa kiungo kinachosasisha LiveView ya sasa.
- `href`: unatoa kiungo cha kawaida.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye kiungo.
- `inner_block`: hubadilisha neno linaloonekana. Kawaida ni "Iliyotangulia".

### pagination_next

- `label`: jina la kiungo kwa teknolojia saidizi. Kawaida ni "Nenda kwenye ukurasa unaofuata" (neno linalonekana hufichwa kwenye skrini nyembamba).
- `disabled`: hakuna `href`, kuna `aria-disabled="true"` na hakipati kitovu.
- `navigate`: unatoa kiungo kinachohamia LiveView mpya.
- `patch`: unatoa kiungo kinachosasisha LiveView ya sasa.
- `href`: unatoa kiungo cha kawaida.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye kiungo.
- `inner_block`: hubadilisha neno linaloonekana. Kawaida ni "Inayofuata".

### pagination_ellipsis

- `label`: maandishi yaliyofichwa. Kawaida ni neno lililotafsiriwa la "Kurasa zaidi".
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `<span>`.

## Kibodi

Mtindo: hakuna

Hakuna vitufe vyake. `Tab` huhama kati ya viungo na `Enter` hufuata kiungo. Kiungo kilichozimwa kinarukwa.
