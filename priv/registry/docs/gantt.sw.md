Mpango kwenye mstari wa muda: kazi pamoja na sehemu zake, maendeleo yake na ipi inasubiri ipi.

```heex
<.gantt id="plan" label="Kuhamisha ofisi" tasks={@tasks} />
```

Seva hupata kila kitu kutoka kwenye orodha ya kazi: muda unaoonekana, pau, muhtasari na mistari kati ya kazi. Hook iliyo ndani ya kijenzi (`phx-hook=".Gantt"`) hufungua na kufunga matawi, husogeza ukurasa pembeni, na husogeza pau mtu anapoishika.

## Kazi

`tasks` ni orodha ya ramani (funguo za atomu au maneno):

- `id` (ya kipekee) na `label`;
- `start` na `end`: `Date` au neno la ISO. `end` ni siku ya mwisho, kwa hiyo kazi ya siku moja ina tarehe ileile mara mbili;
- `progress`: 0 hadi 100;
- `children`: sehemu za kazi. Pau yake basi ni muhtasari: kutoka mwanzo wa kwanza hadi mwisho wa mwisho;
- `milestone: true`: hatua muhimu, huchorwa kama almasi kwenye `start`;
- `after`: `id` za kazi ambazo lazima ziishe kabla hii haijaanza;
- `planned`: `{mwanzo, mwisho}` ilivyopangwa mara ya kwanza, huchorwa ukiwa na `baseline`;
- `tone`: `chart-1` hadi `chart-5`, `primary`, `success`, `destructive` au `muted`;
- `tentative: true`: bado haina uhakika, huchorwa kwa michirizi na mstari uliokatika;
- `locked: true`: haiwezi kubadilishwa kwa mkono;
- `bars`: pau kadhaa kwenye mstari mmoja, kama kazi za mtu mmoja. Zinazogongana hupata njia zao wenyewe.

Kazi isiyo na tarehe ni mstari usio na pau.

## Mstari wa muda

`scale` ni `day`, `week`, `month` au `quarter`. Muda unaoonekana hutokana na kazi; weka `from` na `to` kuuchagua. Siku za mapumziko (`days_off` na `holidays`) hutiwa kivuli kwa siku na wiki. Tarehe huandikwa kwa lugha ya ukurasa.

## Upau

Upau ni uleule wa `event_calendar`: kitufe cha kwenda leo, kipimo kama menyu, mishale miwili ya kwenda skrini moja ya muda mbele au nyuma, na miezi inayoonekana. Menyu iko ukiwa na `on_scale_change`, inayopata `%{"value" => scale}`. Nafasi `:actions` iko mwishoni. `controls={false}` huacha yote isipokuwa nafasi hiyo. `show/2` huenda kwenye tarehe au kazi kutoka kwenye kitufe chako.

## Kinachohitaji kuangaliwa

Kazi inayoanza kabla ile inayoisubiri haijaisha hupata alama ya onyo, na mstari kati yao huwa mwekundu na uliokatika. Vivyo hivyo kazi inayochelewa kuliko ilivyopangwa, au iliyopaswa kuisha kabla ya leo. Maneno yako kwenye kidokezo na husomwa. `marks={false}` huizima.

## Kwenye ukurasa mwembamba

Chini ya 32rem chati huwa orodha yenye tarehe kwa maneno. `narrow="timeline"` hubakiza mstari wa muda, pamoja na safu ndogo ya majina; ichague pau zinapobadilishwa kwa mkono.

## Kubadilisha kwa mkono

Ukiwa na `on_change` pau inaweza kusogezwa, kuvutwa ncha zote mbili, na maendeleo yake kuwekwa; `editable` husema ni yapi kati ya haya. Hatua ni siku, au wiki kwa vipimo viwili vikubwa (`snap`). Kwenye skrini ya kugusa pau hushikwa baada ya kubonyeza kidogo, ili ukurasa uendelee kusogea.

Kuachia hutuma tukio moja. Pau hubaki ilipowekwa hadi seva ijibu, kisha huonyesha seva inachosema. Kwa hiyo badiliko hukataliwa kwa kutofanya chochote.

```elixir
def handle_event("change", params, socket),
  do: {:noreply, update(socket, :tasks, &MojaUI.Components.Gantt.put_change(&1, params))}
```

`params` ina `id`, `value` (kazi), `change` (`move`, `start`, `end` au `progress`), `start`, `end` na `progress`. Hutoka kwenye kivinjari: hakikisha mtu ana ruhusa. Badiliko la seva katikati ya kusogeza halikatishi.

## Nafasi

`:name`, `:bar` na `:tooltip_content` hupata ramani yenye `task` (ramani yako), `start`, `end`, `progress`, `summary`, `milestone` na `notes` (kinachohitaji kuangaliwa, kwa maneno). `:col` huongeza safu kando ya majina.

## Sifa

- `id`: `id` za mistari na pau hutokana nayo.
- `label`: jina la chati kwa kisoma skrini. Inahitajika isipokuwa `aria-labelledby` imetolewa.
- `tasks`: kazi na sehemu zake.
- `scale`: `day`, `week`, `month` au `quarter`.
- `from`: siku ya kwanza inayoonekana. Hutokana na kazi ikiachwa.
- `to`: siku ya mwisho inayoonekana. Hutokana na kazi ikiachwa.
- `today`: siku ya mstari wa leo: tarehe, `nil` kwa siku ya seva (UTC), `false` bila mstari.
- `scroll_to`: kinachoonekana kwanza: `today`, `start` au tarehe.
- `days_off`: siku za wiki zenye kivuli, 1 ni Jumatatu hadi 7 Jumapili. `[]` kwa kutokuwa nazo.
- `holidays`: siku nyingine zenye kivuli, kama tarehe.
- `week_starts_on`: siku ya kwanza ya wiki, 0 ni Jumapili.
- `day_width`: upana wa siku kwa pikseli, badala ya ule wa kipimo.
- `size`: kimo cha mistari: `sm`, `default` au `lg`.
- `variant`: `soft`: pau nyepesi yenye mstari kuizunguka. `solid`: rangi kamili, jina likiwa kando.
- `bar_label`: mahali pa jina: `auto`, `inside`, `beside` au `none`.
- `baseline`: huchora kilichopangwa kama mstari mwembamba chini ya kila pau.
- `links`: huchora mistari kati ya kazi.
- `marks`: huweka alama kwenye kazi zilizochelewa au zinazoanza mapema mno.
- `tooltip`: huonyesha tarehe na zaidi pau inapoelekezwa.
- `narrow`: chini ya 32rem: `list` au `timeline`.
- `name_label`: kichwa cha safu ya majina. Kawaida ni "Kazi".
- `name_width`: upana wa safu ya majina.
- `open`: `id` za kazi zilizofunguliwa, seva inapozitunza. Ikiachwa, zote huwa wazi mwanzoni.
- `on_open_change`: jina la tukio au `%JS{}`; hupata `%{"id" => id, "open" => ids}`.
- `value`: `id` ya kazi iliyochaguliwa.
- `on_select`: jina la tukio au `%JS{}` la kubofya au `Enter` kwenye kazi.
- `on_change`: jina la tukio au `%JS{}`. Huruhusu watu kubadilisha pau.
- `editable`: kinachoweza kubadilishwa: `move`, `resize` na `progress`.
- `snap`: hatua moja ni siku ngapi. Kawaida 1, na 7 kwa `month` na `quarter`.
- `controls`: huonyesha upau juu ya chati.
- `scales`: vipimo ambavyo menyu hutoa.
- `shortcuts`: kama kitufe cha kibodi huchagua kipimo ukiwa ndani ya chati.
- `on_scale_change`: jina la tukio au `%JS{}`; huonyesha menyu ya vipimo.
- `target`: `phx-target` ya matukio.
- `loading`: kazi ziko njiani: mistari ya kushikilia nafasi.
- `class`: madarasa ya ziada kwenye fremu. `max-h-96` hufanya mistari isogee chini ya kichwa.
- `rest`: sifa nyingine kwenye kifuniko.
- `name`: jina la kazi, badala ya `label`.
- `bar`: kilicho kwenye pau, badala ya `label`.
- `tooltip_content`: kidokezo cha pau.
- `actions`: mwisho wa upau, kama kitufe cha kazi mpya.
- `empty`: huonyeshwa pasipo kazi.
- `col`: safu kando ya majina, yenye `label`, `width` na `class`.

## Kibodi

Mtindo: Treegrid

| Kitufe | Kitendo |
| --- | --- |
| `ArrowDown`, `ArrowUp` | Husogea kwenye kazi inayofuata au iliyotangulia |
| `ArrowRight` | Hufungua kazi yenye sehemu, au huingia kwenye sehemu yake ya kwanza (kushoto kwa maandishi ya kulia kwenda kushoto) |
| `ArrowLeft` | Hufunga kazi yenye sehemu, au hurudi kwenye kazi inayoimiliki (kulia kwa maandishi ya kulia kwenda kushoto) |
| `Home`, `End` | Husogea kwenye kazi ya kwanza au ya mwisho |
| `Enter` | Kwenye kazi, huleta pau yake ionekane na huichagua |
| `Tab` | Kutoka kwenye kazi hadi pau yake, inapoweza kubadilishwa |
| `Space`, `Enter` | Kwenye pau, huishika; tena, huiweka chini |
| `ArrowLeft`, `ArrowRight` | Husogeza pau iliyoshikwa; pamoja na `Shift` mwisho wake, pamoja na `Alt` mwanzo wake |
| `ArrowUp`, `ArrowDown` | Hubadilisha maendeleo ya pau iliyoshikwa |
| `Escape` | Huirudisha pau iliyoshikwa, huficha kidokezo au hufunga menyu |
| `D`, `W`, `M`, `Q` | Huonyesha siku, wiki, miezi au robo mwaka |
