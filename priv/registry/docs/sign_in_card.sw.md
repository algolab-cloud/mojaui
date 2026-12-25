Fomu ya kuingia na picha pamoja katika kadi moja pana, kwenye ukurasa mtulivu.

Sehemu tayari. Fomu ni `sign_in_simple` na ukurasa ni `auth_page` ya `sign_in_muted`; sehemu hii inagawa kadi kati ya fomu na `:aside`. Haimwingizi mtu yeyote.

Inafuata upana iliyopewa: chini ya 48rem kadi ina fomu peke yake na `:aside` inafichwa, kwa hiyo usiseme huko jambo ambalo mtu lazima alisome.

## Sifa

### sign_in_card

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
- `note`: maandishi madogo chini ya kadi.

### card_halves

- `aside`: `:aside` ya sehemu.
- `aside_side`: upande wa `:aside`. `start` ni kushoto kwa maandishi ya kushoto-kwenda-kulia.
- `inner_block`: fomu.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake. `Enter` ndani ya sehemu hutuma fomu, na `input_otp` ina vitufe vyake.
