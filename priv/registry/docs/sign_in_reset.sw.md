Nenosiri lililosahaulika mwanzo hadi mwisho: omba kiungo, chagua nenosiri jipya, tayari.

Sehemu tayari. Haibadilishi nenosiri lolote: mfumo wako unatuma kiungo, unakikagua na kuhifadhi. `step` inasema ni ukurasa upi kati ya mitano unaoonekana.

| Hatua | Inachoonyesha |
|---|---|
| `ask` | Fomu yenye sehemu `email` |
| `sent` | Kiungo kimetumwa wapi, na njia ya kukituma tena |
| `new` | Fomu yenye `password` na `password_confirmation` |
| `done` | Kwamba nenosiri limebadilishwa, na kiungo cha kuingia |
| `expired` | Kwamba kiungo hakifanyi kazi tena, na kitufe cha kuomba kipya |

Kiungo cha kwenye barua pepe kinafungua ukurasa wako na `step="new"`, au `expired`. `strength`, kutoka 0 hadi 4, inatoka kwenye mfumo wako kama kwenye `password_input`.

Sema vilevile iwe anwani ina akaunti au haina.

## Sifa

### sign_in_reset

- `id`: vitambulisho vya sehemu zake vinatokana nayo.
- `form`: sehemu zake ni `email`, `password` na `password_confirmation`.
- `step`: ni ukurasa upi unaoonekana.
- `on_submit`: jina la tukio au `%JS{}` la `phx-submit` ya fomu zote mbili.
- `on_change`: jina la tukio au `%JS{}` la `phx-change`.
- `on_resend`: inaonyesha "Tuma tena" na kutuma tukio hili.
- `resend_in`: sekunde zilizobaki kabla ya kutuma tena.
- `on_restart`: inarudi `ask`, kutoka `sent` na `expired`.
- `target`: `phx-target` ya matukio.
- `sign_in_href`: mahali mtu anapoingia.
- `strength`: nguvu ya nenosiri jipya, 0 hadi 4.
- `password_hint`: sheria za nenosiri, chini ya sehemu yake.
- `error`: kilichoharibika kwa jaribio zima.
- `loading`: kitufe kinaonyesha kwamba mfumo unafanya kazi.
- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: sifa nyingine, huwekwa kwenye kipengele cha juu.
- `logo`: alama yako na jina, juu ya kadi.
- `note`: maandishi madogo chini ya kadi.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake. `Enter` ndani ya sehemu hutuma fomu.
