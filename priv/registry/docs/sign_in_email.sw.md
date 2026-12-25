Fomu ya kuingia inayouliza barua pepe tu, kisha inasema kiungo kiko wapi.

Sehemu tayari ya kuingia bila nenosiri. Haitumi barua pepe wala haimwingizi mtu yeyote: mfumo wako unapokea `on_submit`, unatuma kiungo na kuweka `step="sent"`. Fomu ina sehemu moja, `email`.

## Hatua

`step="email"` inauliza barua pepe. `step="sent"` inataja anwani ambayo kiungo kimetumwa. Hapo `on_resend` inaonyesha "Tuma tena"; wakati `resend_in` ni zaidi ya 0 kitufe kinasubiri na kuonyesha sekunde, ambazo mfumo wako unazihesabu. `on_back` inamruhusu mtu kutoa barua pepe nyingine.

Sema vilevile iwe anwani ina akaunti au haina. Ukurasa unaojibu "hakuna akaunti hiyo" unamwambia yeyote nani anayo.

## Sifa

### sign_in_email

- `id`: vitambulisho vya sehemu zake vinatokana nayo.
- `form`: sehemu yake ni `email`.
- `step`: `sent` inasema kiungo kimetumwa wapi.
- `on_submit`: jina la tukio au `%JS{}` la `phx-submit`.
- `on_change`: jina la tukio au `%JS{}` la `phx-change`.
- `on_resend`: inaonyesha "Tuma tena" na kutuma tukio hili.
- `resend_in`: sekunde zilizobaki kabla ya kutuma tena.
- `on_back`: inaonyesha "Tumia barua pepe nyingine" na kutuma tukio hili.
- `target`: `phx-target` ya matukio.
- `error`: kilichoharibika kwa jaribio zima.
- `loading`: kitufe kinaonyesha kwamba mfumo unafanya kazi.
- `disabled`: inazima fomu nzima.
- `description`: mstari chini ya kichwa.
- `title`: chaguo-msingi ni "Ingia".
- `submit_label`: chaguo-msingi ni "Endelea kwa barua pepe".
- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: sifa nyingine, huwekwa kwenye kipengele cha juu.
- `logo`: alama juu ya kichwa.
- `providers`: njia nyingine za kuingia, chini ya fomu, baada ya "au".
- `note`: maandishi madogo mwishoni.

### link_sent

- `id`: id ya sehemu.
- `email`: kiungo kimetumwa wapi.
- `title`: chaguo-msingi ni "Angalia barua pepe yako".
- `on_resend`: inaonyesha "Tuma tena" na kutuma tukio hili.
- `resend_in`: sekunde zilizobaki kabla ya kutuma tena.
- `on_back`: inaonyesha "Tumia barua pepe nyingine" na kutuma tukio hili.
- `target`: `phx-target` ya matukio.
- `loading`: kitufe kinaonyesha kwamba mfumo unafanya kazi.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake. `Enter` ndani ya sehemu hutuma fomu.
