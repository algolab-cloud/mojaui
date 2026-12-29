Matukio katika mwezi, wiki, siku chache, siku moja, orodha au safu, yanayochorwa na seva.

```heex
<.event_calendar id="diary" label="Shajara" date={@date} view={@view} events={@events}
  on_navigate="show" />
```

```elixir
def handle_event("show", %{"date" => date, "view" => view}, socket),
  do: {:noreply, assign(socket, date: date, view: view)}
```

Kuchagua tarehe kwenye fomu tumia `calendar` au `date_picker`; hii inaonyesha nini kinatokea lini. Ina urefu wa pikseli 640, na `class` inaipa urefu mwingine, kama `h-full`.

`events` ni orodha ya ramani: `value` ya pekee na `label`; `start` na `end` (`NaiveDateTime`, `DateTime` au maandishi ya ISO; bila `end` ni saa moja); kwa siku nzima `Date`, au `all_day: true`; na ukitaka `category` au `tone`, `note` na `disabled`. Kabla ya maandishi kuna nukta, au `icon` unayoitaja, au `avatars` ndogo: ramani zenye `name`, na ukitaka `src` au `tone`. `badge` ni herufi chache mwishoni, kama `"30m"`. Toa matukio ya kipindi kinachoonekana, tazama `period/3`.

`month` inaonyesha matukio yanayoenea kwenye siku, au `max_events`, kisha "+2 zaidi", inayofungua mengine. Kwenye simu siku inaonyesha nukta, na kuibonyeza kunaifungua. `week`, `days` (siku `day_count`) na `day` zinapanga matukio kwa saa, na ya siku nzima safu ya juu. Tukio ambalo maandishi yake yamekatwa linaonyesha yote likielekezwa au likiwa na fokasi. `agenda` ni orodha ya siku. `lanes` ni siku moja yenye safu kwa kila mtu, chumba au gari.

Ukiwa ndani ya kalenda, na si kwenye sehemu ya kuandika, vitufe vinavyoonyeshwa kwenye menyu vinachagua mwonekano: `M`, `W`, `D`, `5`, `A` na `G`. `shortcuts={false}` inavizima.

Kichwa cha upau ni kitufe pia: kinafungua mwezi wa kuchagua tarehe ya kwenda, na kinatuma `on_navigate`. Ukileta matukio ya mwezi mwingine, weka `loading`: bila matukio nafasi yake inashikiliwa.

`on_select` inatumwa na `item` tukio likibonyezwa. `on_slot_select` inafanya kila muda ulio wazi kuwa kitufe, na inatumwa na `start`, `end` na `all_day`. Buruta juu ya muda au siku kadhaa, au shikilia `Shift` na ubonyeze vitufe vya mishale, kupata muda mrefu zaidi. Kwa `add_button` siku ya mwezi ina pia kitufe kidogo cha kuongeza.

Kwa `on_move` tukio linaburutwa kwenda siku au saa nyingine, na ncha zake mbili zinaburutwa kulirefusha au kulifupisha. Tukio la seva lina `item`, `start`, `end` na `all_day`, na `move/2` inaliandika kwenye orodha yako. Seva isipolihamisha, linarudi. Badiliko la seva katikati ya kuburuta halilikatishi. `movable`, `resizable` na `drawable` zinazima sehemu moja moja. `overlap={false}` inaonyesha ukiburuta kwamba muda umechukuliwa; hakiki kwenye seva pia.

Kwa `on_settings` upau una kitufe "Mipangilio": kinachoonyeshwa, saa za siku na hatua, kinachoweza kuhamishwa na saa. Seva inatunza kila chaguo. Tukio lina `setting` na `to`, au `reset`, na `settings/2` inaliweka kwenye ramani unayoipa kalenda:

```elixir
def handle_event("settings", params, socket),
  do: {:noreply, update(socket, :settings, &settings(&1, params))}
```

```heex
<.event_calendar id="diary" label="Shajara" events={@events} on_settings="settings" {@settings} />
```

Tukio lenye `repeat` linajirudia: `%{every: "week", weekdays: [1, 3], count: 20, except: [~D[2027-03-10]]}`. `every` ni `"day"`, `"week"`, `"month"` au `"year"`; kanuni zote ziko kwenye `MojaUI.Repeat`, ambayo pia inahesabu siku za kipindi unachotaka. Toa mfululizo kila siku zake zinapoweza kuonekana, hata kama ulianza zamani. Tukio hilo lina alama ndogo, na "Linajirudia" inasomwa. `on_select` na `on_move` zinapata pia `repeat_day`, siku yake kwenye mfululizo, ili uweze kuuliza: hili tu, au yote. `move/3` inabadilisha siku hiyo moja, na kwa `repeat: "all"` mfululizo wote.

Kwa `lanes` mwonekano `lanes` una safu kwa kila mtu, chumba au gari: ramani zenye `value`, `label` na ukitaka `note`. `lane` ya tukio inataja safu yake; lisilo na safu liko kwenye safu ya mwisho, "Halijapangiwa", inayoonekana ikihitajika tu. Kwa `lanes_in={["lanes", "week"]}` kila siku ya wiki inagawanywa kwa safu, inayofaa safu mbili au tatu. Safu zinasogea kando na saa zinabaki. `on_move` ina `lane` pia, ambayo ni `""` kwa "Halijapangiwa".

Kwa `time_zone`, kama `"Africa/Nairobi"`, tukio lenye `DateTime` au maandishi ya ISO yenye tofauti ya saa linaonyeshwa kwa saa ya ukanda huo. `NaiveDateTime` na `Date` hazibadiliki. **Elixir inajua UTC pekee.** Kwa ukanda mwingine programu yako inahitaji hifadhidata ya kanda za saa, kama kifurushi `tz`; kiongeze kwenye `mix.exs` na ukitaje kwenye `config/config.exs`:

```elixir
config :elixir, :time_zone_database, Tz.TimeZoneDatabase
```

Bila hiyo, na kwa ukanda usiojulikana, kalenda inatoa `ArgumentError` inayoeleza la kufanya. Hakiki kwanza ukanda ulioandikwa na mtu kwa `DateTime.now/1`. `on_move` na `on_slot_select` zinatuma saa za ukanda huo pamoja na `time_zone`; `move/3` inazirudisha kwenye ukanda wa tukio.

Mstari wa saa ya sasa unaanza na `now`, ambayo utoe kwa saa za mahali alipo mtu; bila hiyo saa ya `time_zone` inatumika, au ya seva.

## Sifa

- `id`: kitambulisho cha kalenda.
- `label`: jina la kalenda kwa kisoma skrini.
- `events`: matukio.
- `date`: siku inayoonyeshwa, au siku yoyote ya mwezi au wiki hiyo. Kawaida ni leo.
- `view`: `month`, `week`, `day`, `days`, `agenda` au `lanes`.
- `views`: mionekano ambayo mtu anaweza kuchagua. Kawaida ni yote, `lanes` ikiwa kuna safu tu.
- `shortcuts`: kama kitufe cha kibodi kinachagua mwonekano ukiwa ndani ya kalenda.
- `now`: saa ya sasa kwa saa za mahali alipo mtu.
- `categories`: ramani zenye `value`, `label` na `tone`; zinaonyeshwa kama ufunguo.
- `marker`: kwenye mwezi tukio ni kisanduku chenye rangi (`box`) au maandishi baada ya nukta (`dot`).
- `max_events`: mistari mingapi kwa siku ya mwezi. Kawaida ni inayoenea.
- `week_starts_on`: 0 ni Jumapili. Kawaida ni Jumapili kwa Kiingereza na Jumatatu kwingine.
- `weekends`: kama Jumamosi na Jumapili zinaonyeshwa.
- `week_numbers`: namba ya ISO ya kila wiki.
- `now_line`: mstari wa saa ya sasa.
- `mark_days_off`: kama `days_off` zina rangi hafifu nyuma.
- `days_off`: siku za wiki, 1 ni Jumatatu, na tarehe, kama sikukuu.
- `add_button`: kitufe cha kuongeza kwenye kila siku ya mwezi. Kinahitaji `on_slot_select`.
- `fixed_weeks`: wiki sita kila mwezi, ili wiki isibadilike urefu; kwa `false` ni wiki zilizopo.
- `time_format`: `24` au `12`.
- `first_hour`: siku inaanza saa ngapi kwenye mionekano ya saa.
- `last_hour`: inaisha saa ngapi.
- `scroll_to`: saa iliyo juu mwanzoni.
- `hour_height`: urefu wa saa moja, kwa pikseli.
- `interval`: dakika kati ya mistari miwili na saa zake.
- `slot_minutes`: urefu wa muda ulio wazi, kwa dakika.
- `step`: hatua ya kuhamisha, kwa dakika.
- `day_count`: mwonekano `days` una siku ngapi.
- `agenda_days`: `agenda` inaonyesha siku ngapi mbele.
- `lanes`: ramani zenye `value`, `label` na `note`: safu moja kwa kila moja kwenye mwonekano `lanes`.
- `lanes_in`: mionekano ya saa inayogawanywa kwa safu.
- `lane_width`: upana mdogo kabisa wa safu, kwa pikseli.
- `time_zone`: inaonyesha matukio kwa ukanda huu, kama `Africa/Nairobi`. Inahitaji hifadhidata ya kanda za saa.
- `time_zones`: kanda za kuchagua kwenye mipangilio: maandishi au `{jina, ukanda}`.
- `time_zone_database`: moduli ya hifadhidata. Kawaida ni ile ya programu yako.
- `on_navigate`: jina la tukio au `%JS{}`; inapokea `date` na `view`.
- `on_select`: jina la tukio au `%JS{}`; inapokea `item`, na `repeat_day` likijirudia.
- `on_slot_select`: jina la tukio au `%JS{}`; inapokea `start`, `end` na `all_day`, na `lane` na `time_zone` zikiwekwa.
- `on_move`: inaruhusu kuhamisha na kurefusha matukio; inapokea `item`, `start`, `end` na `all_day`, na `repeat_day`, `lane` na `time_zone` zikiwepo.
- `on_settings`: jina la tukio au `%JS{}`; inaonyesha "Mipangilio" na inapokea `setting` na `to`, au `reset`. Tazama `settings/2`.
- `movable`: kama matukio yanaweza kuhamishwa.
- `resizable`: kama urefu wake unaweza kubadilishwa.
- `drawable`: kama kuburuta juu ya muda ulio wazi kunauchukua wote.
- `overlap`: kwa `false` muda uliochukuliwa kwenye safu hiyo unakataliwa unapoburuta.
- `target`: `phx-target` ya matukio.
- `loading`: matukio yako njiani: nafasi yake inashikiliwa, au ya zamani yanafifia.
- `class`: kwenye fremu. Inatoa urefu mwingine, kama `h-full`.
- `rest`: sifa nyingine zinazopelekwa kwenye kalenda.
- `actions`: mwisho wa upau, kama kitufe cha tukio jipya.
- `footer`: kwenye safu ya chini, baada ya ufunguo wa rangi.
- `event`: kinachoonyeshwa na tukio kwenye mionekano ya saa na `agenda`; `:let` ni tukio kama ulivyolitoa.
- `lane`: kichwa cha safu; `:let` ni safu kama ulivyoitoa.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
|---|---|
| `Tab` | Inapita kwenye vitufe, matukio na, kama kituo kimoja, siku au muda ulio wazi |
| `ArrowUp`, `ArrowDown` | Kwenye siku iliyo wazi, wiki nyuma au mbele; kwenye muda ulio wazi, uliotangulia au unaofuata |
| `ArrowLeft`, `ArrowRight` | Inakwenda siku iliyotangulia au inayofuata |
| `Home`, `End` | Inakwenda muda wa kwanza au wa mwisho wa siku, au siku ya wiki |
| `Enter`, `Space` | Inachagua tukio, siku au muda |
| `Shift + ArrowUp`, `Shift + ArrowDown` | Inahamisha tukio kwa hatua moja, kwenye mwezi kwa wiki; kwenye muda au siku iliyo wazi, inachukua inayofuata pia |
| `Shift + ArrowLeft`, `Shift + ArrowRight` | Inahamisha tukio kwa siku moja, au kwenda safu iliyotangulia au inayofuata; kwenye siku iliyo wazi, inachukua inayofuata pia |
| `Alt + Shift + ArrowUp`, `Alt + Shift + ArrowDown` | Inahamisha mwisho wa tukio kwa hatua moja, kwenye mwezi kwa wiki |
| `Alt + Shift + ArrowLeft`, `Alt + Shift + ArrowRight` | Inahamisha siku ya mwisho ya tukio la siku nzima |
| `Ctrl + Shift + ArrowUp`, `Ctrl + Shift + ArrowDown` | Inahamisha mwanzo wa tukio kwa hatua moja, kwenye mwezi kwa wiki |
| `Ctrl + Shift + ArrowLeft`, `Ctrl + Shift + ArrowRight` | Inahamisha siku ya kwanza ya tukio la siku nzima |
| `M`, `W`, `D`, `5`, `A`, `G` | Inaonyesha mwezi, wiki, siku, siku kadhaa, ajenda au safu |
| `Escape` | Inamaliza kuburuta, na tukio linarudi; inafunga menyu au kidokezo |
