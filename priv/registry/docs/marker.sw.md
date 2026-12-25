Kitenganishi ndani ya gumzo: "Leo", "Haijasomwa", "Inatafuta…", mstari wa hali.

HTML tu, hakuna JavaScript. `variant` ni `default` (safu ya maandiko
hafifu yenye aikoni ya hiari), `separator` (maudhui katikati kati ya mistari
miwili myembamba) na `border` (mstari mwembamba chini ya safu nzima).

```heex
<.marker variant="separator"><.marker_content>Leo</.marker_content></.marker>
<.marker role="status">
  <.marker_icon><.icon name="loader-circle" /></.marker_icon>
  <.marker_content>Inatafuta maelezo…</.marker_content>
</.marker>
```

`shimmer` kwenye `marker_content` hupitisha mng'ao mtulivu juu ya maandishi kazi ikiendelea. Ni mwonekano tu: eleza kinachotokea kwa maneno na uweke `role="status"` kwenye marker, ili kisoma-skrini pia kisikie. Mtumiaji akipunguza mwendo, maandishi hutulia kwa rangi yake ya kawaida. Mwendo unatoka kwenye keyframes za `moja-shimmer` ndani ya `moja_ui.css`; programu yenye nakala ya zamani ya faili hiyo huonyesha maandishi yaliyotulia.

Kwa `navigate`, `patch` au `href` marker hugeuka kiungo — kwa mfano marker
ya "onyesha mitikio yote" — na kwa `type` kitufe. Viungo ndani ya
`marker_content` hupigwa mstari.

`marker_icon` ni aikoni ndogo mwanzoni mwa marker; ni pambo tu
(`aria-hidden="true"`).

## Sifa

- `marker`: `variant` (`default`/`separator`/`border`),
  `navigate`/`patch`/`href` (kiungo), `type` (kitufe), `id`, `class`, `rest`,
  `inner_block`.
- `marker_icon`: `class`, `rest`, `inner_block` (aikoni).
- `marker_content`: `shimmer` (mng'ao unaopita), `class`, `rest`, `inner_block` (maandiko).

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Marker iliyo kiungo au kitufe hufikiwa kwa `Tab`
na kuamilishwa kwa `Enter` au `Space`, kama kiungo au kitufe chochote.
