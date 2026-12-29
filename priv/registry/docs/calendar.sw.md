Gridi ya mwezi ya kuchagua tarehe, siku kadhaa au kipindi.

Tabia yake (gridi, kibodi, kubadilisha mwezi, `min`, `max` na tarehe zisizopatikana) inatoka kwa `ui-calendar` ya UI SDK; muundo na madarasa ni ya `calendar` ya shadcn/ui.

```heex
<.calendar id="due" value={@due} on_change="due_changed" />
```

`value` ni tarehe ya ISO (`"2026-10-16"`) au `Date`; `nil` kama hakuna. `min`, `max` na `month` hupokea maumbo hayo hayo (`month` pia kama `"2026-10"`). Ukiweka `on_change`, seva hupokea `%{"id" => id, "value" => "2026-10-16"}` mtu anapochagua tarehe.

Seva ndiyo inayomiliki thamani. `value` mpya hufika kwenye ukurasa ulio wazi kupitia `data-moja-value` na hairudishwi kwa seva. Sehemu ya ndani huchorwa mara moja kisha huachiwa UI SDK (`phx-update="ignore"`); `min`, `max` na tarehe zisizopatikana hufika kwa njia hiyo hiyo ya thamani. Mwezi au lugha ikibadilika, kitambulisho cha kifuniko hubadilika pamoja nayo na kalenda huchorwa upya.

## Siku kadhaa na vipindi

`mode="multiple"` humruhusu mtu kuchagua na kuondoa siku nyingi, na `mode="range"` huchukua siku ya kwanza na ya mwisho:

```heex
<.calendar id="stay" mode="range" months={2} value={@stay} on_change="stay_changed" />
```

Orodha huingia na kutoka: `["2026-10-12", "2026-10-16"]`, kwa mpangilio. Kipindi husomwa pia kutoka `Date.Range`, jozi ya `{from, to}` na ramani yenye `from` na `to`. Seva huarifiwa kipindi kikikamilika; `Escape` huacha kipindi kilichoanzwa tu. `min_days` na `max_days` huweka urefu wake, siku za pande zote zikihesabiwa, na hakipiti juu ya siku isiyopatikana bila `allow_unavailable`.

`months` huonyesha miezi kadhaa bega kwa bega, na kwenye simu mmoja chini ya mwingine. `show_week_numbers` huandika namba ya ISO 8601 kabla ya kila wiki, na kuisoma kwa visoma skrini kama jina la safu.

## Lugha

Majina ya miezi na majina mafupi ya siku juu ya gridi hutoka kwa `dgettext("moja_ui", …)`, kwa hiyo hufuata lugha ya Gettext ya ukurasa, kamwe si Kiingereza cha UI SDK. UI SDK huandika majina ya kila siku yanayosomwa na visoma skrini kwa `Intl` ya kivinjari katika lugha hiyo hiyo (`locale`, ambayo chaguo-msingi ni lugha ya Gettext). Wiki huanza Jumatatu, isipokuwa kwa Kiingereza, ambapo huanza Jumapili kama shadcn/ui; tumia `week_starts_on` (0 ni Jumapili) kuchagua.

Kwa kisanduku kinachofungua kalenda, tumia `date_picker`.

## Sifa

- `id`: Kitambulisho cha kalenda. Kitambulisho cha kifuniko hutokana nacho.
- `mode`: `single` siku moja, `multiple` siku nyingi, au `range` kipindi kutoka siku ya kwanza hadi ya mwisho.
- `value`: Tarehe iliyochaguliwa: `"2026-10-16"` au `Date`; `nil` kama hakuna. Orodha yake kwa `multiple`; `[from, to]`, `{from, to}` au `Date.Range` kwa `range`.
- `month`: Mwezi unaoonyeshwa kwanza (`"2026-10"`, au tarehe ndani yake). Chaguo-msingi ni mwezi wa thamani, la sivyo wa leo.
- `months`: Miezi mingapi inaonyeshwa bega kwa bega.
- `page_by`: Kama vitufe vya mwezi hugeuza mwezi mmoja (`month`) au yote inayoonyeshwa (`page`).
- `min`: Tarehe ya mapema zaidi inayoweza kuchaguliwa. Vitufe husimama hapo.
- `max`: Tarehe ya mwisho inayoweza kuchaguliwa.
- `unavailable`: Tarehe zisizoweza kuchaguliwa (maandishi ya ISO, `Date` au `Date.Range`). Bado hupata kitovu, ili watumiaji wa kibodi wazisikie.
- `min_days`: Siku chache zaidi za kipindi, pande zote zikihesabiwa.
- `max_days`: Siku nyingi zaidi za kipindi, pande zote zikihesabiwa.
- `allow_unavailable`: Huruhusu kipindi kupita juu ya siku zisizopatikana. Bado haziwezi kuwa mwanzo au mwisho.
- `disabled`: Hakuna kinachopata kitovu wala kuchaguliwa.
- `show_outside_days`: Huonyesha siku za miezi ya kabla na baada pembeni, kama shadcn/ui.
- `day_shape`: Umbo la siku: `square` (pembe za kitufe) au `round` (duara; kwenye kipindi ukanda pia una ncha za duara).
- `fixed_weeks`: Safu sita za wiki kila mara, ili urefu usibadilike.
- `show_week_numbers`: Huandika namba ya wiki ya ISO 8601 kabla ya kila wiki.
- `caption`: `dropdown` humwezesha mtu kuchagua mwezi na mwaka kutoka orodha mbili.
- `week_starts_on`: Siku ya kwanza ya wiki, 0 ni Jumapili. Chaguo-msingi ni Jumapili kwa Kiingereza, Jumatatu kwa lugha nyingine.
- `locale`: Lugha ya majina ya siku yanayosomwa na visoma skrini. Chaguo-msingi ni lugha ya Gettext.
- `today`: Huweka tarehe ya leo (inayowekewa `aria-current`). Chaguo-msingi ni leo kwenye kivinjari.
- `on_change`: Jina la tukio au `%JS{}`; hupokea `%{"id" => id, "value" => value}`.
- `target`: `phx-target` kwa `on_change`.
- `class`: Huunganishwa na madarasa ya kalenda.
- `rest`: Sifa nyingine, huwekwa kwenye kifuniko.

## Kibodi

Mtindo: Date Picker Dialog (gridi)

| Kitufe | Kitendo |
| --- | --- |
| `ArrowLeft`, `ArrowRight` | Huenda siku iliyotangulia au inayofuata, hadi mwezi unaofuata inapohitajika |
| `ArrowUp`, `ArrowDown` | Huenda siku ile ile ya wiki iliyotangulia au inayofuata |
| `Home`, `End` | Huenda siku ya kwanza au ya mwisho ya wiki |
| `PageUp`, `PageDown` | Huenda siku ile ile ya mwezi uliotangulia au unaofuata |
| `Shift + PageUp`, `Shift + PageDown` | Huenda siku ile ile ya mwaka uliotangulia au unaofuata |
| `Enter`, `Space` | Huchagua siku yenye kitovu; katika kipindi, ya kwanza kisha ya mwisho |
| `Escape` | Huacha kipindi ambacho siku yake ya mwisho haijachaguliwa |
| `Tab` | Huhama kati ya vitufe vya mwezi na gridi; gridi ni kituo kimoja cha Tab |
