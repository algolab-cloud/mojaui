Kisanduku kinachofungua kalenda kwenye dirisha dogo ili kuchagua tarehe moja.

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

Kuchagua kipindi (range) bado hakupo.

## Sifa

- `id`: Kitambulisho cha kitufe cha kufungua. Vitambulisho vingine hutokana nacho. Lebo yenye kitambulisho `"<id>-label"` (kama `field` inavyoichora) hukipa jina.
- `field`: Sehemu ya fomu (`@form[:due]`): hutoa jina, thamani na makosa.
- `name`: Jina ambalo thamani hutumwa nalo.
- `value`: Tarehe iliyochaguliwa: `"2026-10-16"` au `Date`; `nil` kama hakuna.
- `placeholder`: Huonyeshwa wakati hakuna tarehe iliyochaguliwa. Chaguo-msingi ni "Chagua tarehe" kwa lugha ya ukurasa.
- `label`: Jina la sehemu kwa visoma skrini, pale hakuna lebo inayoonekana. Halionyeshwi.
- `min`: Tarehe ya mapema zaidi inayoweza kuchaguliwa.
- `max`: Tarehe ya mwisho inayoweza kuchaguliwa.
- `unavailable`: Tarehe zisizoweza kuchaguliwa (maandishi ya ISO au `Date`).
- `week_starts_on`: Siku ya kwanza ya wiki, 0 ni Jumapili. Chaguo-msingi ni Jumapili kwa Kiingereza, Jumatatu kwa lugha nyingine.
- `locale`: Lugha ya majina ya siku yanayosomwa na visoma skrini. Chaguo-msingi ni lugha ya Gettext.
- `today`: Huweka tarehe ya leo. Chaguo-msingi ni leo kwenye kivinjari.
- `show_today`: Huongeza kitufe cha "Leo" juu ya kalenda.
- `size`: `default` (urefu wa 36 px) au `sm` (32 px).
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
| `Enter`, `Space` | Kwenye kitufe: hufungua kalenda na kuweka kitovu kwenye tarehe iliyochaguliwa, au leo. Kwenye tarehe: huichagua, hufunga kalenda na kurudisha kitovu kwenye kitufe |
| `ArrowLeft`, `ArrowRight` | Huenda siku iliyotangulia au inayofuata |
| `ArrowUp`, `ArrowDown` | Huenda siku ile ile ya wiki iliyotangulia au inayofuata |
| `Home`, `End` | Huenda siku ya kwanza au ya mwisho ya wiki |
| `PageUp`, `PageDown` | Huenda siku ile ile ya mwezi uliotangulia au unaofuata |
| `Shift + PageUp`, `Shift + PageDown` | Huenda siku ile ile ya mwaka uliotangulia au unaofuata |
| `Escape` | Hufunga kalenda bila kuchagua na kurudisha kitovu kwenye kitufe |
| `Tab` | Huhama kati ya machaguo ya haraka, vitufe vya mwezi na gridi |
