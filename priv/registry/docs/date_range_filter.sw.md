Kipindi cha tarehe kwa takwimu na chati za ukurasa, kwenye safu moja ya zana.

Daraja C, kupitia `select` na `date_picker` inavyojengwa juu yake. Kichagua cha vipindi vilivyowekwa (Mwezi huu, Mwezi uliopita, ..., Maalum), tarehe za kuanzia na hadi kipindi kikiwa `custom`, na `summary` inayoonyesha kipindi kwa maneno. Kila badiliko hutuma `on_change` na `%{"date_range" => %{"range" => ..., "from" => ..., "to" => ...}}`; kipindi kinakaa kwenye URL, si hapa.

## Sifa

### date_range_filter

- `id`: kitambulisho.
- `preset`: thamani ya kipindi kilichochaguliwa. `"custom"` huonyesha vichagua tarehe.
- `from`: siku ya kwanza, `Date` au maandishi ya ISO.
- `to`: siku ya mwisho, `Date` au maandishi ya ISO.
- `options`: vipindi vya `{jina, thamani}`, `custom` ikiwemo.
- `summary`: kipindi kwa maneno, huonyeshwa baada ya vidhibiti.
- `on_change`: jina la tukio au `%JS{}`, kwa `phx-change` na `phx-submit`.
- `rest`: sifa nyingine zinazopelekwa kwenye fomu.
- `target`: `phx-target` ya tukio.
- `label`: jina la kichagua. Kawaida ni "Kipindi cha tarehe".
- `class`: madarasa ya ziada.

## Kibodi

Mtindo: hakuna

Hakuna vitufe vyake. Kichagua na vichagua tarehe hufuata vitufe vyao.
