Ukurasa wa msimbo wa mara moja, unaosema umetumwa wapi na njia ya kupata mwingine.

Sehemu tayari juu ya `input_otp`. Haitumi wala haikagui msimbo: mfumo wako unapokea `on_submit` yenye sehemu `code`, na `on_resend`.

`destination` inasema msimbo umetumwa wapi. Onyesha sehemu yake tu: mtu anajua iliyobaki. Wakati `resend_in` ni zaidi ya 0, kitufe cha "Tuma msimbo mpya" kinasubiri na kuonyesha sekunde, ambazo mfumo wako unazihesabu.

Msimbo ukikosewa, weka `error` na uondoe `code` kwenye fomu. Ujumbe unatangazwa, na sehemu iko tayari kwa jaribio lingine.

## Sifa

### sign_in_code

- `id`: vitambulisho vya sehemu zake vinatokana nayo.
- `form`: sehemu yake ni `code`.
- `length`: tarakimu za msimbo.
- `groups`: jinsi tarakimu zinavyokaa pamoja, kama kwenye `input_otp`: `[3, 3]`. Chaguo-msingi ni kundi moja.
- `destination`: msimbo umetumwa wapi, umefichwa kidogo.
- `on_submit`: jina la tukio au `%JS{}` la `phx-submit`.
- `on_change`: jina la tukio au `%JS{}` la `phx-change`.
- `on_resend`: inaonyesha "Tuma msimbo mpya" na kutuma tukio hili.
- `resend_in`: sekunde zilizobaki kabla ya kutuma mpya.
- `on_back`: inaonyesha "Rudi nyuma" na kutuma tukio hili.
- `target`: `phx-target` ya matukio.
- `error`: kilichoharibika, kama "Msimbo si sahihi".
- `loading`: kitufe kinaonyesha kwamba mfumo unafanya kazi.
- `disabled`: inazima fomu nzima.
- `title`: chaguo-msingi ni "Weka msimbo".
- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: sifa nyingine, huwekwa kwenye kipengele cha juu.
- `logo`: alama yako na jina, juu ya kadi.
- `note`: maandishi madogo chini ya kadi.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake. `Enter` ndani ya sehemu hutuma fomu, na `input_otp` ina vitufe vyake.
