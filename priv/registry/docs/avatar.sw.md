Picha ya duara ya mtu au timu, yenye herufi za kwanza pale ambapo hakuna picha.

Daraja A: maandishi ya HTML tu, hakuna JavaScript. Ukubwa na madarasa ni vya shadcn/ui new-york v4 (`size-8` kwa kawaida, `sm` ni `size-6`, `lg` ni `size-10`).

```heex
<.avatar>
  <.avatar_image src={@user.photo_url} alt={@user.name} />
  <.avatar_fallback>AJ</.avatar_fallback>
</.avatar>

<.avatar_group>
  <.avatar><.avatar_fallback>AJ</.avatar_fallback></.avatar>
  <.avatar><.avatar_fallback>BK</.avatar_fallback></.avatar>
  <.avatar_group_count>+3</.avatar_group_count>
</.avatar_group>
```

## Mbadala

Mbadala (herufi za kwanza) uko chini ya picha, na picha inachorwa juu yake. Bila `src` (sehemu imeachwa, au `src` ni `nil`) mbadala pekee unaonekana, bila JavaScript yoyote. `src` ikishindwa kupakia (kiungo kibovu, kifaa kisicho mtandaoni, 404), picha haichori kitu na mbadala unabaki.

Radix, na shadcn baada yake, hufuatilia hali ya kupakia kwa JavaScript. Kijenzi hiki hakina script: `avatar_image` inachora picha kama `background-image` ya CSS kwenye kipengele chenye `role="img"` kinachopewa jina na `alt`, kwa sababu `<img>` iliyoshindwa kupakia huchora aikoni ya picha iliyovunjika na maandishi ya alt juu ya mbadala katika kila kivinjari, na hakuna sifa wala kiteuzi kinachoficha hilo kote. Picha yenye pikseli zinazopitisha nuru huacha mbadala uonekane nyuma yake. Gharama ya usuli ni kwamba picha haiwezi kuchaguliwa, haina `loading="lazy"` na haichapishwi kwa kawaida; tumia `<img>` ya kawaida pale unapohitaji hayo.

`alt` inahitajika kwenye `avatar_image`: ndilo jina la avatar kwa teknolojia saidizi. Herufi za mbadala zinasomwa baada yake, kwa hiyo ziwe fupi.

## Sifa

- `size`: ukubwa: `default` (`size-8`), `sm` (`size-6`) au `lg` (`size-10`).
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye kipengele cha nje.
- `inner_block`: `avatar_image` na `avatar_fallback`.

### avatar_image

- `src`: anwani ya picha. `nil` au `""` haichori kitu, kwa hiyo mbadala unaonekana.
- `alt`: jina la picha kwa teknolojia saidizi, kwa kawaida jina la mtu. Linahitajika.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.

### avatar_fallback

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: herufi za kwanza, au aikoni.

### avatar_group

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: `avatar` zinazopishana, kisha idadi ukipenda.

### avatar_group_count

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: idadi, kama `+3`.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Haipati kitovu cha kibodi.
