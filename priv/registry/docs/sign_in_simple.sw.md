Fomu ya kuingia kwenye safu moja nyembamba, yenye nafasi ya hatua ya pili.

Sehemu tayari: ni HTML tu juu ya `field`, `input`, `checkbox`, `button`, `alert` na `input_otp`. Haimwingizi mtu yeyote. Mfumo wako unapokea matukio ya fomu (au POST yake), unayakagua na kusema kinachofuata.

```heex
<.sign_in_simple
  id="sign-in"
  form={@form}
  step={@step}
  error={@error}
  on_change="keep"
  on_submit="sign_in"
  on_back="start_again"
  forgot_href="/password/forgot"
/>
```

Toa `on_change` pia, na uhifadhi inachotuma katika `form`: bila hivyo, kiraka au muunganisho mpya unaweza kufuta alichoandika mtu.

## Hatua

`step="credentials"` huuliza barua pepe na nenosiri. `step="code"` huuliza msimbo wa mara moja kwenye `input_otp`, katika fomu yake, inayotuma `on_submit` ileile. Mfumo wako unahifadhi kilichotolewa hatua ya kwanza; hatua ya msimbo inatuma `code` peke yake.

## Makosa

`error` ni mstari mmoja kuhusu jaribio zima, unaotangazwa unapotokea. Sema kile tu kinachohitajika. Makosa ya sehemu moja yanatoka kwenye `form`, kama kwa `<.field>`.

## Controller inayoingiza

LiveView haiwezi kuweka kuki ya kikao. Ipe `action` njia inayoweza, kisha weka `trigger_action` pale thamani ni sahihi.

## Sifa

### sign_in_simple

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
- `logo`: alama juu ya kichwa.
- `providers`: njia nyingine za kuingia, chini ya fomu, baada ya "au".
- `footer`: mstari wa mwisho, kama kiungo cha kujisajili.

### auth_header

- `title`: kichwa.
- `description`: mstari chini ya kichwa.
- `logo`: slot ya `:logo` ya sehemu tayari.

### auth_providers

- `first`: juu ya fomu, na "au" chini yake.
- `inner_block`: njia nyingine za kuingia, chini ya mstari wa "au".

## Kibodi

Mtindo: hakuna

Haina vitufe vyake. `Enter` ndani ya sehemu hutuma fomu, na `input_otp` ina vitufe vyake.
