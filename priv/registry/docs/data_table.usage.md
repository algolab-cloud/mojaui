## Usage

```heex
<.data_table id="team" label="Team" rows={@members}>
  <:col :let={m} label="Name">{m.name}</:col>
</.data_table>
```

Add `query` with `on_sort`, `on_page` and `on_select` for sorting, pages and selection.

## Composition

```text
data_table
├─ :col
├─ :action
├─ :bulk
└─ :empty
```

## Accessibility

Give the table a `label`. On a narrow screen the rows become cards.

## Data table or table

`table` is markup only. `data_table` adds sorting, selection, pages and states.
