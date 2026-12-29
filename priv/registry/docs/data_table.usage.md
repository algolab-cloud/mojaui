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
├─ :toolbar
├─ :filters
├─ :group
├─ :col
├─ :detail
├─ :action
├─ :bulk
└─ :empty
```

## Groups

```heex
<.data_table id="shops" label="Shops" rows={@shops} query={@query} group_by={:region} on_group="group">
  <:col :let={s} label="Shop">{s.name}</:col>
  <:col :let={s} label="Orders" align="end" subtotal={fn rows -> Enum.sum(Enum.map(rows, & &1.orders)) end}>{s.orders}</:col>
</.data_table>
```

`on_group` lets a person close a group. With `total` the table sees one page only: give `group_count`, and a `subtotal` that takes the key of the group as a second argument.

## Rows under rows

```heex
<.data_table id="plan" label="Plan" rows={@tasks} query={@query} children={:tasks} on_branch="branch">
  <:col :let={t} label="Task">{t.name}</:col>
</.data_table>
```

`rows` holds the top rows, and each names its own under `children`. The selection holds the rows at the ends only, not the parents.

## Editing in place

```heex
<.data_table id="stock" label="Stock" rows={@goods} query={@query} on_edit="edit" on_save="save" on_discard="discard">
  <:col :let={g} label="Item">{g.name}</:col>
  <:col :let={g} label="In stock" key="stock" editable="number">{g.stock}</:col>
</.data_table>
```

```elixir
alias MojaUI.TableQuery

def handle_event("group", params, socket),
  do: {:noreply, update(socket, :query, &TableQuery.toggle_group(&1, params))}

def handle_event("branch", params, socket),
  do: {:noreply, update(socket, :query, &TableQuery.toggle_branch(&1, params))}

def handle_event("edit", params, socket),
  do: {:noreply, update(socket, :query, &TableQuery.edit(&1, params, fn _id, column, text -> check(column, text) end))}
```

`check/2` is yours and returns `{:ok, value}` or `{:error, message}`. Give it a last clause that refuses: the name of the column comes from the browser. On "Save" store `TableQuery.changes/1`, assign the new rows and call `TableQuery.discard/1`.

## Accessibility

Give the table a `label`. On a narrow screen the rows become cards.

## Data table or table

`table` is markup only. `data_table` adds sorting, selection, pages and states.
