## Matumizi

```heex
<.data_table id="team" label="Timu" rows={@members}>
  <:col :let={m} label="Jina">{m.name}</:col>
</.data_table>
```

Ongeza `query` pamoja na `on_sort`, `on_page` na `on_select` kwa kupanga, kurasa na kuchagua.

## Muundo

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

## Makundi

```heex
<.data_table id="shops" label="Maduka" rows={@shops} query={@query} group_by={:region} on_group="group">
  <:col :let={s} label="Duka">{s.name}</:col>
  <:col :let={s} label="Oda" align="end" subtotal={fn rows -> Enum.sum(Enum.map(rows, & &1.orders)) end}>{s.orders}</:col>
</.data_table>
```

`on_group` inamruhusu mtu kufunga kundi. Ukitumia `total` jedwali linaona ukurasa mmoja tu: toa `group_count`, na `subtotal` inayopokea ufunguo wa kundi kama hoja ya pili.

## Safu chini ya safu

```heex
<.data_table id="plan" label="Mpango" rows={@tasks} query={@query} children={:tasks} on_branch="branch">
  <:col :let={t} label="Kazi">{t.name}</:col>
</.data_table>
```

`rows` ina safu za juu, na kila moja inataja zake chini ya `children`. Uchaguzi unashika safu za mwisho wa matawi tu, si zile za juu yake.

## Kubadilisha ndani ya seli

```heex
<.data_table id="stock" label="Bidhaa" rows={@goods} query={@query} on_edit="edit" on_save="save" on_discard="discard">
  <:col :let={g} label="Bidhaa">{g.name}</:col>
  <:col :let={g} label="Ipo" key="stock" editable="number">{g.stock}</:col>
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

`check/2` ni yako na inarudisha `{:ok, value}` au `{:error, message}`. Ipe kipengele cha mwisho kinachokataa: jina la safu wima linatoka kwenye kivinjari. Kwenye "Hifadhi" weka `TableQuery.changes/1`, weka safu mpya, kisha ita `TableQuery.discard/1`.

## Ufikikaji

Lipe jedwali `label`. Kwenye skrini nyembamba mistari inakuwa kadi.

## Data table au table

`table` ni muundo tu. `data_table` inaongeza kupanga, kuchagua, kurasa na hali.
