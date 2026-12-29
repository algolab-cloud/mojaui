Safu ya vichwa vinavyofungua na kufunga sehemu za maudhui.

Maandishi ya HTML tu, hakuna JavaScript. Kila kipengee ni `<details>` ya kawaida, kwa hiyo kivinjari chenyewe hufungua, hufunga na (katika hali ya `single`) huacha kipengee kimoja tu wazi kupitia sifa ya `name` inayoshirikiwa na kikundi.

```heex
<.accordion :let={a} id="faq" value="shipping">
  <.accordion_item {a} value="shipping">
    <.accordion_trigger>Usafirishaji ni bure?</.accordion_trigger>
    <.accordion_content>Oda za zaidi ya USD 50 husafirishwa bure.</.accordion_content>
  </.accordion_item>
  <.accordion_item {a} value="returns">
    <.accordion_trigger>Naweza kurudisha bidhaa?</.accordion_trigger>
    <.accordion_content>Ndani ya siku 30.</.accordion_content>
  </.accordion_item>
</.accordion>
```

`type="multiple"` huondoa `name` inayoshirikiwa, kwa hiyo vipengee vyovyote vinaweza kuwa wazi. `value` ni kipengee (au orodha ya vipengee kwa `multiple`) ambacho seva inakifungua. Vijenzi vya kazi havishiriki muktadha, kwa hiyo `accordion/1` hupitisha jina la kikundi na thamani zilizo wazi kwa vipengee vyake kupitia `:let`: zieneze kwa `{a}` kwenye kila kipengee.

## Hali ya wazi inabaki seva ikisasisha

Hali ya wazi ya `<details>` ni ya kivinjari, na usasishaji wa DOM wa LiveView ungefunga kipengee ambacho seva haikukionyesha kikiwa wazi. Kwa hiyo kila kipengee kina `phx-mounted={JS.ignore_attributes("open")}`, ambayo huifanya LiveView iruke sifa ya `open` ya kipengele hicho katika masasisho yanayofuata. Kihesabu kinachosasishwa ndani ya kipengee kilicho wazi (mfano wa `tick`) hakikifungi kipengee.

Seva bado huamua vipengee vilivyo wazi. Vitambulisho vya DOM vya vipengee na `name` ya kikundi hubeba tokeni fupi inayotokana na `value` (`faq-shipping-1x2y`, name `faq-1x2y`), kwa hiyo `value` inapobadilika, LiveView hubadilisha vipengee, navyo hupachikwa wazi au vimefungwa kama seva inavyosema. Vipengee vipya vina jina jipya la kikundi kwa sababu kivinjari hufunga `<details>` wazi inayoingizwa karibu na nyingine wazi ya kikundi kilekile. `value` isipobadilika, hakuna kinachobadilishwa na vipengee huhifadhi kile ambacho mtu alivifanyia.

Kivinjari kisicho na `<details name>` (Firefox kabla ya 130) hufungua vipengee kwa kujitegemea katika hali ya `single`.

## Sifa

### accordion

- `id`: Hutangulia vitambulisho vya vipengee na, pamoja na tokeni, hutaja kikundi (`name` ya kila `<details>`).
- `type`: `single` huacha kipengee kimoja wazi kwa wakati mmoja; `multiple` huruhusu vingi.
- `value`: Kipengee ambacho seva inakifungua (maandishi au atomi), au orodha yake kwa `multiple`. Mabadiliko hubadilisha vipengee ambavyo hali yake ilibadilika.
- `variant`: `line` (mstari kati ya vipengele) au `separate` (kila kimoja kisanduku chake).
- `icon` kwenye `accordion_trigger`: `chevron`, `plus` au `none`.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye kipengele cha mzizi.
- `inner_block`: Vipengee. `:let` hutoa `%{name:, group:, open_values:}`: viweke kwa `{a}` kwenye kila kipengee.

### accordion_item

- `value`: Ufunguo wa kipengee, unaolinganishwa na `value` ya accordion.
- `open`: Hupita hali ya wazi inayotoka kwenye `open_values`. Iache `nil` ndani ya accordion.
- `name`: Kikundi cha `<details name>`, kutoka `:let` ya accordion.
- `group`: Kitambulisho cha accordion na tokeni, kutoka `:let` ya accordion.
- `open_values`: Thamani ambazo seva inazifungua, kutoka `:let` ya accordion.
- `id`: Kwa kawaida ni kitambulisho cha accordion, tokeni na `value`. Weka yako nje ya accordion tu.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye `<details>`.
- `inner_block`: `accordion_trigger` na `accordion_content`.

### accordion_trigger

- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye `<summary>`.
- `inner_block`: Maandishi ya kichwa. `chevron-down` ya Lucide inafuata.

### accordion_content

- `class`: Madarasa ya ziada, yanaunganishwa kwenye kipengele cha ndani chenye nafasi.
- `rest`: Sifa nyingine.
- `inner_block`: Maudhui ya sehemu.

## Kibodi

Mtindo: Accordion

| Kitufe | Kitendo |
| --- | --- |
| `Tab`, `Shift+Tab` | Huhamisha kitovu hadi kichwa kinachofuata au kilichotangulia |
| `Enter`, `Space` | Hufungua au hufunga kipengee chenye kitovu (katika hali ya `single`, hufunga kilicho wazi) |
