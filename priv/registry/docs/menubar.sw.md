Upau wa menyu, kama kwenye programu ya kompyuta: Faili, Hariri, Tazama.

Daraja C: upau wa menyu na menyu za UI SDK (`import "moja_ui/menubar"`, unaopakia pia moduli ya `menu`). Mkakati: ignore. Ndani ya upau hakubadiliki baada ya kupachikwa: ili kubadilisha menyu zake kutoka kwa seva, tumia `remount_on` (tazama `menubar/1`).

```heex
<.menubar id="app" label="Programu">
  <.menubar_menu>
    <.menubar_trigger>Faili</.menubar_trigger>
    <.menubar_content>
      <.menubar_item on_select="new">Mpya <.menubar_shortcut>⌘N</.menubar_shortcut></.menubar_item>
      <.menubar_separator />
      <.menubar_sub>
        <.menubar_sub_trigger>Shiriki</.menubar_sub_trigger>
        <.menubar_sub_content>
          <.menubar_item>Tuma kiungo kwa barua pepe</.menubar_item>
        </.menubar_sub_content>
      </.menubar_sub>
    </.menubar_content>
  </.menubar_menu>
  <.menubar_menu>
    <.menubar_trigger>Hariri</.menubar_trigger>
    <.menubar_content>…</.menubar_content>
  </.menubar_menu>
</.menubar>
```

Upau ni kituo kimoja cha Tab. `menubar_menu/1` ni `<ui-menu>` ndani ya `<ui-menubar>` ya upau, kwa hiyo UI SDK huziunganisha: vitufe vya mshale huhama kati ya vifyatuo na, menyu ikiwa wazi, kati ya menyu. Kuelekeza kwenye kifyatuo kingine wakati menyu iko wazi hufungua hicho badala yake.

Kipengee huendesha `on_select` (jina la tukio au `%JS{}`) kupitia `phx-click`, na `value` hutumwa kama `phx-value-value`. Vipengee vya kisanduku cha kuteua, vikundi vya redio na menyu ndogo hutuma kile `MojaUI.Components.DropdownMenuExtras` inachoeleza, pamoja na `id` ya upau. Hali ya kuteuliwa ambayo seva inabadilisha baadaye husafiri kwenye kifuniko: weka `menubar_state/1` kwenye `menubar/1`.

Vifyatuo vina mstari wa kitovu wa kila kidhibiti cha MojaUI; kifyatuo cha menyu iliyo wazi huonyesha rangi ya usuli ya accent ya shadcn.

## Sifa

### menubar

- `id`: Kitambulisho cha kifuniko. Kipengele cha UI SDK ni `"#{id}-bar"`.
- `label`: Jina la upau linalosomwa na visoma skrini (`aria-label`).
- `on_open_change`: Jina la tukio au `%JS{}`; hupokea `%{"id" => id, "open" => boolean}`.
- `target`: `phx-target` kwa `on_open_change`.
- `remount_on`: Thamani yoyote inayobadilika menyu zinapobadilika kwenye seva. Thamani mpya hupa kifuniko kitambulisho kipya (`"#{id}-" <> hash`), kwa hiyo LiveView huipachika upau upya ukiwa na menyu mpya. Iache `nil` kwa upau ambao menyu zake hazibadiliki.
- `class`: Madarasa ya upau wenyewe, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye kifuniko.

### menubar_state

- `checked`: Ramani ya `value` ya kipengee cha kisanduku cha kuteua hadi `true` au `false`.
- `values`: Ramani ya `name` ya kikundi cha redio hadi thamani iliyochaguliwa (`nil` haichagui chochote).

### menubar_menu

- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.

### menubar_trigger

- `disabled`: Menyu haifunguki, lakini kitufe bado kinapatikana kwa kibodi.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye kitufe.

### menubar_content

- `align`: Jinsi menyu inavyojipanga na kifyatuo: `start` (ukingo wa mwanzo, chaguo-msingi), `center` au `end`.
- `side`: Upande wa kifyatuo ambapo menyu hufunguka: `bottom` (chaguo-msingi), `top`, `right` au `left`.
- `side_offset`: Nafasi kati ya kifyatuo na menyu, kwa px. Chaguo-msingi ni 8.
- `align_offset`: Mhamo kando ya kifyatuo, kwa px. Chaguo-msingi ni -4.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye `ui-menu-content`.

### menubar_item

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

### menubar_checkbox_item

- `value`: Jina la kipengee; hutumwa kama `"item"` na ndilo ufunguo katika `menubar_state/1`.
- `checked`: Hali ya kuanzia: kama kipengee kimeteuliwa.
- `on_change`: Jina la tukio au `%JS{}`; hupokea `%{"id" => id, "item" => value, "checked" => boolean}`.
- `target`: `phx-target` kwa `on_change`.
- `disabled`: Kipengee hakiwezi kuchaguliwa, lakini bado kinapatikana kwa kibodi.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye kipengee.

### menubar_radio_group

- `name`: Jina la kikundi; hutumwa kama `"group"` na ndilo ufunguo katika `menubar_state/1`.
- `value`: Hali ya kuanzia: thamani ya kipengee kilichochaguliwa.
- `on_change`: Jina la tukio au `%JS{}`; hupokea `%{"id" => id, "group" => name, "value" => value}`.
- `target`: `phx-target` kwa `on_change`.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye kikundi.

### menubar_radio_item

- `value`: Thamani ya kipengee; huhitajika.
- `disabled`: Kipengee hakiwezi kuchaguliwa, lakini bado kinapatikana kwa kibodi.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye kipengee.

### menubar_label

- `inset`: Husogeza maandishi ndani, ili yajipange na vipengee vyenye aikoni.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.

### menubar_separator

- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.

### menubar_shortcut

- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.

### menubar_group

- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.

### menubar_sub

- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.

### menubar_sub_trigger

- `inset`: Husogeza maandishi ndani, ili yajipange na vipengee vyenye aikoni.
- `disabled`: Menyu ndogo haifunguki, lakini kipengee bado kinapatikana kwa kibodi.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.

### menubar_sub_content

- `side_offset`: Nafasi kati ya kipengee na menyu ndogo, kwa px. Chaguo-msingi ni 0.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.

## Kibodi

Mtindo: Menubar

| Kitufe | Kitendo |
| --- | --- |
| `Tab` | Huweka kitovu ndani ya upau (kituo kimoja cha Tab, kwenye kifyatuo kilichotumika mwisho) na kukitoa nje |
| `ArrowRight`, `ArrowLeft` | Kwenye kifyatuo: huhamia kifyatuo kinachofuata au kilichotangulia (hubadilika kwenye maandishi ya kulia-kwenda-kushoto) |
| `ArrowRight`, `ArrowLeft` | Ndani ya menyu iliyo wazi: huhamia menyu inayofuata au iliyotangulia, au kuingia na kutoka kwenye menyu ndogo |
| `Home`, `End` | Kwenye kifyatuo: cha kwanza au cha mwisho. Ndani ya menyu: kipengee cha kwanza au cha mwisho |
| `Enter`, `Space`, `ArrowDown` | Kwenye kifyatuo: hufungua menyu yake na kuweka kitovu kwenye kipengee cha kwanza |
| `ArrowUp` | Kwenye kifyatuo: hufungua menyu yake na kuweka kitovu kwenye kipengee cha mwisho |
| `ArrowDown`, `ArrowUp` | Ndani ya menyu: huhama kati ya vipengee, na kurudi mwanzo ukifika mwisho |
| `A`–`Z`, `a`–`z` | Utafutaji kwa kuandika: hupata kifyatuo, au kipengee ndani ya menyu iliyo wazi, kwa jina lake |
| `Enter`, `Space` | Ndani ya menyu: huendesha kipengee chenye kitovu (kipengee cha kisanduku cha kuteua au cha redio huiacha menyu wazi) |
| `Escape` | Hufunga menyu ndogo, au menyu, na kurudisha kitovu kwenye kifyatuo chake |
