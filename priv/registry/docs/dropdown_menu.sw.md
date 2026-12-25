Menyu ya vitendo inayofunguliwa kwa kitufe.

Daraja C: menyu ya UI SDK (`import "moja_ui/menu"`). Mkakati: ignore. Ndani ya menyu hakubadiliki baada ya kupachikwa: ili kubadilisha vipengee vyake kutoka kwa seva, tumia `remount_on` (tazama `dropdown_menu/1`).

Unganisha sehemu kama katika shadcn/ui:

```heex
<.dropdown_menu id="account">
  <.dropdown_menu_trigger>
    <.button variant="outline">
      Fungua <.icon name="chevron-down" class="size-4 opacity-50" />
    </.button>
  </.dropdown_menu_trigger>
  <.dropdown_menu_content>
    <.dropdown_menu_label>Akaunti yangu</.dropdown_menu_label>
    <.dropdown_menu_item on_select="open" value="profile">Wasifu</.dropdown_menu_item>
    <.dropdown_menu_separator />
    <.dropdown_menu_item variant="destructive" on_select="sign_out">Ondoka</.dropdown_menu_item>
  </.dropdown_menu_content>
</.dropdown_menu>
```

Kifyatuo kinazunguka kitufe chako mwenyewe, kama `asChild` ya shadcn. Kifyatuo kinachofungua orodha huonyesha `chevron-down` ya Lucide (`size-4 opacity-50`) ndani ya kitufe chake. Kisipokuwa na maudhui ndani, kifyatuo huchora kitufe cha aikoni chenye `ellipsis`, na hapo `label` inahitajika.

Kipengee huendesha `on_select` (jina la tukio au `%JS{}`) kupitia `phx-click`, na `value` hutumwa kama `phx-value-value`. Kipengee chenye `navigate`, `patch` au `href` ni kiungo. Vipengee vya kisanduku cha kuteua, vipengee vya redio na menyu ndogo vitakuja baadaye.

## Sifa

### dropdown_menu

- `id`: Kitambulisho cha kifuniko. Kipengele cha UI SDK ni `"#{id}-menu"`.
- `open`: Kama menyu iko wazi. Seva inaweza kuifungua au kuifunga.
- `on_open_change`: Jina la tukio au `%JS{}`; hupokea `%{"id" => id, "open" => boolean}`.
- `target`: `phx-target` kwa `on_open_change`.
- `remount_on`: Thamani yoyote inayobadilika vipengee vinapobadilika kwenye seva. Thamani mpya hupa kifuniko kitambulisho kipya (`"#{id}-" <> hash`), kwa hiyo LiveView huipachika menyu upya ikiwa na vipengee vipya. Iache `nil` kwa menyu ambayo vipengee vyake havibadiliki.
- `class`: Madarasa ya ziada ya kifuniko, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye kifuniko.

### dropdown_menu_trigger

- `label`: Jina linalosomwa na visoma skrini kwa kitufe cha aikoni kinachochorwa pale ambapo hakuna maudhui ndani.
- `disabled`: Huzima kitufe cha aikoni.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye `ui-menu-trigger`.

### dropdown_menu_content

- `align`: Jinsi menyu inavyojipanga na kifyatuo: `start` (ukingo wa mwanzo, chaguo-msingi), `center` au `end`.
- `side`: Upande wa kifyatuo ambapo menyu hufunguka: `bottom` (chaguo-msingi), `top`, `right` au `left`.
- `side_offset`: Nafasi kati ya kifyatuo na menyu, kwa px. Chaguo-msingi ni 4.
- `align_offset`: huisogeza kando ya ukingo huo, kwa px.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye `ui-menu-content`.

### dropdown_menu_item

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

### dropdown_menu_label

- `inset`: Husogeza maandishi ndani, ili yajipange na vipengee vyenye aikoni.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.

### dropdown_menu_separator

- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.

### dropdown_menu_shortcut

- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.

### dropdown_menu_group

- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.

## Kibodi

Mtindo: Menu Button

| Kitufe | Kitendo |
| --- | --- |
| `Enter`, `Space`, `ArrowDown` | Hufungua menyu na kuweka kitovu kwenye kipengee cha kwanza |
| `ArrowUp` | Hufungua menyu na kuweka kitovu kwenye kipengee cha mwisho |
| `ArrowDown`, `ArrowUp` | Huhama kati ya vipengee, na kurudi mwanzo ukifika mwisho |
| `Home`, `End` | Huenda kwenye kipengee cha kwanza au cha mwisho |
| `A`–`Z`, `a`–`z` | Utafutaji kwa kuandika: huenda kwenye kipengee kinachofuata ambacho jina lake linaanza na herufi ulizoandika |
| `Enter`, `Space` | Huendesha kipengee chenye kitovu na kufunga menyu |
| `Escape` | Hufunga menyu na kurudisha kitovu kwenye kitufe |
| `Tab` | Hufunga menyu na kupeleka kitovu mbele |
