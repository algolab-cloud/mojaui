## Usage

A column with a `kind` can be changed; one without is only read.

```heex
<.spreadsheet
  id="stock"
  label="Stock"
  rows={@goods}
  query={@query}
  on_edit="edit"
  on_undo="undo"
  on_save="save"
  on_discard="discard"
>
  <:col label="Item" key="name" kind="text" width={200} />
  <:col label="In stock" key="stock" kind="number" />
  <:col label="Shelf" key="shelf" kind="select" options={~w(A B C)} />
</.spreadsheet>
```

```elixir
alias MojaUI.TableQuery

def handle_event("edit", params, socket),
  do: {:noreply, update(socket, :query, &TableQuery.edit(&1, params, fn _id, column, text -> check(column, text) end))}

def handle_event("undo", params, socket),
  do: {:noreply, update(socket, :query, &TableQuery.undo(&1, params, fn _id, column, text -> check(column, text) end))}

def handle_event("discard", _params, socket),
  do: {:noreply, update(socket, :query, &TableQuery.discard/1)}
```

Start with `query: MojaUI.TableQuery.new()` in `mount/3`.

## Composition

```text
spreadsheet
└─ :col
```

## Check every column

`check/2` is yours. It returns `{:ok, value}` or `{:error, message}`, and it needs a last clause that refuses: the name of the column and the text come from the browser. Keep a blank text in mind too, because `Delete` sends one.

## Save the changes yourself

`MojaUI.TableQuery.changes/1` gives what changed, as `%{id => %{column => value}}`. Store it, assign the new `rows`, and call `discard/1`. Without that last step the cells stay marked as not saved.

## Spreadsheet or data table

Use `spreadsheet` to type and paste many values. Use `data_table` with `editable` for a table that is read first and changed now and then.
