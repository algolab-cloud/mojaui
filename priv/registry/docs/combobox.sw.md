Orodha ya machaguo inayotafutika, inayofunguliwa na kitufe au kuandikiwa moja kwa moja, huchujwa kwenye kivinjari au hutafutwa kwenye seva.

Daraja C. Mkakati: ignore. Tabia yake (kufungua, kibodi, sehemu ya kutafuta, kukaa juu ya ukurasa, thamani inayotumwa na fomu) inatoka kwa `ui-combobox` ya UI SDK, ambayo sehemu yake ya kuandika iko ndani ya dirisha dogo; umbo ni la combobox ya shadcn/ui: `popover` inayofunguliwa na kitufe, ikiwa na `command` ndani (sehemu ya kutafuta juu ya orodha).

Machaguo yasiyobadilika huchujwa kwenye kivinjari:

```heex
<.combobox id="fruit" name="fruit" label="Tunda"
  options={[{"Tufaha", "apple"}, {"Ndizi", "banana"}]} />
```

Ukiweka `on_search`, seva ndiyo inayotafuta. Kila swali hutumwa baada ya `debounce` ms bila kuandika, kama `%{"id" => id, "q" => swali, "seq" => n}`. Seva hujibu kwa kuweka `items` yenye `seq` ileile; jibu lililo la zamani kuliko lile lililokwisha onyeshwa hutupwa, kwa hiyo orodha huishia kwenye matokeo ya swali la mwisho lililoandikwa:

```heex
<.combobox id="person" field={@form[:person]} on_search="search"
  items={@results} value_label={@person_label} />
```

```elixir
def handle_event("search", %{"q" => q, "seq" => seq}, socket) do
  {:noreply, assign(socket, :results, %{seq: seq, items: People.search(q)})}
end
```

`items` ni `%{seq: n, items: [...]}`, au orodha ya kawaida kwa matokeo ya kwanza. Kila kipengee ni `{label, value}` au ramani yenye `:label` na `:value`. Thamani ambayo kipengee chake hakimo kwenye matokeo ya sasa huonyesha `value_label`.

`options` hupokea kile ambacho `Phoenix.HTML.Form.options_for_select/2` hupokea, pamoja na makundi. Thamani hulinganishwa kama maandishi. Chaguo lenye thamani `""` (`{"Zote", ""}`) ni chaguo kama mengine, kama kwenye `select`. Ukiweka `multiple`, thamani ni orodha, kuchagua chaguo hukiwasha au kukizima na orodha hubaki wazi, na fomu hupokea `name[]`.

Ndani ya fomu, tumia `field={@form[:fruit]}`, au weka combobox ndani ya `<.field>` na usambaze sifa zake. Combobox ni kipengele kinachoshiriki katika fomu, kwa hiyo `phx-change` na kutuma fomu hupokea thamani yake bila hook; maandishi yanayoandikwa kwenye sehemu ya kutafuta hayafiki `phx-change`. Ukiweka `on_change`, seva pia hupokea `%{"id" => id, "value" => value}`.

Seva ndiyo inayomiliki thamani. `value` mpya hufika kwenye ukurasa ulio wazi kupitia `data-moja-value` na hairudishwi kwa seva. Sehemu ya ndani huchorwa mara moja kisha huachiwa UI SDK (`phx-update="ignore"`), kwa hiyo swali lililoandikwa, orodha iliyo wazi na kitovu hubaki baada ya kila sasisho. Makosa na maelezo hufika kwenye kitufe kupitia `data-moja-invalid` na `data-moja-describedby`, bila kuchorwa upya. `options`, maandishi, `name`, `multiple` au `disabled` yakibadilika, kitambulisho cha kifuniko hubadilika na combobox huchorwa upya.

`form/3` ya `Phoenix.LiveViewTest` haioni combobox, kwa sababu ni kipengele maalum (custom element). Tuma thamani yake kwa `MojaUI.Test.change_value/4`.

## Kuandikia moja kwa moja

`variant="input"` huweka sehemu ya maandishi kwenye ukurasa, kama `ComboboxInput` ya shadcn/ui; orodha hufunguka chini yake mtu anapoandika. Ukiwa na `multiple`, kila chaguo ni kibandiko ndani ya sehemu: mishale hufikia vibandiko, na `Backspace` kwenye sehemu tupu huondoa cha mwisho. Slot ya `:leading` hushika alama kabla ya maandishi.

`clearable` huongeza kitufe cha kuondoa chaguo kwa maumbo yote mawili. La kwanza linalolingana huangazwa mtu anapoandika, kwa hiyo `Enter` hulichukua; `auto_highlight={false}` huachia vitufe vya mishale.

## Chaguo zenye zaidi ya maandishi

Slot ya `:item` huchora kila chaguo, na hupewa ulichotoa kwa chaguo hilo, kwa hiyo ramani inaweza kubeba zaidi ya jina na thamani. Jina bado ndilo linaloonyeshwa na kulinganishwa na maandishi; `keywords` kwenye ramani huongeza maneno mengine yanayolingana. Matokeo ya utafutaji wa seva huonyesha jina lake tu.

## Sifa

### combobox

- `id`: Kitambulisho cha kipengele cha combobox. `<label for>` yenye kitambulisho hiki huipa jina. Kitambulisho cha kifuniko hutokana nacho; kitufe ni `<id>-trigger`.
- `field`: Sehemu ya fomu (`@form[:person]`): hutoa jina, thamani na makosa.
- `name`: Jina ambalo thamani hutumwa nalo.
- `value`: Thamani iliyochaguliwa: maandishi au atomu, `nil` kama hakuna; orodha ukiweka `multiple`.
- `value_label`: Jina la `value` pale kipengee chake hakimo kwenye `options` wala `items`.
- `options`: Machaguo yanayochujwa kwenye kivinjari, kama `Phoenix.HTML.Form.options_for_select/2` inavyoyapokea.
- `items`: Matokeo ya seva: `%{seq: n, items: [...]}` yenye `seq` ya utafutaji inaoujibu, au orodha kwa matokeo ya kwanza. Vipengee ni `{label, value}` au ramani.
- `on_search`: Jina la tukio au `%JS{}`; hupokea `%{"id" => id, "q" => swali, "seq" => n}`. Ukiiweka, seva huchuja na kivinjari hakichuji.
- `debounce`: Milisekunde bila kuandika kabla ya kutafuta. Chaguo-msingi ni 250.
- `placeholder`: Huonyeshwa kwenye kitufe wakati hakuna kilichochaguliwa. Chaguo-msingi ni "Chagua chaguo" kwa lugha ya ukurasa.
- `search_placeholder`: Huonyeshwa kwenye sehemu tupu ya kutafuta. Chaguo-msingi ni "Tafuta…" kwa lugha ya ukurasa.
- `empty_text`: Huonyeshwa pale hakuna kinacholingana. Chaguo-msingi ni "Hakuna matokeo" kwa lugha ya ukurasa.
- `label`: Jina linalosomwa na visoma skrini, halionyeshwi. Liache ikiwa `<label for>` inayoonekana tayari inaipa jina.
- `variant`: `button` hufungua utafutaji, `input` ni sehemu inayoandikiwa kwenye ukurasa.
- `clearable`: Huongeza kitufe cha kuondoa chaguo.
- `auto_highlight`: Huangaza la kwanza linalolingana mtu anapoandika, ili `Enter` ilichukue.
- `separators`: Mstari kati ya makundi.
- `item`: Huchora chaguo, unalopewa kwa `:let` kama ulivyolitoa. Si kwa utafutaji wa seva.
- `leading`: Kabla ya maandishi ya `variant="input"`, kama vile alama.
- `size`: `default` (urefu wa 36 px) au `sm` (32 px).
- `side`: ukingo ambapo orodha hufunguka: `top`, `right`, `bottom` (kawaida) au `left`. Hugeuka upande wa pili nafasi ikikosekana.
- `align`: jinsi inavyojipanga kwenye ukingo huo: `start` (kawaida), `center` au `end`.
- `multiple`: Thamani kadhaa; thamani ni orodha.
- `disabled`: Huzima kidhibiti: hakipati kitovu wala hakibadiliki, na thamani yake haitumwi.
- `required`: Fomu haitumwi mpaka kitu kichaguliwe.
- `aria-describedby`: Vitambulisho vya maandishi yanayoeleza combobox (`<.field>` huvitoa).
- `aria-invalid`: `"true"` wakati kosa linaonyeshwa (`<.field>` huitoa).
- `on_change`: Jina la tukio au `%JS{}`; hupokea `%{"id" => id, "value" => value}`.
- `target`: `phx-target` kwa `on_change` na `on_search`.
- `class`: Huunganishwa na madarasa ya kitufe au sehemu ya maandishi.
- `content_class`: Huunganishwa na madarasa ya dirisha dogo.
- `rest`: Sifa nyingine, huwekwa kwenye kifuniko.

## Kibodi

Mtindo: Combobox

| Kitufe | Kitendo |
| --- | --- |
| `Enter`, `Space`, `ArrowDown` | Kwenye kitufe: hufungua orodha na kupeleka kitovu kwenye sehemu ya kutafuta |
| Herufi | Kwenye sehemu ya kutafuta: huchuja orodha, au hutafuta kwenye seva |
| `ArrowDown`, `ArrowUp` | Kwenye sehemu ya kutafuta: huangaza chaguo linalofuata au lililotangulia; kitovu hubaki kwenye sehemu hiyo |
| `Home`, `End` | Kwenye sehemu ya kutafuta: huangaza chaguo la kwanza au la mwisho |
| `Enter` | Kwenye sehemu ya kutafuta: huchagua chaguo lililoangazwa, hufunga orodha na kurudisha kitovu kwenye kitufe |
| `Escape` | Hufunga orodha bila kuchagua na kurudisha kitovu kwenye kitufe |
| `Tab` | Hufunga orodha bila kuchagua na kupeleka kitovu mbele |
| `Backspace` | Kwenye sehemu tupu ya `variant="input"` yenye `multiple`: huondoa chaguo la mwisho |
| `ArrowLeft`, `ArrowRight` | Kwenye sehemu hiyo: huhama kati ya maandishi na vibandiko |
