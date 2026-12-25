Kitufe kinachofungua orodha ya machaguo ili uchague moja.

Daraja C. Mkakati: ignore. Tabia yake (kufungua, kibodi, kutafuta kwa kuandika, kukaa juu ya ukurasa, thamani inayotumwa na fomu) inatoka kwa `ui-select` ya UI SDK; muundo na madarasa ni ya `select` ya shadcn/ui.

Muunganisho ukikatika na kurudi, `select` hutuma thamani yake tena. Urejeshaji wa fomu wa LiveView hutangulia na hauwezi kuisoma, kwa hiyo fomu isiyo na aina nyingine ya uga hutuma `phx-change` bila jina la fomu: weka `phx-auto-recover="ignore"` kwenye fomu kama hiyo.

Toa machaguo kama data au kama sehemu:

```heex
<.select id="fruit" name="fruit" label="Tunda"
  options={[{"Tufaha", "apple"}, {"Ndizi", "banana"}]} />

<.select id="food" name="food" label="Chakula">
  <.select_group>
    <.select_label>Matunda</.select_label>
    <.select_item value="apple">Tufaha</.select_item>
  </.select_group>
  <.select_separator />
  <.select_item value="carrot">Karoti</.select_item>
</.select>
```

`options` hupokea kile ambacho `Phoenix.HTML.Form.options_for_select/2` hupokea: jozi `{label, value}`, orodha ya keyword, maandishi au atomu peke yake, orodha za keyword au ramani zenye `:key`, `:value` na `:disabled`, na makundi yaliyoandikwa `{"Kundi", [machaguo]}`. Thamani hulinganishwa kama maandishi. Chaguo lenye thamani `""` (`{"Zote", ""}`) ni chaguo kama mengine: jina lake huonyeshwa wakati thamani ni `nil` au `""`, na fomu hutuma `""`. Bila chaguo kama hilo, `select` isiyo na thamani huonyesha kishikilia nafasi na fomu haitumi jina lake.

Ndani ya fomu, tumia `field={@form[:fruit]}`: jina, thamani na makosa hutoka hapo. Kidhibiti hiki ni kipengele kinachoshiriki katika fomu, kwa hiyo `phx-change` na kutuma fomu hupokea thamani yake bila hook. Ukiweka `on_change`, seva pia hupokea `%{"id" => id, "value" => value}` (`value` ni `nil` uchaguzi ukifutwa).

Seva ndiyo inayomiliki thamani. `value` mpya hufika kwenye ukurasa ulio wazi kupitia `data-moja-value` na hairudishwi kwa seva. Sehemu ya ndani huchorwa mara moja kisha huachiwa UI SDK (`phx-update="ignore"`): `options`, maandishi ya kishikilia nafasi au `label` ikibadilika, kitambulisho cha kifuniko hubadilika pamoja nayo na kidhibiti huchorwa upya. Makosa na maelezo hufika kwenye kitufe kupitia `data-moja-invalid` na `data-moja-describedby`, kwa hiyo ukaguzi wa fomu hauondoi kitovu. Vipengee vilivyoandikwa kama sehemu ndani ya kizuizi cha ndani havifanyi hivyo; badilisha `id` ya kidhibiti ili kuonyesha vipya.

`form/3` ya `Phoenix.LiveViewTest` haikioni kidhibiti hiki, kwa sababu ni kipengele maalum (custom element). Tuma thamani yake kwa `MojaUI.Test.change_value/4`:

```elixir
change_value(view, "#order-form", "order[fruit]", "apple")
```

## Sifa

### select

- `id`: Kitambulisho cha kipengele cha select. `<label for>` yenye kitambulisho hiki huipa jina. Kitambulisho cha kifuniko hutokana nacho.
- `field`: Sehemu ya fomu (`@form[:fruit]`): hutoa jina, thamani na makosa.
- `name`: Jina ambalo thamani hutumwa nalo.
- `value`: Thamani iliyochaguliwa. Maandishi au atomu; `nil` kama hakuna.
- `options`: Machaguo, kama `Phoenix.HTML.Form.options_for_select/2` inavyoyapokea.
- `placeholder`: Huonyeshwa wakati hakuna kilichochaguliwa. Chaguo-msingi ni "Chagua chaguo" kwa lugha ya ukurasa.
- `label`: Jina linalosomwa na visoma skrini, halionyeshwi. Liache ikiwa `<label for>` inayoonekana tayari inaipa jina.
- `size`: `default` (urefu wa 36 px) au `sm` (32 px).
- `side`: ukingo ambapo orodha hufunguka: `top`, `right`, `bottom` (kawaida) au `left`. Hugeuka upande wa pili nafasi ikikosekana.
- `align`: jinsi inavyojipanga kwenye ukingo huo: `start` (kawaida), `center` au `end`.
- `disabled`: Huzima kidhibiti: hakipati kitovu wala hakibadiliki, na thamani yake haitumwi.
- `required`: Fomu haitumwi mpaka kitu kichaguliwe.
- `aria-describedby`: Vitambulisho vya maandishi yanayokieleza kidhibiti (`<.field>` huvitoa).
- `aria-invalid`: `"true"` wakati kosa linaonyeshwa (`<.field>` huitoa).
- `on_change`: Jina la tukio au `%JS{}`; hupokea `%{"id" => id, "value" => value}`.
- `target`: `phx-target` kwa `on_change`.
- `class`: Huunganishwa na madarasa ya kitufe cha kufungua.
- `content_class`: Huunganishwa na madarasa ya orodha.
- `rest`: Sifa nyingine, huwekwa kwenye kifuniko.
- `inner_block`: Sehemu (`select_item`, `select_group`, `select_label`, `select_separator`), baada ya `options`.

### select_item

- `value`: Thamani ya kidhibiti inakuwa hii. Hulinganishwa kama maandishi.
- `label`: Maandishi ya kitufe na ya kutafuta kwa kuandika, pale maudhui si maandishi matupu.
- `disabled`: Chaguo hili haliwezi kuchaguliwa; kibodi na kipanya hukiruka.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye `ui-select-item`.
- `inner_block`: Maandishi ya chaguo.

### select_group

- `class`: Madarasa ya ziada.
- `rest`: Sifa nyingine, huwekwa kwenye `ui-select-group`.
- `inner_block`: `select_label` na machaguo ya kundi.

### select_label

- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye `ui-select-group-label`.
- `inner_block`: Jina la kundi.

### select_separator

- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye `ui-select-separator`.

## Kibodi

Mtindo: Select-Only Combobox

| Kitufe | Kitendo |
| --- | --- |
| `Space`, `Enter` | Kwenye kitufe: hufungua orodha na kuweka kitovu kwenye chaguo lililochaguliwa, au la kwanza. Ndani ya orodha: huchagua chaguo lenye kitovu, hufunga orodha na kurudisha kitovu kwenye kitufe |
| `ArrowDown`, `ArrowUp` | Kwenye kitufe: hufungua orodha. Ndani ya orodha: huenda kwenye chaguo linalofuata au lililotangulia, ikiruka yaliyozimwa |
| `Home`, `End` | Ndani ya orodha: huenda kwenye chaguo la kwanza au la mwisho |
| Herufi | Kutafuta kwa kuandika: huenda kwenye chaguo linalofuata linaloanza na maandishi uliyoandika. Kitufe kikiwa kimefungwa, hulichagua |
| `Escape` | Hufunga orodha bila kuchagua na kurudisha kitovu kwenye kitufe |
| `Tab` | Hufunga orodha bila kuchagua na kupeleka kitovu mbele |
