Fomu ya kuingia katika kadi kwenye ukurasa mtulivu, njia nyingine za kuingia zikiwa kwanza.

Sehemu tayari. Fomu ni `sign_in_simple`, na sifa zake, matukio na hatua ya pili; sehemu hii inaiweka katika kadi katikati ya ukurasa mtulivu, alama yako juu yake na maandishi madogo chini yake. Haimwingizi mtu yeyote.

`auth_page`, yaani ukurasa wenye alama, kadi na maandishi madogo, ni wa fomu yako mwenyewe pia.

## Sifa

### sign_in_muted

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
- `providers_first`: inaweka `:providers` juu ya fomu, na "au" kati yao.
- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: sifa nyingine, huwekwa kwenye kipengele cha juu.
- `logo`: alama yako na jina, juu ya kadi.
- `providers`: njia nyingine za kuingia.
- `footer`: mstari wa mwisho, kama kiungo cha kujisajili.
- `note`: maandishi madogo chini ya kadi.

### auth_page

- `id`: id ya ukurasa.
- `logo`: `:logo` ya sehemu.
- `note`: `:note` ya sehemu.
- `size`: `lg` inaacha nafasi ya picha.
- `card_class`: madarasa ya ziada ya kadi.
- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: sifa nyingine, huwekwa kwenye kipengele cha juu.
- `inner_block`: fomu.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake. `Enter` ndani ya sehemu hutuma fomu, na `input_otp` ina vitufe vyake.
