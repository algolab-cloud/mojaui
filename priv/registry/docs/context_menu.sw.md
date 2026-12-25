Menyu inayofunguka mahali kilipo kielekezi, kwa kubofya kulia au kubonyeza kwa muda mrefu.

Daraja C: menyu ya UI SDK pamoja na kifyatuo chake cha muktadha (`import "moja_ui/context_menu"`, inayopakia moduli ileile ya `menu` kama menyu ya vitendo). Mkakati: ignore. Ndani ya menyu hakubadiliki baada ya kupachikwa: ili kubadilisha vipengee vyake kutoka kwa seva, tumia `remount_on` (tazama `context_menu/1`).

```heex
<.context_menu id="page">
  <.context_menu_trigger class="flex h-36 w-72 items-center justify-center rounded-md border border-dashed text-sm">
    Bofya kulia hapa
  </.context_menu_trigger>
  <.context_menu_content class="w-52">
    <.context_menu_item on_select="back">Rudi nyuma</.context_menu_item>
    <.context_menu_item disabled>Songa mbele</.context_menu_item>
    <.context_menu_separator />
    <.context_menu_checkbox_item value="bookmarks" checked on_change="toggle">
      Onyesha alamisho
    </.context_menu_checkbox_item>
  </.context_menu_content>
</.context_menu>
```

Kifyatuo ni eneo lenye kituo cha Tab (`tabindex="0"`), kwa hiyo mtumiaji wa kibodi anaweza kulifikia na kufungua menyu bila kipanya. Menyu hufunguka mahali kilipo kielekezi, au kwenye eneo lenyewe ikifunguliwa kwa kibodi. Weka `disabled` kwenye kifyatuo ili menyu ya kivinjari ibaki.

Kipengee huendesha `on_select` (jina la tukio au `%JS{}`) kupitia `phx-click`, na `value` hutumwa kama `phx-value-value`. Vipengee vya kisanduku cha kuteua, vikundi vya redio na menyu ndogo hutuma kile `MojaUI.Components.DropdownMenuExtras` inachoeleza, pamoja na `id` ya menyu ya muktadha. Hali ya kuteuliwa ambayo seva inabadilisha baadaye husafiri kwenye kifuniko: weka `context_menu_state/1` kwenye `context_menu/1`.

## Sifa

### context_menu

- `id`: Kitambulisho cha kifuniko. Kipengele cha UI SDK ni `"#{id}-menu"`.
- `on_open_change`: Jina la tukio au `%JS{}`; hupokea `%{"id" => id, "open" => boolean}`.
- `target`: `phx-target` kwa `on_open_change`.
- `remount_on`: Thamani yoyote inayobadilika vipengee vinapobadilika kwenye seva. Thamani mpya hupa kifuniko kitambulisho kipya (`"#{id}-" <> hash`), kwa hiyo LiveView huipachika menyu upya ikiwa na vipengee vipya. Iache `nil` kwa menyu ambayo vipengee vyake havibadiliki.
- `class`: Madarasa ya ziada ya kifuniko, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye kifuniko.

### context_menu_state

- `checked`: Ramani ya `value` ya kipengee cha kisanduku cha kuteua hadi `true` au `false`.
- `values`: Ramani ya `name` ya kikundi cha redio hadi thamani iliyochaguliwa (`nil` haichagui chochote).

### context_menu_trigger

- `disabled`: Huacha menyu ya kivinjari mahali pake kwa eneo hili.
- `tabindex`: Kituo cha Tab cha eneo, kinachomwezesha mtumiaji wa kibodi kufungua menyu. Chaguo-msingi ni `"0"`.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye `ui-menu-context-trigger`.

### context_menu_content

- `side_offset`: Nafasi kati ya kielekezi na menyu, kwa px. Chaguo-msingi ni 0.
- `side`: upande wa kielekezi ambapo menyu hufunguka: `top`, `right`, `bottom` (kawaida) au `left`.
- `align`: jinsi inavyojipanga na kielekezi: `start` (kawaida), `center` au `end`.
- `align_offset`: huisogeza kando ya ukingo huo, kwa px.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye `ui-menu-content`.

### context_menu_item

- `on_select`: Jina la tukio au `%JS{}`, hutumwa kupitia `phx-click`; hupokea `%{"value" => value}`.
- `value`: Hutumwa pamoja na `on_select` kama `phx-value-value`.
- `target`: `phx-target` kwa `on_select`.
- `variant`: `default`, au `destructive` kwa kitendo cha kufuta.
- `disabled`: Kipengee hakiwezi kuchaguliwa, lakini bado kinapatikana kwa kibodi.
- `inset`: Husogeza maandishi ndani, ili yajipange na vipengee vyenye aikoni.
- `navigate`: Kiungo cha LiveView, kama kwenye `Phoenix.Component.link/1`.
- `patch`: Kiungo cha LiveView kinachobaki kwenye LiveView ileile.
- `href`: Kiungo cha kawaida.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye kipengee au kiungo.

### context_menu_checkbox_item

- `value`: Jina la kipengee; hutumwa kama `"item"` na ndilo ufunguo katika `context_menu_state/1`.
- `checked`: Hali ya kuanzia: kama kipengee kimeteuliwa.
- `on_change`: Jina la tukio au `%JS{}`; hupokea `%{"id" => id, "item" => value, "checked" => boolean}`.
- `target`: `phx-target` kwa `on_change`.
- `disabled`: Kipengee hakiwezi kuchaguliwa, lakini bado kinapatikana kwa kibodi.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye kipengee.

### context_menu_radio_group

- `name`: Jina la kikundi; hutumwa kama `"group"` na ndilo ufunguo katika `context_menu_state/1`.
- `value`: Hali ya kuanzia: thamani ya kipengee kilichochaguliwa.
- `on_change`: Jina la tukio au `%JS{}`; hupokea `%{"id" => id, "group" => name, "value" => value}`.
- `target`: `phx-target` kwa `on_change`.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye kikundi.

### context_menu_radio_item

- `value`: Thamani ya kipengee; huhitajika.
- `disabled`: Kipengee hakiwezi kuchaguliwa, lakini bado kinapatikana kwa kibodi.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye kipengee.

### context_menu_label

- `inset`: Husogeza maandishi ndani, ili yajipange na vipengee vyenye aikoni.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.

### context_menu_separator

- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.

### context_menu_shortcut

- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.

### context_menu_group

- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.

### context_menu_sub

- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.

### context_menu_sub_trigger

- `inset`: Husogeza maandishi ndani, ili yajipange na vipengee vyenye aikoni.
- `disabled`: Menyu ndogo haifunguki, lakini kipengee bado kinapatikana kwa kibodi.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.

### context_menu_sub_content

- `side_offset`: Nafasi kati ya kipengee na menyu ndogo, kwa px. Chaguo-msingi ni 0.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.

## Kibodi

Mtindo: Menu Button

| Kitufe | Kitendo |
| --- | --- |
| `Shift`+`F10`, `ContextMenu` | Kwenye eneo la kifyatuo lenye kitovu: hufungua menyu na kuweka kitovu kwenye kipengee cha kwanza |
| `ArrowDown`, `ArrowUp` | Huhama kati ya vipengee, na kurudi mwanzo ukifika mwisho |
| `Home`, `End` | Huenda kwenye kipengee cha kwanza au cha mwisho |
| `A`–`Z`, `a`–`z` | Utafutaji kwa kuandika: huenda kwenye kipengee kinachofuata ambacho jina lake linaanza na herufi ulizoandika |
| `Enter`, `Space` | Huendesha kipengee chenye kitovu (kipengee cha kisanduku cha kuteua au cha redio huiacha menyu wazi) |
| `ArrowRight` | Kwenye kipengee cha menyu ndogo: huifungua (`ArrowLeft` kwenye maandishi ya kulia-kwenda-kushoto) |
| `ArrowLeft` | Ndani ya menyu ndogo: huifunga na kurudi kwenye kipengee chake (`ArrowRight` kwenye maandishi ya kulia-kwenda-kushoto) |
| `Escape` | Hufunga menyu ndogo, au menyu, na kurudisha kitovu kwenye eneo la kifyatuo |
| `Tab` | Hufunga menyu na kupeleka kitovu mbele |

Kwa kipanya, kubofya kulia hufungua menyu (kubofya kulia mara ya pili huihamisha). Kwenye skrini ya kugusa, kubonyeza kwa muda mrefu hufanya vivyo hivyo.
