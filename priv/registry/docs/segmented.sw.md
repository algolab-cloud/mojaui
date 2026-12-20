Safu ya chaguo kwenye njia ya kijivu, kikundi cha vitufe vya kipindi, na nukta ya moja kwa moja.

Daraja A: maandishi ya HTML tu. `items` ni ramani zenye `:value`, `:label` (iliyotafsiriwa na mwito) na, kwa `segmented_tabs/1`, `:patch`. Kila kipengee kikiwa na `:patch`, ni `<nav>` ya viungo na kilichochaguliwa kina `aria-current="page"`. Bila `:patch`, ni kikundi cha vitufe vinavyotuma `on_change` na kilichochaguliwa kina `aria-pressed="true"`. `label` ni jina la nav au kikundi na linahitajika.

`live_dot/1` ni nukta ndogo yenye mpigo laini unaosimama kwa wanaopunguza mwendo. Bila maandishi yake, husomwa "Moja kwa moja".

## Sifa

### segmented_tabs

- `items`: ramani zenye `:value`, `:label` na, kwa viungo, `:patch`.
- `value`: thamani ya kipengee kilichochaguliwa.
- `label`: jina la nav au kikundi. Linahitajika.
- `on_change`: jina la tukio au `%JS{}` kwa vitufe.
- `target`: `phx-target` ya `on_change`.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.

### range_buttons

- `items`: ramani zenye `:value` na `:label`.
- `value`: thamani iliyochaguliwa.
- `label`: jina la kikundi. Linahitajika.
- `on_change`: jina la tukio au `%JS{}`, hutumwa na `value`.
- `target`: `phx-target` ya `on_change`.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.

### live_dot

- `label`: husomwa kama hakuna maandishi. Kawaida ni "Moja kwa moja".
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: maandishi karibu na nukta.

## Kibodi

Mtindo: hakuna

Hakuna vitufe vyake. `Tab` huhama kati ya viungo au vitufe; `Enter` na `Space` huchagua.
