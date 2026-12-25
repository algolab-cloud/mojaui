## Matumizi

```heex
<.toolbar for={@form} id="invoices" phx-change="filter">
  <.toolbar_search id="q" name="filters[q]" label="Tafuta ankara" />
</.toolbar>
```

## Muundo

```text
toolbar
├── toolbar_search
├── (vichujio vyako)
├── range
├── more
└── actions
```

## Vichujio vilivyowashwa

Weka `active` kichujio chochote kikiwashwa, na toa `on_clear`, ili kuwe na njia moja ya kurudi kwenye orodha kamili.
