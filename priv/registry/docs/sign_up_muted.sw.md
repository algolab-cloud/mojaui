Fomu ya kufungua akaunti, katika kadi kwenye ukurasa mtulivu.

Sehemu tayari. Fomu ni `sign_up_simple`, na sifa zake na matukio, na ukurasa ni `auth_page` ya `sign_in_muted`: alama yako juu ya kadi na maandishi madogo chini yake. Haiundi chochote.

## Sifa

### sign_up_muted

- `id`: vitambulisho vya sehemu zake vinatokana nayo.
- `form`: sehemu zake ni `name`, `email`, `password` na `terms`.
- `on_submit`: jina la tukio au `%JS{}` la `phx-submit`. Lazima, isipokuwa umetoa `action`.
- `on_change`: jina la tukio au `%JS{}` la `phx-change`.
- `target`: `phx-target` ya matukio.
- `action`: ambako kivinjari kinatuma fomu.
- `trigger_action`: inatuma fomu kwa `action` sasa (`phx-trigger-action`).
- `error`: kilichoharibika kwa jaribio zima.
- `loading`: kitufe kinaonyesha kwamba mfumo unafanya kazi.
- `disabled`: inazima fomu nzima.
- `title`: chaguo-msingi ni "Fungua akaunti".
- `description`: mstari chini ya kichwa.
- `submit_label`: chaguo-msingi ni "Fungua akaunti".
- `show_name`: inauliza jina la mtu.
- `password_hint`: sheria za nenosiri, chini ya sehemu yake.
- `confirm`: inauliza nenosiri mara mbili: sehemu `password_confirmation`.
- `providers_first`: inaweka `:providers` juu ya fomu, na "au" kati yao.
- `terms`: maneno kando ya kisanduku ambacho mtu lazima akiweke alama. Bila yake hakuna kisanduku.
- `terms_href`: mahali masharti yanaposomwa.
- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: sifa nyingine, huwekwa kwenye kipengele cha juu.
- `logo`: alama juu ya kichwa.
- `providers`: njia nyingine za kujisajili, chini ya fomu, baada ya "au".
- `footer`: mstari wa mwisho, kama kiungo cha kuingia.
- `note`: maandishi madogo chini ya kadi.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake. `Enter` ndani ya sehemu hutuma fomu.
