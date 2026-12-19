Njia ya kuelekea ukurasa wa sasa, kama orodha ya viungo.

Daraja A: maandishi ya HTML tu, hakuna JavaScript. Unganisha sehemu kama katika shadcn/ui new-york v4:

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

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `<li>`.
- `inner_block`: kitenganishi chako. Bila maudhui kinachora `chevron-right`.

### breadcrumb_ellipsis

- `label`: maandishi yaliyofichwa. Kawaida ni neno lililotafsiriwa la "Zaidi".
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `<span>`.

## Kibodi

Mtindo: Breadcrumb

| Kitufe | Kitendo |
| --- | --- |
| `Tab` | Huhamia kiungo kinachofuata kwenye njia. Ukurasa wa sasa hauna kitovu |
| `Enter` | Hufuata kiungo chenye kitovu |
