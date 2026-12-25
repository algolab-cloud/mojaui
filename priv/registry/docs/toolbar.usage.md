## Usage

```heex
<.toolbar for={@form} id="invoices" phx-change="filter">
  <.toolbar_search id="q" name="filters[q]" label="Search invoices" />
</.toolbar>
```

## Composition

```text
toolbar
├── toolbar_search
├── (your filters)
├── range
├── more
└── actions
```

## Active filters

Set `active` when any filter is on, and give `on_clear`, so there is always one way back to the full list.
