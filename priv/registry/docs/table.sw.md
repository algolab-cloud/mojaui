Jedwali la safu mlalo na safu wima, kwa sehemu za shadcn/ui new-york v4.

Daraja A: maandishi ya HTML tu, hakuna JavaScript. `table/1` inaweka `<table>` ndani ya kontena la `relative w-full overflow-x-auto`, kwa hiyo jedwali pana linasogea ndani ya ukurasa na si ukurasa wenyewe. Hili ni jedwali la kawaida; jedwali la data (kupanga, kuchuja, kuchagua) ni kijenzi kingine.

```heex
<.table>
  <.table_caption>Orodha ya ankara za hivi karibuni</.table_caption>
  <.table_header>
    <.table_row>
      <.table_head>Ankara</.table_head>
      <.table_head class="text-end">Kiasi</.table_head>
    </.table_row>
  </.table_header>
  <.table_body>
    <.table_row>
      <.table_cell class="font-medium">INV001</.table_cell>
      <.table_cell class="text-end tabular-nums">250.00</.table_cell>
    </.table_row>
  </.table_body>
</.table>
```

Namba zinapangika sawa ukiweka darasa la `tabular-nums` kwenye seli zake (na `text-end` ili zikae mwisho wa safu wima). Mstari uliochaguliwa una `data-state="selected"`, unaoupa rangi ya `bg-muted`; mstari hauna `aria-selected`, kwa sababu mstari wa jedwali hauchaguliwi wenyewe. Taja uteuzi kwa kisanduku cha kuteua ndani ya mstari.

## Sifa

### table

- `label`: hutaja kontena linalosogea na kulifanya lifikiwe kwa Tab, ili vitufe vya mishale visogeze jedwali lililo pana kuliko skrini. Iweke kama hakuna seli yenye kiungo au kidhibiti.
- `class`: madarasa ya ziada, kwenye `<table>`. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye `<table>`.
- `inner_block`: sehemu za jedwali.

### table_header

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `<thead>`.
- `inner_block`: mistari ya vichwa.

### table_body

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `<tbody>`.
- `inner_block`: mistari ya jedwali.

### table_footer

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `<tfoot>`.
- `inner_block`: mistari ya jumla.

### table_row

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `<tr>`: `data-state`, `id`, `phx-*`.
- `inner_block`: seli au vichwa.

### table_head

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `<th>`: `scope`, `colspan`, `rowspan`, `abbr`.
- `inner_block`: jina la safu wima.

### table_cell

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `<td>`: `colspan`, `rowspan`, `headers`.
- `inner_block`: maudhui ya seli.

### table_caption

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `<caption>`.
- `inner_block`: maelezo ya jedwali. Yanakaa chini ya jedwali (`caption-bottom`).

## Kibodi

Mtindo: hakuna

Hakuna vitufe vyake. Seli hazipati kitovu; viungo na vidhibiti vilivyomo ndani yake vinapata. Ukiweka `label`, kontena linafikiwa kwa Tab na vitufe vya mishale vinalisogeza.
