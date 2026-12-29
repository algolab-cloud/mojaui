Kidhibiti cha fomu pamoja na lebo yake, maelezo na maandishi ya kosa.

HTML tu, hakuna JavaScript. Haitaji mtindo wa APG; inaunganisha vipengele asilia (`for`, `aria-describedby`, `aria-invalid`).

`field/1` inachora lebo (`for` id ya kidhibiti), kidhibiti chenyewe, maelezo chini yake na maandishi ya kosa chini ya hayo, kisha inampa kidhibiti sifa zinazovifunga pamoja. Mtumiaji anazisambaza:

```heex
<.field :let={c} field={@form[:email]} label="Barua pepe" description="Hatuishiriki na yeyote.">
  <.input {c} type="email" autocomplete="email" />
</.field>
```

`c` ni ramani yenye `id`, `name`, `value`, `aria-describedby` na `aria-invalid` (na `disabled: true` uga ukiwa umezimwa). `aria-describedby` inataja tu id zilizo kwenye ukurasa: `<id>-description` kukiwa na maelezo, `<id>-error` kosa likionyeshwa. `aria-invalid` ni `"true"` wakati kosa linaonyeshwa, kwa hiyo kidhibiti kinapata mpaka wa rangi ya hatari.

`mark` inasema kando ya lebo kwamba jibu ni `required` (nyota, inayosomwa "inahitajika") au `optional` (kwa maneno). Weka alama kwa zile zilizo chache kwenye fomu. Ni maandishi tu: mpe kidhibiti `required` mwenyewe.

`description_position="above"` inaweka maelezo kati ya lebo na kidhibiti, kwa msaada unaohitajika kabla ya kuandika.

Ukiweka `animate` maandishi ya kosa yanafunguka kwa urefu wake, ili uga zilizo chini zisogee na zisiruke; kivinjari kisicho na `@starting-style` kinayaonyesha mara moja.

## Makosa

Ukiweka `field`, makosa yanaonyeshwa tu baada ya kidhibiti kutumika (`Phoenix.Component.used_input?/1`), ili fomu isianze ikiwa nyekundu yote. `errors` inachukua nafasi ya makosa ya uga na inaonyeshwa kila mara. Kosa ni jozi ya `{ujumbe, chaguo}` kama Ecto na `Phoenix.HTML.FormField` zinavyotoa, au maandishi ambayo tayari yametafsiriwa.

Jozi inatafsiriwa wakati wa kuchora kupitia Gettext ya programu yako, domeni `errors`: `Gettext.dgettext/4` kwa ujumbe, `Gettext.dngettext/6` chaguo likiwa na `:count`. Kisakinishi kinaelekeza hili kwenye Gettext ya programu yako. Ujumbe usio na tafsiri unaonekana kwa Kiingereza.

Kosa ni kizuizi cha `role="alert"`, kwa hiyo kisoma-skrini kinalitangaza linapotokea. Makosa kadhaa yanaonyeshwa kama orodha.

## Sifa

- `field`: uga wa fomu, kama `@form[:email]`. Unatoa id, jina, thamani na makosa.
- `id`: id ya kidhibiti. Inahitajika ikiwa hakuna `field`. Id za sehemu nyingine zinatokana nayo.
- `name`: linapelekwa kwa kidhibiti. Ukiweka `field`, linatoka kwenye uga.
- `value`: inapelekwa kwa kidhibiti. Ukiweka `field`, inatoka kwenye uga.
- `label`: jina linaloonekana la kidhibiti.
- `description`: maelezo ya msaada chini ya kidhibiti. `aria-describedby` ya kidhibiti inayataja.
- `errors`: inachukua nafasi ya makosa ya uga na inaonyeshwa kila mara: jozi za `{ujumbe, chaguo}` (zinatafsiriwa kutoka domeni ya `errors` ya programu yako) au maandishi yaliyotafsiriwa tayari.
- `orientation`: `horizontal` inaweka lebo na maandishi kando ya kidhibiti.
- `description_position`: `below` (kawaida) au `above`, inayoweka maelezo kabla ya kidhibiti. Kwa mpangilio wa wima.
- `mark`: inasema kando ya lebo kwamba jibu ni `required` au `optional`.
- `animate`: maandishi ya kosa yanafunguka kwa urefu wake yanapotokea.
- `disabled`: inafifisha lebo na kumpa kidhibiti `disabled: true`.
- `class`: madarasa ya ziada. Yanaunganishwa baada ya madarasa ya msingi, kwa hiyo yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye kipengele cha nje.
- `inner_block`: kidhibiti. `:let` inapokea ramani ya kusambaza juu yake.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Haipati kitovu cha kibodi; kidhibiti chake ndicho kinachopata.
