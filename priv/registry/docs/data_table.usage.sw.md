## Usage

```heex
<.data_table id="team" label="Timu" rows={@members}>
  <:col :let={m} label="Jina">{m.name}</:col>
</.data_table>
```

Ongeza `query` pamoja na `on_sort`, `on_page` na `on_select` kwa kupanga, kurasa na kuchagua.

## Composition

```text
data_table
├─ :col
├─ :action
├─ :bulk
└─ :empty
```

## Ufikikaji

Lipe jedwali `label`. Kwenye skrini nyembamba mistari inakuwa kadi.

## Data table au table

`table` ni muundo tu. `data_table` inaongeza kupanga, kuchagua, kurasa na hali.
