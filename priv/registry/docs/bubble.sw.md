Kibonge cha rangi ambacho ujumbe wa gumzo huandikiwa.

Daraja A: HTML tu, hakuna JavaScript. Kibonge ni pana kama maudhui yake hadi
asilimia 80 ya safu. Ndani ya `message` ya `align="end"` — au kwa `align`
yake yenyewe — hukaa ukingoni mwa mwisho; `variant="ghost"` hupuuza kikomo
cha upana ili maandiko yajae safu.

```heex
<.bubble variant="muted">
  <.bubble_content>Nipo njiani.</.bubble_content>
  <.bubble_reactions>👍</.bubble_reactions>
</.bubble>
<.bubble variant="outline" align="end">
  <.bubble_content type="button" phx-click="pick">Jibu la haraka</.bubble_content>
</.bubble>
```

`variant` ni `default` (ya msingi), `secondary`, `muted`, `tinted` (mwangaza
mwepesi wa rangi ya msingi), `outline`, `ghost` (hakuna kibonge — maandiko
marefu yanasomwa kama aya) na `destructive`.

`bubble_content` ndicho kibonge chenyewe. Kwa `navigate`, `patch` au `href`
hugeuka kiungo, kwa `type` kitufe — kibonge chote huwa lengo la kubofya, kwa
majibu ya haraka na kadhalika. `bubble_reactions` ni kipande kidogo cha
emoji au vitufe kilichobandikwa kwenye kona ya kibonge (`side` `top` au
`bottom`, `align` `start` au `end`); hupoteza pedi yake watoto wakiwa
vitufe.

`bubble_group` ni kwa mabonge bila `message` — mfululizo wa vipande, kwa
mfano katika kichaguzi.

## Sifa

- `bubble_group`: `id`, `class`, `rest`, `inner_block`.
- `bubble`: `variant`, `align` (`start`/`end`), `id`, `class`, `rest`, `inner_block`.
- `bubble_content`: `navigate`/`patch`/`href` (kiungo), `type` (`button`,
  `submit`, `reset` — kitufe), `class`, `rest`, `inner_block`.
- `bubble_reactions`: `side` (`top`/`bottom`), `align` (`start`/`end`),
  `class`, `rest`, `inner_block`.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Kibonge kilicho kiungo au kitufe hufikiwa kwa
`Tab` na kuamilishwa kwa `Enter` au `Space`, kama kiungo au kitufe chochote.
