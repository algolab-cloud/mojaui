Sehemu ya kutafuta juu ya orodha ya amri, inayochujwa unapoandika — moja kwa moja, au ndani ya dirisha kama palet ya amri.

Daraja C. Mkakati: attrs. Tabia yake (uchujaji, kibodi, unagazaji wa orodha, mkato wa kufungua) inatoka kwa `ui-command` ya UI SDK; umbo ni la command ya shadcn/ui. Command haina `value` wala `open` ya seva — unagazaji na maandishi ya kutafuta ni ya mtumiaji — kwa hiyo kifuniko chake hubeba `on_select` pekee, na vipengee vilivyo ndani hubaki havijasasishwa: seva inaweza kubadilisha vipengee, vichwa na maandishi orodha ikitumika.

```heex
<.command id="palette" on_select="run">
  <.command_input for="palette" />
  <.command_list for="palette">
    <.command_empty for="palette" />
    <.command_group for="palette" key="suggestions" heading="Mapendekezo">
      <.command_item for="palette" value="calendar" icon="calendar">Kalenda</.command_item>
    </.command_group>
  </.command_list>
</.command>
```

Kuandika huchuja orodha kwa mechi changarawe isiyojali herufi kikuu wala matone. `on_select` (jina la tukio au `%JS{}`) hupokea `%{"id" => id, "value" => value}` kwa kila njia ya kuendesha amri: kubofya, `Enter` kwenye kilichoangazwa, au `shortcut` ya kipengee chenyewe (kubonyezwa popote orodha iko kwenye ukurasa). Amri ni kitendo, si sehemu ya fomu: hakuna kinachotumwa wala hakirudishwi. Kipengee chenye `navigate`, `patch` au `href` ni kiungo.

`command_dialog` huweka orodha ileile kwenye `dialog` ya modal, ikifunguliwa na kitufe chake au `shortcut` — `"mod+k"` ni Command-K kwenye Apple na Control-K mahali pengine. Mkato hupiga hata ukiwa unaandika kwenye sehemu nyingine, lakini kwa kishikizo chake tu, kwa hiyo kuandika kawaida hakufungui. Kitovu hurudi kwenye kilichokuwa nacho kabla dirisha halijafunguka:

```heex
<.command_dialog id="palette" shortcut="mod+k" open={@palette}
  on_open_change="palette" on_select="run">
  <:trigger>Tafuta amri…</:trigger>
  <.command_input for="palette" autofocus />
  <.command_list for="palette">…</.command_list>
</.command_dialog>
```

Kila sehemu huchukua `for`, `id` ya `command` au `command_dialog` yake, na hutengeneza kitambulisho chake kutoka nacho, kama sehemu za `dialog`.

## Sifa

### command

- `id`: Kitambulisho cha command. `<ui-command>` ni `"<id>-command"`; vipengee hupata vitambulisho kutoka nacho.
- `on_select`: Jina la tukio au `%JS{}`; hupokea `%{"id" => id, "value" => value}`.
- `target`: `phx-target` kwa `on_select`.
- `class`: Huunganishwa na `<ui-command>`.
- `rest`: Sifa nyingine, huwekwa kwenye kifuniko.

### command_dialog

- `id`: Kitambulisho cha dirisha; kila sehemu huchukua kama `for`.
- `open`: Dirisha liko wazi. Seva ndiyo inayolimiliki; kubadilisha hakutumi tukio.
- `on_open_change`: Jina la tukio au `%JS{}`; hupokea `%{"id" => id, "open" => boolean}`.
- `on_select`: Kama kwenye `command`.
- `target`: `phx-target` kwa matukio yote.
- `shortcut`: Muunganiko wa vitufe unaufungua dirisha, kama `"mod+k"`.
- `label`: Jina la dirisha kwa visoma skrini; chaguo-msingi "Palet ya amri".
- `description`: Maelezo ya dirisha; chaguo-msingi "Tafuta amri ya kuendesha".
- `trigger_class`: Huunganishwa na kitufe cha kufungua.
- `content_class`: Huunganishwa na dirisha.
- slot `trigger`: Yaliyomo kwenye kitufe. Chaguo-msingi: aikoni ya kutafuta na "Tafuta…".

### command_input

- `for`: `id` ya command.
- `placeholder`: Huonyeshwa kwenye sehemu tupu; chaguo-msingi "Andika amri au tafuta…".
- `label`: Jina la sehemu kwa visoma skrini; chaguo-msingi `placeholder`.
- `autofocus`: Kitovu cha kwanza cha dirisha kinaangukia hapa.
- `disabled`: Huzima sehemu.

### command_list, command_empty

- `command_list`: Orodha inayosogea yenye makundi, vitenganishi na vipengee.
- `command_empty`: Huonyeshwa hakuna kinacholingana ("Hakuna matokeo" chaguo-msingi); ni ujumbe wa `aria-live`.

### command_group

- `key`: Kitambulisho cha kundi; cha kipekee ndani ya command.
- `heading`: Kichwa cha kundi na jina lake kwa visoma skrini; acha kwa kundi lisilo na jina.

### command_item

- `value`: Thamani ya amri; ndiyo inatumwa na `on_select` na kutengeneza kitambulisho.
- `label`: Maandishi yanayochujwa; chaguo-msingi ni maandishi ya kipengee.
- `icon`: Aikoni ya ndani, hutolewa kabla ya maandishi.
- `keywords`: Maneno ya ziada yanayochujwa, kutenganishwa na nafasi au mkato.
- `shortcut`: Muunganiko wa vitufe unaouendesha; huonyeshwa mwishoni na kusomwa kama `aria-keyshortcuts`.
- `hint`: Muunganiko unaonyeshwa tu — hauhudumii kitufe chochote.
- `disabled`: Huzima kipengee.
- `navigate`, `patch`, `href`: Kipengee kikawa kiungo.

### command_separator

- `for`, `id`: Mstari kati ya vipengee; `id` chaguo-msingi `"<for>-command-separator"`.

## Kibodi

Mtindo: Combobox

| Kitufe | Kitendo |
| --- | --- |
| Herufi | Huchuja orodha |
| `ArrowDown`, `ArrowUp` | Huangaza amri inayofuata au iliyotangulia, ukiruka mwishoni; kitovu hubaki kwenye sehemu |
| `Enter` | Huendesha amri iliyoangazwa |
| `Escape` | Hufuta maandishi ya kutafuta, kisha hurudi ukurasa mmoja; bila hayo, dirisha linafungwa |
| `Backspace` sehemu ikiwa tupu | Hurudi ukurasa mmoja |
| `shortcut` ya amri | Huendesha orodha iko kwenye ukurasa |
| `shortcut` ya `command_dialog` | Hufungua dirisha, kutoka popote kwenye ukurasa |
