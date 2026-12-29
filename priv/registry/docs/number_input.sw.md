Sehemu ya namba yenye kitufe cha kushusha hatua moja na cha kupandisha hatua moja.

HTML pamoja na hook yetu (`.NumberInput`) iliyo ndani ya faili ya kijenzi, bila UI SDK. Inafuata mtindo wa APG wa Spin Button. Udhibiti mzima ni umbo la `input`: `h-9`, `rounded-md`, mpaka wa 1 px, kwa hiyo unalingana na sehemu ya kuandika na kitufe cha orodha ya kuchagua kwenye safu moja. `size="sm"` inatoa `h-8`.

```heex
<.field :let={c} field={@form[:quantity]} label="Idadi">
  <.number_input {c} min={1} max={10} />
</.field>
```

`variant` ni mwonekano wa umbo: `outline` (mpaka, wa kawaida), `filled` (usuli wa kijivu) au `underline` (mstari mmoja chini). `size` ni `sm`, `default` au `lg`. Majina ni yale yale kwenye `input`, `textarea`, `native_select`, `number_input`, `password_input` na `phone_input`, kwa hiyo sehemu za fomu moja zinaweza kufanana.

## Kwa nini sehemu ya maandishi

Sehemu ni `type="text"` yenye `inputmode="decimal"` na `role="spinbutton"`, si `type="number"`. Sehemu ya namba huchora kipanga chake, hubadilisha thamani kwa gurudumu la kipanya, hupokea herufi kwenye Firefox, huonyesha thamani kwa lugha ya kivinjari, na hurudisha thamani tupu mtu akiwa katikati ya kuandika `1.`. Hii huhifadhi maandishi kama yalivyoandikwa, huruhusu tu herufi za namba, hutuma thamani yenye `.` kama alama ya desimali, na hupiga hatua zake yenyewe, kwa hiyo hatua ya `0.1` haionyeshi kamwe `0.30000000000000004`. Simu bado inaonyesha kibodi ya desimali. `min`, `max` na `step` hupelekwa kwa teknolojia saidizi kama `aria-valuemin`, `aria-valuemax` na `aria-valuenow`.

## Kupiga hatua

`min` na `max` huweka mipaka; hatua itakayovuka mpaka husimama hapo, na kitufe kisichoweza kwenda mbali zaidi huzimwa. `step` (chaguo-msingi `1`) ni ukubwa wa hatua moja; `PageUp` na `PageDown` huchukua kumi. Thamani iliyoandikwa kwa mkono hubaki mtu anapoandika, na mtu akitoka kwenye sehemu hushikiliwa ndani ya `min` na `max`. Sehemu tupu huanza hatua kutoka `0`.

Kushikilia kitufe hurudia hatua baada ya kusimama kidogo.

Thamani hufika kwa seva kama ya sehemu yoyote ya maandishi: `phx-change` ya fomu huipokea baada ya kila hatua. Vitufe haviko kwenye mpangilio wa Tab (vitufe vya kibodi hufanya kazi hiyo hiyo), na vinapewa jina na `decrease_label` na `increase_label`.

`controls` ni mahali pa vitufe: `split` ni kimoja kila upande, `end` ni vyote viwili mwishoni na namba mwanzoni, na `none` inaviacha, kwa safu nyembamba ambapo vitufe vya kibodi vinatosha. `animate` inafanya namba isogee juu au chini kidogo inapobadilishwa kwa hatua, ili mwelekeo uonekane.

## Seva ndiyo inayomiliki thamani

`value` (au thamani ya uga wa fomu) hufika kwenye ukurasa kupitia `data-moja-value` na huandikwa kwenye sehemu ya kuandika bila tukio, kwa hiyo hakuna mrudisho. Baada ya kiraka maandishi ambayo mtu ameandika hubaki; hubadilishwa tu pale thamani ya seva inapobadilika tangu kiraka cha mwisho.

Sehemu ya kuandika haina maandishi yanayoonekana yenyewe. Ipe jina kwa `<.label for={id}>` au `<.field>`. Makosa kutoka kwa `field` huonekana tu baada ya sehemu kutumika.

## Sifa

### number_input

- `id`: id ya sehemu ya kuandika, ili `<label for>` iipe jina. Kipengele cha hook ni `"#{id}-root"`.
- `name`: jina ambalo namba hutumwa nalo. Ukiweka `field`, linatoka kwenye uga.
- `value`: namba ambayo seva inayo: namba, `Decimal` au maandishi. Ukiweka `field`, inatoka kwenye uga.
- `field`: uga wa fomu, kama `@form[:quantity]`. Unatoa id, jina, thamani na `aria-invalid`.
- `min`: thamani ya chini kabisa. Namba, au `nil` kama hakuna.
- `max`: thamani ya juu kabisa. Namba, au `nil` kama hakuna.
- `step`: ukubwa wa hatua moja. `PageUp` na `PageDown` huchukua kumi.
- `variant`: mwonekano wa umbo: `outline` ina mpaka, `filled` ina usuli wa kijivu na `underline` ina mstari mmoja chini. Majina ni yale yale kwenye kila sehemu ya maandishi.
- `size`: `default` ni `h-9` (px 36), `sm` ni `h-8` na `lg` ni `h-10`.
- `controls`: vitufe: `split` (kimoja kila upande), `end` (vyote viwili mwishoni) au `none`.
- `animate`: namba inasogea kidogo juu au chini inapobadilishwa kwa hatua.
- `disabled`: huzima sehemu na vitufe vyote viwili.
- `decrease_label`: jina la kitufe cha kushusha. Chaguo-msingi ni "Punguza" kwa lugha ya ukurasa.
- `increase_label`: jina la kitufe cha kupandisha. Chaguo-msingi ni "Ongeza" kwa lugha ya ukurasa.
- `class`: huunganishwa na madarasa ya kisanduku, kwa hiyo yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye `input`: `placeholder`, `aria-*` (kama `aria-describedby`), `phx-*`.

## Kibodi

Mtindo: Spin Button

| Kitufe | Kitendo |
| --- | --- |
| `ArrowUp` | Huongeza thamani kwa hatua moja |
| `ArrowDown` | Hupunguza thamani kwa hatua moja |
| `PageUp` | Huongeza thamani kwa hatua kumi |
| `PageDown` | Hupunguza thamani kwa hatua kumi |
| `Home` | Huweka thamani kuwa `min`, ikiwa ipo |
| `End` | Huweka thamani kuwa `max`, ikiwa ipo |
