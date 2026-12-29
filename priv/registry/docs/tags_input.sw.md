Sehemu ya orodha ya maneno mafupi: kila linaloandikwa huwa lebo inayoweza kuondolewa.

HTML pamoja na hook yetu (`.TagsInput`) iliyo ndani ya faili ya kijenzi, bila UI SDK. Hakuna mtindo wa APG kwa hiki. Umbo ni la `input`, na hukua lebo zinapojaa mstari.

```heex
<.field :let={c} field={@form[:tags]} label="Mada">
  <.tags_input {c} max={5} />
</.field>
```

`variant` (`outline`, `filled`, `underline`) na `size` (`sm`, `default`, `lg`) ni zile za `input`. Ukiweka `animate` lebo mpya inapanda mahali pake, na moja ikiondolewa nyingine zinasogea kuziba pengo.

## Kuongeza na kuondoa

`Enter` au koma huongeza neno lililoandikwa. Maandishi yaliyobandikwa yenye koma, nukta-mkato, tabo au mistari mipya hugawanywa kuwa lebo kadhaa. Kilichoandikwa bado wakati wa kutoka kwenye sehemu nacho huongezwa. Neno ambalo tayari lipo (kwa herufi zozote) hukataliwa, na pia lililozidi `max`; sehemu husema kwa nini.

Lebo huondolewa kwa kitufe chake, au ya mwisho kwa `Backspace` kwenye sehemu tupu.

## Fomu inatuma nini

Orodha ya kawaida chini ya `name[]`, kwa hiyo uga `post[tags]` hufika kama `%{"post" => %{"tags" => ["a", "b"]}}`. Bila lebo hutuma `[""]`, kama vikundi vya visanduku vya Phoenix; `Ecto.Changeset.cast/4` hufanya hiyo kuwa orodha tupu.

## Mapendekezo

`suggestions` huchora safu ya vitufe chini ya sehemu; lililokwisha chaguliwa hufichwa. Ili seva itafute mtu anapoandika, weka `on_search`: hupokea `%{"id" => id, "q" => text}` na seva hujibu kwa kuweka `suggestions` nyingine.

## Seva ndiyo inayomiliki thamani

`value` (au thamani ya uga wa fomu) hufika kupitia `data-moja-value`. Lebo zilizoongezwa kwenye kivinjari hubaki baada ya viraka; hubadilishwa tu orodha ya seva inapobadilika. Kuandika orodha ya seva hakutumi tukio.

## Sifa

### tags_input

- `id`: id ya sehemu ya kuandika, ili `<label for>` iipe jina. Kipengele cha hook ni `"#{id}-root"`.
- `name`: orodha hutumwa chini ya jina hili pamoja na `[]`. Ukiweka `field`, linatoka kwenye uga.
- `value`: lebo ambazo seva inazo: orodha ya maandishi. Ukiweka `field`, inatoka kwenye uga.
- `field`: uga wa fomu, kama `@form[:tags]`. Unatoa id, jina, thamani na `aria-invalid`.
- `max`: idadi kubwa ya lebo inayoruhusiwa, au `nil` bila kikomo.
- `suggestions`: maneno yanayotolewa kama vitufe chini ya sehemu.
- `on_search`: jina la tukio au `%JS{}`, hutumwa mtu anapoandika.
- `target`: `phx-target` ya `on_search`.
- `variant`: mwonekano wa umbo: `outline` ina mpaka, `filled` ina usuli wa kijivu na `underline` ina mstari mmoja chini. Majina ni yale yale kwenye kila sehemu ya maandishi.
- `size`: urefu wa chini kabisa wa umbo: px 36 (`default`), px 32 (`sm`) au px 40 (`lg`).
- `animate`: lebo mpya inapanda mahali pake, na nyingine zinasogea moja ikiondolewa.
- `disabled`: huzima sehemu, vitufe na thamani inayotumwa.
- `class`: huunganishwa na madarasa ya kisanduku, kwa hiyo yako yanashinda.
- `rest`: sifa zinazopelekwa kwenye sehemu ya kuandika: `placeholder`, `maxlength` (ya lebo moja), `aria-*`.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
| --- | --- |
| `Enter`, `,` | Huongeza neno lililoandikwa kuwa lebo; `Enter` kwenye sehemu tupu hutuma fomu |
| `Backspace` | Kwenye sehemu tupu, huondoa lebo ya mwisho |
| `Tab`, `Shift+Tab` | Huhama kati ya sehemu, vitufe vya kuondoa na mapendekezo |
| `Enter`, `Space`, `Backspace`, `Delete` | Kwenye kitufe cha kuondoa, huondoa lebo hiyo |
