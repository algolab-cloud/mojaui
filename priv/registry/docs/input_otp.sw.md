Sehemu ya msimbo wa mara moja: sehemu moja halisi ya kuandika inayochorwa kama mstari wa visanduku.

HTML pamoja na hook yetu (`.InputOtp`) iliyo ndani ya faili ya kijenzi, bila UI SDK. Inafuata `input-otp` ya shadcn. Haina mtindo wa APG.

`<input>` moja ya asili ndiyo inayobeba thamani, kwa hiyo fomu, ujazaji wa kiotomatiki na teknolojia saidizi huona sehemu ya kawaida ya maandishi yenye jina `name`, `autocomplete="one-time-code"` na kibodi ya namba kwenye simu. Imelala juu ya visanduku bila kuonekana; visanduku vinaonyesha tu kilichomo. Visanduku vimefichwa kwa teknolojia saidizi, ambayo husoma sehemu ya kuandika.

```heex
<.field :let={c} field={@form[:code]} label="Msimbo wa uthibitisho">
  <.input_otp {c} length={6} on_complete="verify" />
</.field>
```

`length` ni idadi ya visanduku (chaguo-msingi `6`). `groups` huvigawanya, na kitenganishi huwekwa kati ya makundi: `groups={[3, 3]}` huchora `000-000`. Jumla ya ukubwa lazima iwe sawa na `length`.

`pattern` ni `"digits"` (kawaida) au `"alphanumeric"`. Kitufe ambacho muundo hauruhusu hupuuzwa, na msimbo uliobandikwa au kujazwa kiotomatiki hutolewa kila kisichoruhusiwa (`"123 456"` huwa `123456`). Kubandika msimbo mzima hujaza visanduku vyote, kaneti ilipokuwa popote.

`on_complete` ni jina la tukio au `%JS{}`, hutumwa pale kuandika, kubandika au kujaza kiotomatiki kwa mtu kunapojaza kisanduku cha mwisho. Hupokea `%{"id" => id, "value" => msimbo}`. Thamani ambayo seva imeweka haitumi tukio hili.

`variant` ni `joined` (safu moja ya visanduku vinavyoshiriki mistari) au `separate` (kisanduku cha peke yake kwa kila herufi). `size` ni `sm`, `default` au `lg`. `mask` inachora nukta kwenye visanduku, kwa PIN inayoandikwa mahali ambapo wengine wanaona skrini; sehemu yenyewe inabaki ya maandishi, kwa hiyo kisoma-skrini bado kinasoma kinachoandikwa.

`success` inasema kwamba msimbo ulikuwa sahihi: visanduku vinapata rangi ya mafanikio, tiki inafuata na "Msimbo umekubaliwa" inasomwa. Weka `false` hadi hapo, ili mahali pa ujumbe pawepo. Ukiweka `animate` kila herufi inapanda kwenye kisanduku chake, na safu inatikisika mara moja seva inapoukataa msimbo.

## Seva ndiyo inayomiliki thamani

`value` (au thamani ya uga wa fomu) hufika kwenye ukurasa kupitia `data-moja-value` na huandikwa kwenye sehemu ya kuandika bila tukio, kwa hiyo hakuna mrudisho. Baada ya kiraka msimbo ambao mtu ameandika hubaki; hubadilishwa tu pale thamani ya seva inapobadilika tangu kiraka cha mwisho. Ndani ya fomu, `phx-change` hupokea msimbo ulioandikwa kama kwa sehemu yoyote ya maandishi.

Sehemu ya kuandika haina maandishi yanayoonekana yenyewe. Ipe jina kwa `<.label for={id}>`, `<.field>` au `label` (`aria-label`). Makosa kutoka kwa `field` huonekana tu baada ya sehemu kutumika, na huipa sehemu `aria-invalid` na kila kisanduku mpaka wa rangi ya hatari.

Kishale bandia hupepesa kupitia Web Animations API, si kwa CSS, kwa hiyo kijenzi hakihitaji sheria ya mtindo; hakipepesi mtu anapoomba mwendo mdogo.

## Sifa

### input_otp

- `id`: id ya sehemu ya kuandika, ili `<label for>` iipe jina. Kipengele cha hook ni `"#{id}-root"`.
- `name`: jina ambalo msimbo hutumwa nalo. Ukiweka `field`, linatoka kwenye uga.
- `value`: msimbo ambao seva inao. Ukiweka `field`, unatoka kwenye uga. Ukiwa mrefu kuliko `length` hukatwa.
- `field`: uga wa fomu, kama `@form[:code]`. Unatoa id, jina, thamani na `aria-invalid`.
- `length`: idadi ya visanduku.
- `groups`: visanduku kwa kila kundi, kama `[3, 3]`. Kitenganishi huchorwa kati ya makundi. Jumla ni `length`.
- `pattern`: `digits` (kibodi ya namba) au `alphanumeric` (herufi na tarakimu).
- `variant`: `joined` (visanduku vinavyoshiriki mistari) au `separate` (kisanduku kwa kila herufi).
- `size`: visanduku vya px 36 (`default`), px 32 (`sm`) au px 40 (`lg`).
- `mask`: inachora nukta badala ya kila herufi.
- `success`: msimbo umekubaliwa: rangi ya mafanikio, tiki na ujumbe. `false` hadi hapo.
- `animate`: herufi zinapanda kwenye visanduku vyake, na safu inatikisika msimbo unapokataliwa.
- `label`: jina linalosomwa na visoma skrini, halionyeshwi. Liache ikiwa `<.label for>` au `<.field>` tayari inaipa jina.
- `disabled`: huzima sehemu ya kuandika.
- `on_complete`: jina la tukio au `%JS{}`; hupokea `%{"id" => id, "value" => msimbo}`.
- `target`: `phx-target` kwa `on_complete`.
- `class`: huunganishwa na madarasa ya kipengele cha msingi.
- `rest`: sifa nyingine zinazopelekwa kwenye `input`: `aria-*`, `autofocus`, `required`, `phx-*`.

### input_otp_group

- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: sifa nyingine, huwekwa kwenye kipengele.
- `inner_block`: visanduku vya kundi.

### input_otp_slot

- `index`: mahali pake katika msimbo, kuanzia 0.
- `char`: herufi ambayo seva huchora ndani yake.
- `variant`: `joined` au `separate`.
- `size`: `default`, `sm` au `lg`.
- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: sifa nyingine, huwekwa kwenye kipengele.

### input_otp_separator

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine, huwekwa kwenye kipengele.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
| --- | --- |
| `ArrowLeft`, `ArrowRight` | Huhamia kisanduku kilichotangulia au kinachofuata (hubadilishana kwa maandishi ya kulia-kwenda-kushoto) |
| `Home`, `End` | Huhamia kisanduku cha kwanza, au cha kwanza kilicho tupu (cha mwisho kikiwa kimejaa) |
| `Backspace` | Hufuta kisanduku kilicho kabla ya kaneti, au kilichochaguliwa, na kurudi nyuma |
| `Delete` | Hufuta kisanduku kilichochaguliwa |
| Tarakimu (herufi au tarakimu kwa `alphanumeric`) | Hujaza kisanduku na kuendelea |
