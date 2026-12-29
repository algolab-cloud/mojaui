Kidokezo kifupi kinachotaja au kueleza kidhibiti, kinachoonekana kielekezi kikiwa juu yake au kitovu cha kibodi kikifika hapo.

Kimejengwa juu ya `ui-tooltip` ya UI SDK. Maumbo na madarasa ni ya shadcn/ui new-york v4: kiputo cha `bg-foreground` chenye mshale mdogo.

```heex
<.tooltip id="save-tip">
  <.tooltip_trigger>
    <button type="button">Hifadhi</button>
  </.tooltip_trigger>
  <.tooltip_content>Hifadhi mabadiliko yako</.tooltip_content>
</.tooltip>
```

`tooltip_trigger` inafunika kitufe au kiungo chako mwenyewe, kinachobaki kilivyo. Maudhui yapo ndani ya ukurasa tangu mwanzo, yakiwa yamefichwa, na `aria-describedby` ya kichochezi inayaelekeza, kwa hiyo msomaji wa skrini husikia kidokezo pamoja na kidhibiti. Kichochezi kisicho na jina lake chenyewe (kitufe chenye aikoni tu) kinapewa jina na kidokezo (`aria-labelledby`); weka `type="label"` ili kutaja kichochezi chenye `aria-label` pia, ili maneno yale yale yasisomwe mara mbili.

Kinaonekana pale kielekezi kinapokaa juu ya kichochezi (baada ya `delay`, milisekunde 0 kama mtoaji wa shadcn), na mara moja pale kitovu cha kibodi kinapofika. Kinaendelea kuonekana kielekezi kinapohama kutoka kwa kichochezi hadi kwenye kiputo, na `Escape` kinakificha bila kuhamisha kitovu (WCAG 1.4.13: kinaweza kufungwa, kinaweza kuelekezwa, kinadumu).

Kiambatanishi kina `phx-update="ignore"`, kwa hiyo sasisho la ukurasa halifuti alichoandika UI SDK. Seva ikibadilisha maandishi ya ndani, kitambulisho cha kiambatanishi kinabeba muhtasari mfupi wa maudhui, hivyo LiveView inapachika kijenzi upya na maandishi mapya. Kijenzi chenyewe kinabaki na `id={@id}`, kwa hiyo `MojaUI.JS.open("#save-tip")` na majaribio hutumia kitambulisho ulichoandika.

Kidokezo hakiwezi kupokea kitovu, na hakionyeshi chochote kwenye skrini ya kugusa (kugusa kunabonyeza kichochezi tu). Usiweke nakala pekee ya taarifa anayoihitaji mtumiaji wa kugusa ndani ya kidokezo: kinapokea maandishi matupu tu, bila viungo wala vitufe. Tumia popover kwa chochote kinachohitaji mwingiliano.

`variant="popover"` ni kiputo tulivu chenye rangi za menyu na mstari kukizunguka, kwa kidokezo kirefu zaidi. `size` ni `sm`, `default` au `lg`, inayokunja mistari kwenye 20rem. Ukiweka `arrow={false}` kiputo hakina mshale na hukaa karibu zaidi:

```heex
<.tooltip_content variant="popover" size="lg" arrow={false}>…</.tooltip_content>
```

## Sifa

### tooltip

- `id`: Kitambulisho cha kidokezo. Kijenzi kinabaki nacho; kiambatanishi kinaongeza muhtasari.
- `delay`: Milisekunde ambazo kielekezi kinakaa juu ya kichochezi kabla kidokezo hakijaonekana (chaguo-msingi la mtoaji wa shadcn ni 0). Kitovu cha kibodi kinakionyesha mara moja.
- `type`: `"label"` hufanya maudhui kuwa jina la kichochezi (`aria-labelledby`), `"description"` hufanya kuwa maelezo yake (`aria-describedby`). Ukiacha `nil`, UI SDK huamua: kichochezi kisicho na jina lake kinapewa jina, kingine kinaelezwa.
- `class`: Huunganishwa baada ya `inline-flex` kwenye kiambatanishi.
- `rest`: Huwekwa kwenye kiambatanishi.
- `inner_block`: `tooltip_trigger` na `tooltip_content`.

### tooltip_trigger

- `class`: Madarasa ya ziada.
- `rest`: Sifa nyingine zinazopelekwa kwenye kichochezi.
- `inner_block`: Kitufe au kiungo chako mwenyewe, kinachobaki kipengele hicho hicho.

### tooltip_content

- `side`: Mahali kiputo kinapofunguka. Kinahamia upande wa pili pasipo nafasi, na mshale unafuata.
- `variant`: `default`, au `popover`: rangi za menyu, na mstari kukizunguka.
- `size`: Nafasi na maandishi: `sm`, `default` au `lg`, ambayo ni ya sentensi.
- `arrow`: Mshale unaoelekeza kwenye kichochezi. Kawaida upo.
- `side_offset`: Pikseli kati ya ncha ya mshale na kichochezi, kama `sideOffset` ya shadcn.
- `align`: jinsi inavyojipanga kwenye ukingo huo: `start`, `center` (kawaida) au `end`.
- `align_offset`: huisogeza kando ya ukingo huo, kwa px.
- `class`: Madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: Sifa nyingine zinazopelekwa kwenye kiputo.
- `inner_block`: Maandishi matupu.

## Kibodi

Mtindo: Tooltip

| Kitufe | Kitendo |
| --- | --- |
| `Escape` | Hukificha kidokezo. Kitovu kinabaki kwenye kichochezi |
