## Matumizi

Safu wima yenye `kind` inaweza kubadilishwa; isiyo nayo inasomwa tu.

```heex
<.spreadsheet
  id="stock"
  label="Bidhaa"
  rows={@goods}
  query={@query}
  on_edit="edit"
  on_undo="undo"
  on_save="save"
  on_discard="discard"
>
  <:col label="Bidhaa" key="name" kind="text" width={200} />
  <:col label="Ipo" key="stock" kind="number" />
  <:col label="Rafu" key="shelf" kind="select" options={~w(A B C)} />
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

Anza na `query: MojaUI.TableQuery.new()` ndani ya `mount/3`.

## Muundo

```text
spreadsheet
└─ :col
```

## Kagua kila safu wima

`check/2` ni yako. Inarudisha `{:ok, value}` au `{:error, message}`, na inahitaji kipengele cha mwisho kinachokataa: jina la safu wima na maandishi vinatoka kwenye kivinjari. Kumbuka pia maandishi matupu, kwa sababu `Delete` inayatuma.

## Hifadhi mabadiliko mwenyewe

`MojaUI.TableQuery.changes/1` inatoa kilichobadilika, kama `%{id => %{column => value}}`. Kihifadhi, weka `rows` mpya, kisha ita `discard/1`. Bila hatua hiyo ya mwisho seli zinabaki na alama ya kutohifadhiwa.

## Spreadsheet au data table

Tumia `spreadsheet` kuandika na kubandika thamani nyingi. Tumia `data_table` yenye `editable` kwa jedwali linalosomwa kwanza na kubadilishwa mara chache.
