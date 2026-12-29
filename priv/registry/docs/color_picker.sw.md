Sehemu ya rangi: eneo na vitelezi vya kuburuta, sehemu ya maandishi, na rangi zilizopo.

Ni markup na hook ndogo ya ndani, ndani ya `popover` au kwenye ukurasa (`import "moja_ui/popover"`).

```heex
<.field :let={c} field={@form[:accent]} label="Rangi ya msisitizo">
  <.color_picker {c} swatches={[{"Matumbawe", "oklch(0.7 0.17 30)"}, {"Jani", "oklch(0.65 0.15 150)"}]} />
</.field>
```

`variant="popover"`, ambayo ndiyo ya kawaida, ni kitufe chenye rangi na maandishi yake; `trigger="swatch"` inabakiza mraba wa rangi tu. `variant="inline"` inaweka kichaguzi kwenye ukurasa.

## Thamani

Ni maandishi mamoja, katika muundo uliochaguliwa: `hex`, `rgb`, `hsl` au `oklch`. Kukiwa na zaidi ya mmoja kwenye `formats`, mtu anachagua. Sehemu ya maandishi inasoma yote minne, wowote uliochaguliwa, kwa hiyo rangi inaweza kubandikwa ilivyo. Kwa `alpha` kuna kitelezi cha uzito, na rangi isiyo nzito kabisa inaandikwa nao: `#1a2b3c80`, `rgb(26 43 60 / 50%)`.

Thamani inatoka kwenye kivinjari, kwa hiyo ikague kwa `valid?/1` kabla ya kuihifadhi au kuiandika kwenye style. `to_hex/1` inatoa yoyote kati ya minne kama hex.

## Nini kionekane

`parts` inaorodhesha sehemu za paneli: `area`, `sliders`, `text`, `eyedropper`. Kwa `parts={[]}` zinabaki `swatches` tu, kwa kuchagua kati ya rangi zilizotolewa. Kidondoshi kinachukua rangi kutoka popote kwenye skrini. Si kila kivinjari kina kimoja; kitufe kinaonekana pale tu kilipo.

`contrast` inapokea rangi ya pili na kuonyesha maandishi ya rangi iliyochaguliwa yanasomekaje juu yake, kwa namba za WCAG. `contrast/2` inatoa namba ileile kwenye seva.

## Seva ndiyo inamiliki thamani

Thamani mpya kutoka kwenye seva inasogeza vishikio, na uburutaji unaendelea wakati wa mabadiliko ya ukurasa. Kishikio kinapoburutwa fomu inaambiwa karibu mara kumi kwa sekunde, na mara moja mwishoni. Kama seva inaweza kukataa rangi, ongeza `data-moja-controlled`: kichaguzi kinarudi kwenye thamani ya seva ikiwa haikubadilika.

Eneo na vitelezi vinabaki na mwelekeo wao kwenye maandishi ya kulia kwenda kushoto, kama kwenye programu nyingine za rangi.

## Sifa

- `id`: inahitajika isipokuwa `field` ipo. Id za sehemu zinatokana nayo.
- `name`: jina ambalo rangi inatumwa kwalo. Kwa `field`, linatoka kwake.
- `value`: rangi, kama hex, `rgb()`, `hsl()` au `oklch()`. Kingine chochote si rangi. Kwa `field`, inatoka kwake.
- `field`: sehemu ya fomu, kama `@form[:accent]`. Inatoa id, jina, thamani na `aria-invalid`.
- `variant`: nyuma ya kitufe, au kwenye ukurasa.
- `trigger`: kitufe cha popover: rangi na maandishi yake, au mraba wa rangi tu.
- `size`: paneli: upana wa pikseli 208, 256 au 320.
- `format`: jinsi rangi inavyoandikwa mwanzoni.
- `formats`: miundo ya kuchagua. Kawaida ni yote minne; `[]` au mmoja unaondoa uchaguzi.
- `alpha`: inaongeza kitelezi cha uzito wa rangi.
- `parts`: sehemu za paneli: `area`, `sliders`, `text`, `eyedropper`.
- `swatches`: rangi za kubonyeza: maandishi, au `{jina, rangi}`, ambayo kisoma skrini kinasoma kwa jina.
- `contrast`: rangi nyingine: paneli inaonyesha rangi iliyochaguliwa inasomekaje juu yake kama maandishi.
- `placeholder`: kwenye kitufe kukiwa hakuna rangi. Kawaida ni "Chagua rangi".
- `label`: jina la kisoma skrini. Ndani ya `<.field>`, lebo yake inataja kichaguzi.
- `side`, `align`: upande ambao paneli inafungukia, na inavyojipanga kando yake.
- `disabled`: imezimwa.
- `on_change`: jina la tukio au `%JS{}` kwa kichaguzi kilicho nje ya fomu: `%{"id" => id, "value" => rangi}`.
- `target`: `phx-target` ya `on_change`.
- `class`: huunganishwa kwenye kitufe, au kwenye paneli iliyo kwenye ukurasa.
- `rest`: huwekwa kwenye mzizi: `aria-*`, `data-*`.

## Kibodi

Mtindo: Slider

| Kitufe | Kitendo |
|---|---|
| `ArrowLeft`, `ArrowRight` | Kwenye eneo: ukolezaji mdogo au mkubwa zaidi. Kwenye kitelezi: hatua moja |
| `ArrowUp`, `ArrowDown` | Kwenye eneo: mwangaza zaidi au kidogo. Kwenye kitelezi: hatua moja |
| `Shift` + kitufe cha mshale | Kwenye eneo: hatua kumi |
| `Home`, `End` | Ukolezaji wa chini na wa juu kabisa, au miisho ya kitelezi |
| `PageUp`, `PageDown` | Kwenye eneo: hatua kumi za mwangaza |
| `Enter` | Kwenye sehemu ya maandishi: huchukua rangi |
| `Escape` | Hufunga popover |
