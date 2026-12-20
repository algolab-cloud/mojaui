Gridi ya mwezi ya kuchagua tarehe moja.

Daraja C. Mkakati: ignore. Tabia yake (gridi, kibodi, kubadilisha mwezi, `min`, `max` na tarehe zisizopatikana) inatoka kwa `ui-calendar` ya UI SDK; muundo na madarasa ni ya `calendar` ya shadcn/ui.

```heex
<.calendar id="due" value={@due} on_change="due_changed" />
```

`value` ni tarehe ya ISO (`"2026-10-16"`) au `Date`; `nil` kama hakuna. `min`, `max` na `month` hupokea maumbo hayo hayo (`month` pia kama `"2026-10"`). Ukiweka `on_change`, seva hupokea `%{"id" => id, "value" => "2026-10-16"}` mtu anapochagua tarehe.

Seva ndiyo inayomiliki thamani. `value` mpya hufika kwenye ukurasa ulio wazi kupitia `data-moja-value` na hairudishwi kwa seva. Sehemu ya ndani huchorwa mara moja kisha huachiwa UI SDK (`phx-update="ignore"`); `min`, `max` na tarehe zisizopatikana hufika kwa njia hiyo hiyo ya thamani. Mwezi au lugha ikibadilika, kitambulisho cha kifuniko hubadilika pamoja nayo na kalenda huchorwa upya.

## Lugha

Majina ya miezi na majina mafupi ya siku juu ya gridi hutoka kwa `dgettext("moja_ui", …)`, kwa hiyo hufuata lugha ya Gettext ya ukurasa, kamwe si Kiingereza cha UI SDK. UI SDK huandika majina ya kila siku yanayosomwa na visoma skrini kwa `Intl` ya kivinjari katika lugha hiyo hiyo (`locale`, ambayo chaguo-msingi ni lugha ya Gettext). Wiki huanza Jumatatu, isipokuwa kwa Kiingereza, ambapo huanza Jumapili kama shadcn/ui; tumia `week_starts_on` (0 ni Jumapili) kuchagua.

Kwa kisanduku kinachofungua kalenda, tumia `date_picker`.

## Sifa

- `id`: Kitambulisho cha kalenda. Kitambulisho cha kifuniko hutokana nacho.
- `value`: Tarehe iliyochaguliwa: `"2026-10-16"` au `Date`; `nil` kama hakuna.
- `month`: Mwezi unaoonyeshwa kwanza (`"2026-10"`, au tarehe ndani yake). Chaguo-msingi ni mwezi wa thamani, la sivyo wa leo.
- `min`: Tarehe ya mapema zaidi inayoweza kuchaguliwa. Vitufe husimama hapo.
- `max`: Tarehe ya mwisho inayoweza kuchaguliwa.
- `unavailable`: Tarehe zisizoweza kuchaguliwa (maandishi ya ISO au `Date`). Bado hupata kitovu, ili watumiaji wa kibodi wazisikie.
- `disabled`: Hakuna kinachopata kitovu wala kuchaguliwa.
- `show_outside_days`: Huonyesha siku za miezi ya kabla na baada pembeni, kama shadcn/ui.
- `fixed_weeks`: Safu sita za wiki kila mara, ili urefu usibadilike.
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
| `Enter`, `Space` | Huchagua siku yenye kitovu |
| `Tab` | Huhama kati ya vitufe vya mwezi na gridi; gridi ni kituo kimoja cha Tab |
