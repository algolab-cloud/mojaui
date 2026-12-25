Kisanduku kinachofungua kalenda kwenye dirisha dogo ili kuchagua tarehe, kipindi au tarehe na saa.

Daraja C. Mkakati: ignore. Kichagua tarehe cha shadcn/ui ni popover inayozunguka kalenda, na hiki pia ni hivyo: `ui-popover` ya UI SDK (dirisha dogo, Escape, kubonyeza nje, kurudisha kitovu) inayozunguka `ui-calendar` ya UI SDK (gridi na vitufe vyake), na madarasa na majina ya kalenda kutoka `calendar`.

```heex
<.date_picker id="due" name="due" value={@due} />
```

Ndani ya fomu, tumia `field={@form[:due]}`, au sambaza kile ambacho `field` hutoa:

```heex
<.field :let={c} field={@form[:due]} label="Tarehe ya mwisho">
  <.date_picker {c} />
</.field>
```

Thamani ni tarehe ya ISO (`"2026-10-16"`). Hubebwa na `<input hidden>` yenye jina la sehemu ya fomu, kwa hiyo `phx-change` na kutuma fomu huipokea bila hook, na `form/3` ya `Phoenix.LiveViewTest` inaweza kuiweka kama sehemu nyingine yoyote. Kuchagua tarehe hutuma tukio la `input` kutoka kwenye kisanduku hicho. Ukiweka `on_change`, seva pia hupokea `%{"id" => id, "value" => value}`.

Kitufe cha kufungua kina umbo la `input` (`h-9 rounded-md border`, upana na nafasi za ndani zile zile), huonyesha tarehe iliyochaguliwa kwa lugha ya ukurasa ("16 Oktoba 2026") au maandishi ya kishikilia nafasi, na huchora `calendar` ya Lucide. Dirisha hufunguka chini yake, likianzia ukingo ule ule, px 4 mbali. Kitufe kina `id` unayotoa. Jina lake kwa visoma skrini ni lebo ya sehemu ikifuatiwa na kile kinachoonyesha ("Tarehe ya mwisho, 16 Oktoba 2026"), kupitia `aria-labelledby` kwenye `"<id>-label"` (`label` ya `field`, au sifa ya `label`, isiyoonekana) na `"<id>-text"`, kwa hiyo maandishi yanayoonekana huwa sehemu ya jina kila mara.

Seva ndiyo inayomiliki thamani. `value` mpya hufika kwenye ukurasa ulio wazi kupitia `data-moja-value` na hairudishwi kwa seva. Sehemu ya ndani huchorwa mara moja kisha huachiwa UI SDK (`phx-update="ignore"`); mipaka hufika kwa njia hiyo hiyo ya thamani. Maandishi ya kishikilia nafasi, makosa au machaguo ya haraka yakibadilika, kitambulisho cha kifuniko hubadilika pamoja nayo na kichagua huchorwa upya.

## Machaguo ya haraka

`show_today` huongeza kitufe cha "Leo" juu ya kalenda (leo kwenye kivinjari). Kila slot ya `:preset` huongeza kitufe cha tarehe yako mwenyewe:

```heex
<.date_picker id="due" name="due" show_today>
  <:preset value={Date.add(Date.utc_today(), 7)}>Baada ya wiki moja</:preset>
</.date_picker>
```

## Kipindi

`mode="range"` huchagua siku ya kwanza na ya mwisho, kwenye miezi miwili bega kwa bega:

```heex
<.date_picker id="stay" mode="range" name="stay" value={{~D[2026-10-12], ~D[2026-10-16]}} />
```

Dirisha hufungwa siku ya mwisho ikichaguliwa, na seva huarifiwa mara moja. Fomu hutuma `stay[from]` na `stay[to]`; `end_field` au `end_name` huipa siku ya mwisho sehemu yake, na jina ulilotoa hubaki la siku ya kwanza. `on_change` hupokea `["2026-10-12", "2026-10-16"]`.

`periods` huongeza vipindi vilivyo tayari kando ya kalenda, vinavyohesabiwa kuanzia leo kwenye kivinjari: `today`, `yesterday`, `last_7_days`, `last_30_days`, `this_month`, `last_month`, `this_year`. Majina yake yametafsiriwa. `:preset` yako mwenyewe hupokea kipindi kama thamani.

## Tarehe na saa

`time` huweka sehemu ya saa chini ya kalenda. Thamani huwa tarehe na saa, `"2026-10-16T14:30"`, kama `NaiveDateTime` au sehemu ya `Ecto` ya aina hiyo inavyoipokea. Dirisha hubaki wazi siku ikichaguliwa, na kitufe chake cha Funga hulifunga. `default_time` ni saa inayopewa siku ya kwanza kuchaguliwa.

## Sifa

- `id`: Kitambulisho cha kitufe cha kufungua. Vitambulisho vingine hutokana nacho. Lebo yenye kitambulisho `"<id>-label"` (kama `field` inavyoichora) hukipa jina.
- `mode`: Tarehe moja (`single`), au kipindi (`range`).
- `end_field`: Katika kipindi, sehemu ya fomu ya siku ya mwisho; `field` huwa ya siku ya kwanza.
- `end_name`: Katika kipindi, jina ambalo siku ya mwisho hutumwa nalo; `name` huwa la siku ya kwanza.
- `field`: Sehemu ya fomu (`@form[:due]`): hutoa jina, thamani na makosa.
- `name`: Jina ambalo thamani hutumwa nalo.
- `value`: Tarehe iliyochaguliwa: `"2026-10-16"` au `Date`; `nil` kama hakuna. Ukiwa na `time`, `"2026-10-16T14:30"` au `NaiveDateTime`. Katika kipindi, `{from, to}`, `[from, to]` au `Date.Range`.
- `placeholder`: Huonyeshwa wakati hakuna tarehe iliyochaguliwa. Chaguo-msingi ni "Chagua tarehe" kwa lugha ya ukurasa.
- `label`: Jina la sehemu kwa visoma skrini, pale hakuna lebo inayoonekana. Halionyeshwi.
- `min`: Tarehe ya mapema zaidi inayoweza kuchaguliwa.
- `max`: Tarehe ya mwisho inayoweza kuchaguliwa.
- `unavailable`: Tarehe zisizoweza kuchaguliwa (maandishi ya ISO, `Date` au `Date.Range`).
- `months`: Miezi mingapi inaonyeshwa bega kwa bega. Chaguo-msingi ni 1, au 2 katika kipindi.
- `min_days`: Siku chache zaidi za kipindi, pande zote zikihesabiwa.
- `max_days`: Siku nyingi zaidi za kipindi, pande zote zikihesabiwa.
- `periods`: Vipindi vilivyo tayari kando ya kalenda.
- `time`: Huongeza saa kwenye tarehe. Si kwa kipindi.
- `default_time`: Ukiwa na `time`, saa inayopewa siku pale ambapo hakuna iliyochaguliwa.
- `caption`: `dropdown` humwezesha mtu kuchagua mwezi na mwaka kutoka orodha mbili, kama `calendar`.
- `week_starts_on`: Siku ya kwanza ya wiki, 0 ni Jumapili. Chaguo-msingi ni Jumapili kwa Kiingereza, Jumatatu kwa lugha nyingine.
- `locale`: Lugha ya majina ya siku yanayosomwa na visoma skrini. Chaguo-msingi ni lugha ya Gettext.
- `today`: Huweka tarehe ya leo. Chaguo-msingi ni leo kwenye kivinjari.
- `show_today`: Huongeza kitufe cha "Leo" juu ya kalenda.
- `size`: `default` (urefu wa 36 px) au `sm` (32 px).
- `side`: ukingo ambapo orodha hufunguka: `top`, `right`, `bottom` (kawaida) au `left`. Hugeuka upande wa pili nafasi ikikosekana.
- `align`: jinsi inavyojipanga kwenye ukingo huo: `start` (kawaida), `center` au `end`.
- `disabled`: Huzima kichagua: hakipati kitovu wala hakibadiliki, na thamani yake haitumwi.
- `required`: Fomu haitumwi mpaka tarehe ichaguliwe.
- `on_change`: Jina la tukio au `%JS{}`; hupokea `%{"id" => id, "value" => value}`.
- `on_open_change`: Jina la tukio au `%JS{}`; hupokea `%{"id" => id, "open" => boolean}`.
- `target`: `phx-target` kwa matukio.
- `class`: Huunganishwa na madarasa ya kitufe cha kufungua.
- `content_class`: Huunganishwa na madarasa ya dirisha.
- `rest`: Sifa nyingine, huwekwa kwenye kifuniko, isipokuwa `aria-describedby` na `aria-invalid`, ambazo huwekwa kwenye kitufe.
- `preset`: Tarehe ya haraka, kama kitufe juu ya kalenda. `value` ni tarehe inayochaguliwa: `"2026-10-23"` au `Date`.

## Kibodi

Mtindo: Date Picker Dialog

| Kitufe | Kitendo |
| --- | --- |
| `Enter`, `Space` | Kwenye kitufe: hufungua kalenda na kuweka kitovu kwenye tarehe iliyochaguliwa, au leo. Kwenye tarehe: huichagua, hufunga kalenda na kurudisha kitovu kwenye kitufe; katika kipindi, tarehe ya mwisho ndiyo hufanya hivyo |
| `ArrowLeft`, `ArrowRight` | Huenda siku iliyotangulia au inayofuata |
| `ArrowUp`, `ArrowDown` | Huenda siku ile ile ya wiki iliyotangulia au inayofuata |
| `Home`, `End` | Huenda siku ya kwanza au ya mwisho ya wiki |
| `PageUp`, `PageDown` | Huenda siku ile ile ya mwezi uliotangulia au unaofuata |
| `Shift + PageUp`, `Shift + PageDown` | Huenda siku ile ile ya mwaka uliotangulia au unaofuata |
| `Escape` | Huacha kipindi kilichoanzwa tu; la sivyo hufunga kalenda bila kuchagua na kurudisha kitovu kwenye kitufe |
| `Tab` | Huhama kati ya machaguo ya haraka, vitufe vya mwezi, gridi na saa |
