Fomu ya safu moja ya kuchuja orodha au ripoti.

Daraja A: maandishi ya HTML tu. Dirisha la "vichujio zaidi" ni `dialog`, kwa hiyo ukurasa unaolitumia unahitaji `import "moja_ui/dialog"`.

```heex
<.toolbar for={@filter_form} id="account-filters" phx-change="filter" active={@filtered?}>
  <.toolbar_search name="filters[q]" value={@q} label="Tafuta akaunti" />
  <:actions><.button variant="outline">Hamisha</.button></:actions>
</.toolbar>
```

Safu haionyeshi majina ya sehemu; kila kidhibiti kina jina kwa teknolojia saidizi. `:range` ni kikundi cha vitufe baada ya vichujio, `active` huonyesha kitufe cha "Futa vichujio" kinachotuma `on_clear`, na `:actions` ni vitufe mwishoni mwa safu. `:more` ni vichujio visivyotosha kwenye safu: vinafunguka kwenye `dialog` kutoka kitufe cha "Vichujio", ndani ya fomu ileile, na `more_count` huonyeshwa kwenye kitufe.

`toolbar_search/1` ni sehemu ya utafutaji: kioo cha kukuza, sehemu ya maandishi na, ikiwa na maandishi, kitufe cha kufuta kinachotuma `on_clear`.

## Sifa

### toolbar

- `for`: data ya fomu, kama kwa `Phoenix.Component.form/1`.
- `id`: kitambulisho cha fomu. Sehemu zake huchukua vitambulisho kutoka hapa.
- `active`: kama kichujio chochote kimewekwa. Kitufe cha kufuta kinaonekana hapo tu.
- `more_count`: vichujio vingapi vya `:more` vimewekwa, huonyeshwa kwenye kitufe cha Vichujio.
- `on_clear`: jina la tukio au `%JS{}` linalotumwa na kitufe cha kufuta.
- `clear_label`: jina la kitufe cha kufuta. Kawaida ni "Futa vichujio".
- `target`: `phx-target` ya `on_clear`.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye fomu: `phx-change`, na `phx-submit`, ambayo kawaida ni tukio lilelile.
- `inner_block`: vichujio.
- `range`: kikundi cha vitufe vya kipindi baada ya vichujio.
- `actions`: vitufe mwishoni mwa safu.
- `more`: vichujio visivyotosha kwenye safu, vinafunguka kwenye dirisha.

### toolbar_search

- `id`: kitambulisho cha sehemu.
- `name`: jina la sehemu.
- `value`: maandishi ya sasa.
- `label`: jina kwa teknolojia saidizi. Linahitajika.
- `placeholder`: maandishi ya kielekezi.
- `on_clear`: jina la tukio au `%JS{}` la kitufe cha kufuta.
- `clear_label`: jina la kitufe cha kufuta. Kawaida ni "Futa utafutaji".
- `target`: `phx-target` ya `on_clear`.
- `class`: madarasa ya ziada, kwenye kifungashio.
- `rest`: sifa nyingine: `phx-debounce`, `phx-throttle`, `autocomplete`.

## Kibodi

Mtindo: hakuna

Hakuna vitufe vyake. `Tab` huhama kati ya vidhibiti; dirisha la "Vichujio" hufuata vitufe vya `dialog`.
