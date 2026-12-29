Picha ya duara ya mtu au timu, yenye herufi za kwanza pale ambapo hakuna picha.

Maandishi ya HTML tu, hakuna JavaScript. Ukubwa na madarasa ni vya shadcn/ui new-york v4 (`size-8` kwa kawaida, `sm` ni `size-6`, `lg` ni `size-10`).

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

## Umbo, pete na hali

`shape="square"` ina pembe za kidhibiti, kwa timu au taasisi. `ring` huchora pete ya rangi yenye nafasi kuizunguka, kwa mtu ambaye ni zamu yake. `status` huweka nukta kwenye kona, pamoja na neno lake kwa kisoma-skrini ("Mtandaoni", au `status_label` yako), na `pulse` hufanya mwanga utoke kwenye nukta, kwa kitu cha moja kwa moja:

```heex
<.avatar status="online" pulse ring="primary">…</.avatar>
```

Rangi peke yake husema kidogo: hali ikiwa muhimu, andika neno kando ya avatar pia. Pete hufika 4 px nje ya avatar: iachie nafasi hiyo ndani ya kipengele kinachokata. Kwenye kikundi, `spacing` huamua avatar zinapishana kiasi gani. `tight` ni ya picha: hufunika sehemu ya herufi, ambazo husomeka vizuri kwa `loose` au `none`.

## Mwendo chini ya kielekezi

`hover="grow"` huacha avatar ikue kidogo. `<.avatar_group hover="spread">` hutenganisha avatar, kila moja ionekane nzima. Avatar au kundi lililo ndani ya kiungo au kitufe hufuata hicho, pia kwa kibodi. Hakuna kingine kinachosogea, kwa hiyo kundi linalotanuka hupita juu ya kilicho baada yake: kiachie nafasi, kwa mfano `class="me-8"`.

## Sifa

- `size`: ukubwa: `default` (`size-8`), `sm` (`size-6`) au `lg` (`size-10`).
- `shape`: `circle` (kawaida), au `square` yenye pembe za kidhibiti, kwa timu au taasisi.
- `ring`: pete ya rangi kuzunguka avatar: `none`, `neutral`, `primary`, `success` au `destructive`.
- `status`: nukta kwenye kona: `online`, `away`, `busy` au `offline`, pamoja na neno lake kwa kisoma-skrini.
- `status_label`: neno lililofichwa la `status`. Kawaida ni "Mtandaoni", "Hayupo kwa sasa" na kadhalika.
- `pulse`: nukta ya `status` hutoa mwanga, kwa kitu cha moja kwa moja.
- `hover`: `none` au `grow`: avatar inakua kidogo chini ya kielekezi.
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

- `spacing`: avatar zinapishana kiasi gani: `tight`, `default`, `loose`, au `none` kwa zilizo kando kwa kando.
- `hover`: `none` au `spread`: avatar zinatengana chini ya kielekezi. Acha nafasi baada ya kundi.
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
