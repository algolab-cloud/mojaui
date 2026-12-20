Orodha ya rekodi zilizopangwa kwa skrini nyembamba isiyotosha jedwali.

Daraja A: maandishi ya HTML tu. Haijifichi yenyewe: iunganishe na `table`, ipe orodha `class="md:hidden"` na jedwali `max-md:hidden`. Kila kipengee kina jina na thamani mwishoni, mstari mdogo, jozi za `:meta` kwa safu mbili, sehemu ya chini yenye upande wa mwanzo na wa mwisho, na `:body` ya upana kamili. Kipengee chenye `navigate`, `patch` au `href` kina kiungo kwenye jina kinachofunika kipengee chote.

`framed` (kawaida `true`) huchora mpaka na pembe za `rounded-xl`; kwa `framed={false}` kuna mistari tu kati ya vipengee. Kwa orodha tupu, onyesha `empty`.

## Sifa

### data_list

- `framed`: huchora mpaka. `false` ni wazi.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `<ul>`.
- `inner_block`: `data_list_item`.

### data_list_item

- `title`: jina.
- `value`: huonyeshwa mwisho wa mstari wa jina.
- `sub`: mstari mdogo chini ya jina.
- `current`: rekodi iliyochaguliwa. Huweka `aria-current`.
- `navigate`: jina linaunganisha na LiveView mpya.
- `patch`: jina linasasisha LiveView ya sasa.
- `href`: jina ni kiungo cha kawaida.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `<li>`.
- `meta`: jina (`label`) na thamani, mbili kwa safu.
- `footer_start`: upande wa mwanzo wa sehemu ya chini.
- `footer_end`: upande wa mwisho wa sehemu ya chini.
- `body`: yaliyomo ya upana kamili chini ya sehemu ya chini.

## Kibodi

Mtindo: hakuna

Hakuna vitufe vyake. `Tab` huhama kati ya viungo vya vipengee.
