Paneli ambazo mtu hubadilisha ukubwa wake, kando kwa kando au juu ya nyingine.

Daraja B: maandishi ya HTML pamoja na kiunganishi cha ndani ya faili (`phx-hook=".Resizable"`), bila UI SDK. Kikundi huweka paneli zake kwa flexbox; kishikio kati ya paneli mbili ni kitenganishi chenye kitovu kinachosogea kwa vitufe vya mshale au kuburuta, na kiunganishi hushika ukubwa wa paneli, kwa asilimia ya kikundi.

```heex
<.resizable_panel_group id="layout" class="min-h-[200px] max-w-md rounded-lg border">
  <.resizable_panel id="layout-a" default_size={25} min_size={15}>Moja</.resizable_panel>
  <.resizable_handle with_handle />
  <.resizable_panel id="layout-b" default_size={75}>Mbili</.resizable_panel>
</.resizable_panel_group>
```

`orientation="vertical"` huweka paneli juu ya nyingine; mpe kikundi urefu. Paneli huchukua `default_size`, `min_size` na `max_size` kama asilimia za kikundi (mpe kila paneli `default_size`, na ziwe jumla ya 100). Paneli zinahitaji `id`, kwa sababu kishikio hutaja paneli kinayodhibiti kwa `aria-controls`. Paneli zinaweza kuwekwa ndani ya nyingine: kikundi wima kinaweza kukaa ndani ya paneli ya kikundi cha mlalo.

Kishikio ni kitenganishi cha mtindo wa "Window Splitter" wa WAI-ARIA. Kinadhibiti paneli iliyo kabla yake: `aria-valuenow` ni ukubwa wa paneli hiyo kwa asilimia, na `aria-valuemin` na `aria-valuemax` ni mipaka ambayo paneli jirani inaiacha. Kiunganishi huweka hivi vitatu na `aria-controls` kwenye kivinjari na huviweka tena baada ya kila sasisho, kwa hiyo sasisho la seva halirudishi ukubwa alioweka mtu. `dir="rtl"` hufanya kazi: paneli ya kwanza iko kulia, na vitufe vya mshale vinabadilishana.

## Sifa

### resizable_panel_group

- `id`: Inahitajika: kiunganishi hupata paneli na vishikio vyake kwa kitambulisho hiki.
- `orientation`: `horizontal` (kawaida) au `vertical`. `vertical` huweka paneli juu ya nyingine; mpe kikundi urefu.
- `step`: Asilimia ngapi kishikio kinasogea kwa kubonyeza kitufe cha mshale mara moja (kawaida 10).
- `class`: Madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: Sifa nyingine zinazowekwa kwenye mzizi: `dir`, `data-*`.
- `inner_block`: Paneli na vishikio.

### resizable_panel

- `id`: Inahitajika: kishikio kilicho kabla ya paneli inayofuata kinaitaja.
- `default_size`: Ukubwa mwanzoni, kwa asilimia. Mpe kila paneli; ziwe jumla ya 100.
- `min_size`: Ukubwa mdogo kabisa, kwa asilimia (nambari).
- `max_size`: Ukubwa mkubwa kabisa, kwa asilimia (nambari).
- `class`: Madarasa ya ziada.
- `rest`: Sifa nyingine.
- `inner_block`: Maudhui ya paneli.

### resizable_handle

- `with_handle`: Huonyesha kishikio (Lucide `grip-vertical`) kwenye kitenganishi.
- `label`: Jina la kishikio. Kawaida ni "Badilisha ukubwa" kwa lugha ya ukurasa.
- `class`: Madarasa ya ziada.
- `rest`: Sifa nyingine.

## Kibodi

Mtindo: Window Splitter

| Kitufe | Kitendo |
| --- | --- |
| `ArrowRight` | Kwenye kikundi cha mlalo, hukuza paneli iliyo kabla ya kishikio (hupunguza kwa `dir="rtl"`) |
| `ArrowLeft` | Kwenye kikundi cha mlalo, hupunguza paneli hiyo (hukuza kwa `dir="rtl"`) |
| `ArrowDown` | Kwenye kikundi wima, hukuza paneli iliyo juu ya kishikio |
| `ArrowUp` | Kwenye kikundi wima, hupunguza paneli hiyo |
| `Home` | Hupunguza paneli iliyo kabla ya kishikio hadi mpaka wake wa chini |
| `End` | Hukuza paneli hiyo hadi mpaka wake wa juu |
