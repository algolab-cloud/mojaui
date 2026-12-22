Fomu inayofungua akaunti, kando ya picha au ujumbe.

Sehemu tayari, daraja A. Fomu ni `sign_up_simple`, na sifa zake zote na matukio; nusu mbili ni zile za `sign_in_split`, `:aside` ikiwa ya kwanza. Haiundi chochote.

```heex
<.sign_up_split id="sign-up" form={@form} on_change="check" on_submit="create">
  <:aside>
    <p class="text-lg font-medium">Ankara, makadirio na risiti mahali pamoja.</p>
  </:aside>
</.sign_up_split>
```

Chini ya 48rem kuna safu moja, na `:aside` inafichwa. Inajaza urefu wa skrini; `class` inabadilisha hilo.

## Sifa

### sign_up_split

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
- `terms`: maneno kando ya kisanduku ambacho mtu lazima akiweke alama. Bila yake hakuna kisanduku.
- `terms_href`: mahali masharti yanaposomwa.
- `aside_side`: upande wa `:aside`. `start` ni kushoto kwa maandishi ya kushoto-kwenda-kulia.
- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: sifa nyingine, huwekwa kwenye kipengele cha juu.
- `aside`: picha au maneno machache kando ya fomu. Hufichwa pale sehemu ni nyembamba kuliko 48rem.
- `logo`: alama juu ya kichwa.
- `providers`: njia nyingine za kujisajili, chini ya fomu, baada ya "au".
- `footer`: mstari wa mwisho, kama kiungo cha kuingia.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake. `Enter` ndani ya sehemu hutuma fomu.
