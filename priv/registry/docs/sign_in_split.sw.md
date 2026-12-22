Fomu ya kuingia kando ya picha au ujumbe.

Sehemu tayari, daraja A. Fomu ni `sign_in_simple`, na sifa zake zote, matukio na hatua ya pili; sehemu hii inaiweka nusu moja na `:aside` nusu nyingine. Haimwingizi mtu yeyote.

```heex
<.sign_in_split id="sign-in" form={@form} on_change="keep" on_submit="sign_in">
  <:aside>
    <img src={@picture} alt="" class="absolute inset-0 size-full object-cover" />
  </:aside>
</.sign_in_split>
```

Inafuata upana wa nafasi iliyopewa, si wa skrini: chini ya 48rem kuna safu moja, na `:aside` inafichwa. Kwa hiyo usiseme huko jambo ambalo mtu lazima alisome. Inajaza urefu wa skrini; `class` inabadilisha hilo.

## Sifa

### sign_in_split

- `id`: vitambulisho vya sehemu zake vinatokana nayo.
- `form`: sehemu zake ni `email`, `password`, `remember` na `code`.
- `step`: `code` ni hatua ya pili.
- `on_submit`: jina la tukio au `%JS{}` la `phx-submit`. Lazima, isipokuwa umetoa `action`.
- `on_change`: jina la tukio au `%JS{}` la `phx-change`.
- `target`: `phx-target` ya matukio.
- `action`: ambako kivinjari kinatuma fomu, kwa controller inayoweka kikao.
- `trigger_action`: inatuma fomu kwa `action` sasa (`phx-trigger-action`).
- `error`: kilichoharibika kwa jaribio zima.
- `loading`: kitufe kinaonyesha kwamba mfumo unafanya kazi.
- `disabled`: inazima fomu nzima.
- `title`: chaguo-msingi ni "Ingia".
- `description`: mstari chini ya kichwa.
- `submit_label`: chaguo-msingi ni "Ingia".
- `remember`: inaonyesha "Nikumbuke".
- `forgot_href`: inaonyesha "Umesahau nenosiri?", ikiunganisha huko.
- `code_length`: tarakimu za msimbo wa hatua ya pili.
- `on_back`: inaonyesha "Rudi nyuma" kwenye hatua ya pili na kutuma tukio hili.
- `aside_side`: upande wa `:aside`. `start` ni kushoto kwa maandishi ya kushoto-kwenda-kulia.
- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: sifa nyingine, huwekwa kwenye kipengele cha juu.
- `aside`: picha au maneno machache kando ya fomu. Hufichwa pale sehemu ni nyembamba kuliko 48rem.
- `logo`: alama juu ya kichwa.
- `providers`: njia nyingine za kuingia, chini ya fomu, baada ya "au".
- `footer`: mstari wa mwisho, kama kiungo cha kujisajili.

### split_layout

- `id`: id ya sehemu.
- `aside_side`: upande wa `:aside`.
- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: sifa nyingine, huwekwa kwenye kipengele.
- `inner_block`: fomu.
- `aside`: nusu ya pili.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake. `Enter` ndani ya sehemu hutuma fomu, na `input_otp` ina vitufe vyake.
