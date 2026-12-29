Sehemu ya ukurasa yenye kichwa, mwili na chini, yenye fremu au wazi.

Maandishi ya HTML tu. `panel/1` ni sehemu; `band/1` ni jina lenye mstari; `facts/1` ni orodha ya majina na thamani; `frame/1` na sehemu zake ni ganda la kijivu linaloshika masanduku.

```heex
<.panel>
  <:header title="Makadirio ya Desemba" description="Hadi 2 Des" />
  <.facts><:row label="Mpango">TZS 350,000</:row></.facts>
  <:footer>Bei zinajumuisha VAT.</:footer>
</.panel>
```

`framed` (kawaida `true`) huchora sanduku: mpaka, rangi ya kadi na pembe za `rounded-xl`. Kwa `framed={false}` sehemu ni wazi: hakuna sanduku, ni mistari tu chini ya kichwa na juu ya sehemu ya chini, ili ukurasa uwe na kadi chache. Inafanya kazi vivyo hivyo ndani ya `frame_panel` au kwenye ukurasa wazi. Kichwa ni `h2`; `heading` huweka kiwango kingine.

`<.facts layout="columns">` huweka kila jina juu ya thamani yake, kwa safu wima zinazotosha: kwa rekodi yenye thamani nyingi fupi.

## Sifa

### panel

- `framed`: huchora sanduku. `false` ni mpangilio wazi.
- `flush`: hakuna nafasi kuzunguka mwili, kwa jedwali au orodha.
- `heading`: kipengele cha kichwa. Kawaida `h2`.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `<section>`.
- `header`: kichwa. `title` na `description` ni sifa; yaliyomo ni vitendo mwishoni.
- `inner_block`: mwili.
- `footer`: sehemu ya chini.

### band

- `title`: jina.
- `note`: maelezo mwishoni.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.

### facts

- `layout`: `rows` (jina mwanzoni, thamani mwishoni) au `columns` (jina juu ya thamani, kwa safu wima zinazotosha).
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `row`: jina (`label`) na thamani; yaliyomo ni thamani.

### frame

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: sehemu za fremu.

### frame_panel

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: yaliyomo.

### frame_header

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: yaliyomo.

### frame_title

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: yaliyomo.

### frame_description

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: yaliyomo.

### frame_footer

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: yaliyomo.

## Kibodi

Mtindo: hakuna

Hakuna vitufe vyake. Haipati kitovu.
