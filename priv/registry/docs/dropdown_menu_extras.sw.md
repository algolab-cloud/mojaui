Vipengee vya kisanduku cha kuteua, vipengee vya redio na menyu ndogo kwa `dropdown_menu`.

Daraja C: menyu ya UI SDK (`import "moja_ui/menu_extras"`, inayopakia moduli ileile ya `menu` kama menyu ya vitendo na kuongeza vipande viwili vidogo). Mkakati: ignore, kwa sababu sehemu hizi ziko ndani ya kifuniko cha `dropdown_menu/1`. Ni vipengele tofauti ili `dropdown_menu.ex` abaki kama ulivyo. `dropdown_menu_shortcut/1` haijarudiwa hapa: tayari iko kwenye `MojaUI.Components.DropdownMenu`.

```heex
<.dropdown_menu id="view" {dropdown_menu_state(checked: %{"ruler" => @ruler})}>
  <.dropdown_menu_trigger>
    <.button variant="outline">Tazama</.button>
  </.dropdown_menu_trigger>
  <.dropdown_menu_content class="w-56">
    <.dropdown_menu_checkbox_item value="ruler" checked={@ruler} on_change="toggle">
      Onyesha rula
    </.dropdown_menu_checkbox_item>
    <.dropdown_menu_separator />
    <.dropdown_menu_radio_group name="theme" value="system" on_change="theme">
      <.dropdown_menu_radio_item value="light">Mwanga</.dropdown_menu_radio_item>
      <.dropdown_menu_radio_item value="dark">Giza</.dropdown_menu_radio_item>
      <.dropdown_menu_radio_item value="system">Mfumo</.dropdown_menu_radio_item>
    </.dropdown_menu_radio_group>
    <.dropdown_menu_sub>
      <.dropdown_menu_sub_trigger>Zaidi</.dropdown_menu_sub_trigger>
      <.dropdown_menu_sub_content>
        <.dropdown_menu_item>Kipengee</.dropdown_menu_item>
      </.dropdown_menu_sub_content>
    </.dropdown_menu_sub>
  </.dropdown_menu_content>
</.dropdown_menu>
```

## Seva inaona nini

`on_change` huchukua jina la tukio au `%JS{}`, kama kila mahali kwenye MojaUI, na `target` ni `phx-target` yake.

- Kipengee cha kisanduku cha kuteua hutuma `%{"id" => menu_id, "item" => value, "checked" => boolean}`.
- Kikundi cha redio hutuma `%{"id" => menu_id, "group" => name, "value" => value}`.

`id` ni kitambulisho cha `dropdown_menu/1` inayozunguka (au cha menyu ya muktadha au upau wa menyu). Menyu hubaki wazi baada ya chaguo lolote, kama kwenye shadcn/ui.

## Kuweka hali kutoka kwa seva

Ndani ya menyu hakubadiliki baada ya kupachikwa, kwa hiyo hali ya kuteuliwa ambayo seva inabadilisha baadaye husafiri kwenye kifuniko: weka `dropdown_menu_state/1` kwenye `dropdown_menu/1`. Kivinjari huiandika kwenye vipengee kama sifa, ambazo hazitoi tukio, kwa hiyo seva haipati mabadiliko yake yenyewe yakirudi. Bila hiyo, kipengee hubaki na alichochagua mtumiaji mara ya mwisho (`checked` na `value` ni hali ya kuanzia tu).

## Sifa

### dropdown_menu_state

- `checked`: Ramani ya `value` ya kipengee cha kisanduku cha kuteua hadi `true` au `false`.
- `values`: Ramani ya `name` ya kikundi cha redio hadi thamani iliyochaguliwa (`nil` haichagui chochote). Vipengee ambavyo ramani haviyataji vinabaki na hali yao.

### dropdown_menu_checkbox_item

- `value`: Jina la kipengee; hutumwa kama `"item"` na ndilo ufunguo katika `dropdown_menu_state/1`.
- `checked`: Hali ya kuanzia: kama kipengee kimeteuliwa.
- `on_change`: Jina la tukio au `%JS{}`; hupokea `%{"id" => id, "item" => value, "checked" => boolean}`.
- `target`: `phx-target` kwa `on_change`.
- `disabled`: Kipengee hakiwezi kuchaguliwa, lakini bado kinapatikana kwa kibodi.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye kipengee.

### dropdown_menu_radio_group

- `name`: Jina la kikundi; hutumwa kama `"group"` na ndilo ufunguo katika `dropdown_menu_state/1`.
- `value`: Hali ya kuanzia: thamani ya kipengee kilichochaguliwa.
- `on_change`: Jina la tukio au `%JS{}`; hupokea `%{"id" => id, "group" => name, "value" => value}`.
- `target`: `phx-target` kwa `on_change`.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye kikundi.

### dropdown_menu_radio_item

- `value`: Thamani ya kipengee; huhitajika.
- `disabled`: Kipengee hakiwezi kuchaguliwa, lakini bado kinapatikana kwa kibodi.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye kipengee.

### dropdown_menu_sub

- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.

### dropdown_menu_sub_trigger

- `inset`: Husogeza maandishi ndani, ili yajipange na vipengee vyenye aikoni.
- `disabled`: Menyu ndogo haifunguki, lakini kipengee bado kinapatikana kwa kibodi.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.

### dropdown_menu_sub_content

- `side_offset`: Nafasi kati ya kipengee na menyu ndogo, kwa px. Chaguo-msingi ni 0.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.

## Kibodi

Mtindo: Menu Button

| Kitufe | Kitendo |
| --- | --- |
| `ArrowDown`, `ArrowUp` | Huhama kati ya vipengee, na kurudi mwanzo ukifika mwisho |
| `Home`, `End` | Huenda kwenye kipengee cha kwanza au cha mwisho |
| `Enter`, `Space` | Kwenye kipengee cha kisanduku cha kuteua au cha redio: hukiteua au kukichagua na kuiacha menyu wazi |
| `ArrowRight` | Kwenye kipengee cha menyu ndogo: hufungua menyu ndogo na kuweka kitovu kwenye kipengee chake cha kwanza (`ArrowLeft` kwenye maandishi ya kulia-kwenda-kushoto) |
| `ArrowLeft` | Ndani ya menyu ndogo: huifunga na kurudi kwenye kipengee chake (`ArrowRight` kwenye maandishi ya kulia-kwenda-kushoto) |
| `Escape` | Hufunga menyu ndogo, au menyu kutoka ngazi ya juu, na kurudisha kitovu |
| `A`–`Z`, `a`–`z` | Utafutaji kwa kuandika: huenda kwenye kipengee kinachofuata ambacho jina lake linaanza na herufi ulizoandika |
