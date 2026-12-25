Fomu inayofungua akaunti, kwenye safu moja nyembamba.

Sehemu tayari: ni HTML tu juu ya `field`, `input`, `checkbox`, `button` na `alert`, pamoja na kichwa na mstari wa "au" wa `sign_in_simple`. Haiundi chochote. Mfumo wako unapokea matukio ya fomu (au POST yake) na kuyakagua.

```heex
<.sign_up_simple
  id="sign-up"
  form={@form}
  on_change="check"
  on_submit="create"
  password_hint="Angalau herufi 12."
  terms="Nakubali masharti ya matumizi"
  terms_href="/terms"
/>
```

## Makosa

`error` ni mstari mmoja kuhusu jaribio zima. Makosa ya sehemu moja yanatoka kwenye `form`. Mfumo wako unaweka sheria za nenosiri na kuzisema katika `password_hint`.

## Sifa

### sign_up_simple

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

## Kibodi

Mtindo: hakuna

Haina vitufe vyake. `Enter` ndani ya sehemu hutuma fomu.
