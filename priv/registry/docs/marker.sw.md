Kitenganishi ndani ya gumzo: "Leo", "Haijasomwa", "Inatafuta…", mstari wa hali.

Daraja A: HTML tu, hakuna JavaScript. `variant` ni `default` (safu ya maandiko
hafifu yenye aikoni ya hiari), `separator` (maudhui katikati kati ya mistari
miwili myembamba) na `border` (mstari mwembamba chini ya safu nzima).

```heex
<.marker variant="separator"><.marker_content>Leo</.marker_content></.marker>
<.marker role="status">
  <.marker_icon><.icon name="loader-circle" /></.marker_icon>
  <.marker_content>Inatafuta maelezo…</.marker_content>
</.marker>
```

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
- `marker_content`: `class`, `rest`, `inner_block` (maandiko).

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Marker iliyo kiungo au kitufe hufikiwa kwa `Tab`
na kuamilishwa kwa `Enter` au `Space`, kama kiungo au kitufe chochote.
