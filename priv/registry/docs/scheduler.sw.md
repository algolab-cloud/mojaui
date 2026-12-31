Ubao wa kupangia: watu, vyumba au magari kwenye safu na muda kwa upana, unaochorwa na seva.

```heex
<.scheduler id="crew" label="Timu" resources={@people} events={@jobs} date={@date} view={@view}
  on_navigate="show" on_move="move" />
```

```elixir
def handle_event("show", %{"date" => date, "view" => view}, socket),
  do: {:noreply, assign(socket, date: date, view: view)}

def handle_event("move", params, socket),
  do: {:noreply, update(socket, :jobs, &move(&1, params))}
```

Kwa shajara ya mtu mmoja tumia `event_calendar`, na kwa kazi zinazosubiriana `gantt`.

## Safu

`resources` ni orodha ya ramani: `value` ya pekee na `label`; `note`, mstari wa pili; `group`, safu za kundi moja ziko pamoja chini ya jina lake, linalozikunja; `avatar` (`true` kwa herufi za kwanza, au anwani ya picha) au `icon`; `hours`, saa za kazi kama `{8, 17}`, na `days`, siku za wiki kama `1..5`; `off`, orodha ya ramani zenye `start`, `end` na `label`, kama likizo; na `capacity`, nafasi ngapi zinatosha kwa wakati mmoja. Kawaida ni 1. Muda uliofungwa una mistari ya mshazari.

## Nafasi

`events` ni orodha ya ramani: `value` ya pekee, `label` na `resource`, yaani `value` ya safu yake; `start` na `end` (`NaiveDateTime`, `DateTime` au maandishi ya ISO; `Date` mbili ni siku nzima; bila `end` ni saa moja); `category` au `tone`; `note`, `icon` na `badge`; na `disabled`, isiyohamishika.

Isiyo na `start` inasubiri kupangwa. Iko kwenye orodha kando ya ubao, ina urefu wa `minutes`, na inaburutwa kwenda kwenye safu, au kurudi. `waiting` inasema orodha hiyo inaonekana lini.

Nafasi za safu moja zinazogongana ziko moja chini ya nyingine. Zikizidi `capacity` zina alama ya onyo.

## Mionekano

`day` inaonyesha saa kutoka `first_hour` hadi `last_hour`, `week` siku saba, `weeks` kumi na nne na `month` mwezi. `views` inasema mtu anaweza kuchagua ipi. `on_navigate` inatumwa na `date` na `view`; bila hiyo vitufe hivyo havipo. `period/3` inasema siku za kupakia.

## Kupanga

Kwa `on_move` nafasi inaburutwa kwenda muda au safu nyingine, na ncha zake zinairefusha au kuifupisha: kwa dakika za `step` kwenye siku, kwa nusu saa kwenye wiki, na kwa siku nzima kwenye mionekano mirefu. Tukio lina `item`, `resource`, `start`, `end` na `all_day`, au `waiting` ikirudi kwenye orodha, na `move/2` inaliandika kwenye orodha yako. Seva isipoihamisha, inarudi. Badiliko la seva katikati ya kuburuta halilikatishi.

`refuse={~w(overlap off)}` inasema wakati wa kuburuta kwamba safu imechukuliwa, au haipo. Kivinjari kinajua kilicho kwenye skrini tu, kwa hiyo uliza `free?/3` kwenye seva pia.

`on_slot_select` inatumwa na `resource`, `start` na `end` kwa muda ulio wazi unaobonyezwa au kuchorwa. `on_select` inatumwa na `item`, na `on_resource_select` na `resource`.

`load` inaonyesha chini ya kila jina kiasi cha muda wake kilichowekewa nafasi.

## Sifa

- `id`: kitambulisho cha ubao.
- `label`: jina la ubao kwa kisoma skrini.
- `resources`: safu.
- `events`: nafasi.
- `date`: siku yoyote ya kipindi kinachoonyeshwa. Kawaida ni leo.
- `view`: `day`, `week`, `weeks` au `month`.
- `views`: mionekano ambayo mtu anaweza kuchagua. Mmoja unaficha chaguo.
- `now`: saa ya sasa kwenye ukanda wa saa wa mtu. Kawaida ni saa ya seva.
- `now_line`: mstari wa saa ya sasa.
- `categories`: ramani zenye `value`, `label` na `tone`.
- `legend`: makundi na rangi zake chini ya ubao.
- `first_hour`, `last_hour`: saa zinazoonyeshwa. 24 ni usiku wa manane.
- `step`: nafasi inasogea kwa dakika ngapi kwenye siku.
- `slot_minutes`: urefu wa muda ulio wazi unaobonyezwa.
- `weekends`: kama Jumamosi na Jumapili zinaonyeshwa.
- `week_starts_on`: 0 ni Jumapili. Kawaida ni Jumapili kwa Kiingereza na Jumatatu kwingine.
- `time_format`: `24` au `12`.
- `size`: urefu wa nafasi: `sm`, `default` au `lg`.
- `variant`: `soft`, `outline` au `edge`.
- `name_width`: upana wa safu wima ya majina.
- `name_label`: kichwa juu ya majina.
- `column_width`: upana mdogo kabisa wa saa au siku, kwa pikseli.
- `load`: inaonyesha kila safu imejaa kiasi gani.
- `conflicts`: inaweka alama kwenye nafasi zisizotoshana.
- `waiting`: orodha ya zisizopangwa: `auto`, `always` au `none`.
- `waiting_label`: kichwa cha orodha hiyo.
- `movable`: kwa `on_move`: nafasi zinahamishwa.
- `resizable`: kwa `on_move`: nafasi zinarefushwa au kufupishwa.
- `refuse`: kisichowezekana kwa kuburuta: `overlap`, na `off`, nje ya saa za safu.
- `on_navigate`: jina la tukio au `%JS{}`; inapokea `date` na `view`.
- `on_select`: jina la tukio au `%JS{}`; inapokea `item`.
- `on_slot_select`: jina la tukio au `%JS{}`; inapokea `resource`, `start` na `end`.
- `on_resource_select`: jina la tukio au `%JS{}`; inapokea `resource`.
- `on_move`: jina la tukio au `%JS{}`; inapokea `item`, `resource`, `start`, `end` na `all_day`, au `item` na `waiting`.
- `target`: `phx-target` ya matukio.
- `loading`: nafasi ziko njiani: zimefifia.
- `class`: `max-h-96` inafanya safu zisogee chini ya kichwa.
- `rest`: sifa nyingine zinazopelekwa kwenye ubao.
- `resource`: jina la safu badala ya `label` yake; `:let` ni ramani uliyoitoa.
- `event`: kilichomo kwenye nafasi; `:let` ni ramani uliyoitoa.
- `actions`: mwisho wa upau, kama kitufe cha nafasi mpya.
- `empty`: mahali pa safu kukiwa hakuna.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
|---|---|
| `Tab` | Inapita kwenye upau, majina, nafasi, muda ulio wazi na orodha. Nafasi ni kituo kimoja, na muda ulio wazi pia |
| `ArrowLeft`, `ArrowRight` | Inakwenda nafasi iliyotangulia au inayofuata kwenye safu; kwenye muda ulio wazi, hatua moja nyuma au mbele |
| `ArrowUp`, `ArrowDown` | Inakwenda safu ya juu au ya chini |
| `Home`, `End` | Inakwenda nafasi ya kwanza au ya mwisho ya safu; kwenye muda ulio wazi, muda wa kwanza au wa mwisho |
| `Enter`, `Space` | Inachagua nafasi au muda ulio wazi |
| `Shift + ArrowLeft`, `Shift + ArrowRight` | Inahamisha nafasi kwa hatua moja; kwenye muda ulio wazi, inaurefusha au kuufupisha |
| `Shift + ArrowUp`, `Shift + ArrowDown` | Inahamisha nafasi kwenda safu ya juu au ya chini |
| `Alt + Shift + ArrowLeft`, `Alt + Shift + ArrowRight` | Inahamisha mwisho wa nafasi kwa hatua moja |
| `Shift + Delete` | Inarudisha nafasi kwenye orodha |
| `Shift + ArrowDown` kwenye orodha | Inapanga nafasi kwenye safu ya kwanza yenye nafasi |
| `Escape` | Inamaliza kuburuta, na nafasi inarudi |
