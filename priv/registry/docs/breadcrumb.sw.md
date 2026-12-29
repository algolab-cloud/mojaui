Njia ya kuelekea ukurasa wa sasa, kama orodha ya viungo.

Maandishi ya HTML tu, hakuna JavaScript. Unganisha sehemu kama katika shadcn/ui new-york v4:

```heex
<.breadcrumb>
  <.breadcrumb_list>
    <.breadcrumb_item><.breadcrumb_link navigate="/">Mwanzo</.breadcrumb_link></.breadcrumb_item>
    <.breadcrumb_separator />
    <.breadcrumb_item>
      <.breadcrumb_link navigate="/components">Vijenzi</.breadcrumb_link>
    </.breadcrumb_item>
    <.breadcrumb_separator />
    <.breadcrumb_item><.breadcrumb_page>Njia ya ukurasa</.breadcrumb_page></.breadcrumb_item>
  </.breadcrumb_list>
</.breadcrumb>
```

`<nav>` inaitwa "Njia ya ukurasa" (`label` inabadilisha jina). Ukurasa wa sasa ni `breadcrumb_page`, ambao una `aria-current="page"` na si kiungo cha kufuata. Kitenganishi ni kipengee cha orodha chenye `role="presentation"` na `aria-hidden="true"`; kinachora `chevron-right` ya Lucide (inageuzwa katika ukurasa unaosomwa kutoka kulia kwenda kushoto) usipoweka maudhui yako.

`breadcrumb_ellipsis` inawakilisha ngazi ulizoziacha. Inachora `ellipsis` ya Lucide na neno lililofichwa "Zaidi". Iweke ndani ya kifyatuo cha `dropdown_menu` ili watu wafikie ngazi hizo.

`variant` kwenye kitenganishi huchagua alama nyingine: `slash`, `dot` au `arrow`.

## Kutoka kwenye orodha

`breadcrumb_trail` huchora njia nzima kutoka kwenye orodha, na hukunja katikati ya njia ndefu. Kubonyeza nukta tatu hufungua ngazi zilizoachwa na kuweka kitovu kwenye ya kwanza yake, bila kwenda kwenye seva:

```heex
<.breadcrumb_trail
  id="njia"
  max={4}
  items={[
    %{label: "Mwanzo", navigate: "/"},
    %{label: "Ripoti", navigate: "/reports"},
    %{label: "Mauzo"}
  ]}
/>
```

## Sifa

### breadcrumb

- `label`: jina la `<nav>` kwa teknolojia saidizi. Kawaida ni neno lililotafsiriwa la "Njia ya ukurasa".
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye `<nav>`.
- `inner_block`: yaliyomo: `breadcrumb_list`.

### breadcrumb_list

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `<ol>`.
- `inner_block`: vipengee na vitenganishi.

### breadcrumb_item

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `<li>`.
- `inner_block`: kiungo, ukurasa wa sasa au nukta tatu.

### breadcrumb_link

- `navigate`: unatoa kiungo kinachohamia LiveView mpya.
- `patch`: unatoa kiungo kinachosasisha LiveView ya sasa.
- `href`: unatoa kiungo cha kawaida.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye kiungo: `phx-click`, `target`, `aria-*`.
- `inner_block`: maandishi ya kiungo.

### breadcrumb_page

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `<span>`.
- `inner_block`: jina la ukurasa wa sasa.

### breadcrumb_separator

- `variant`: alama pasipo maudhui: `chevron` (kawaida), `slash`, `dot` au `arrow`.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `<li>`.
- `inner_block`: kitenganishi chako. Bila maudhui kinachora `chevron-right`.

### breadcrumb_ellipsis

- `label`: maandishi yaliyofichwa. Kawaida ni neno lililotafsiriwa la "Zaidi".
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `<span>`.

### breadcrumb_trail

- `id`: inahitajika: nukta tatu na ngazi zilizofichwa hupatikana kwa kitambulisho hiki.
- `items`: orodha ya ramani zenye `label` na `navigate`, `patch` au `href`. Ya mwisho ni ukurasa wa sasa.
- `max`: ngazi ngapi zionekane kwa wingi, pamoja na ya kwanza. Angalau 2.
- `separator`: alama kati ya ngazi mbili: `chevron`, `slash`, `dot` au `arrow`.
- `label`: jina la `<nav>` kwa teknolojia saidizi. Kawaida ni "Njia ya ukurasa".
- `expand_label`: jina la kitufe cha nukta tatu. Kawaida ni "Onyesha njia nzima".
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `<nav>`.

## Kibodi

Mtindo: Breadcrumb

| Kitufe | Kitendo |
| --- | --- |
| `Tab` | Huhamia kiungo kinachofuata kwenye njia. Ukurasa wa sasa hauna kitovu |
| `Enter` | Hufuata kiungo chenye kitovu. Kwenye nukta tatu za `breadcrumb_trail`, hufungua ngazi zilizofichwa |
| `Space` | Kwenye nukta tatu za `breadcrumb_trail`, hufungua ngazi zilizofichwa |
