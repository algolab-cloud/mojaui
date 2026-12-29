## Matumizi

Kipe kila kitu `value` na `label`, jina linalosomwa kwa sauti.

```heex
<.sortable id="steps" label="Hatua" on_change="reorder">
  <:item :for={step <- @steps} value={step.id} label={step.name}>{step.name}</:item>
</.sortable>
```

## Jibu tukio

Ukiachia, `on_change` inatumwa mara moja. Bila jibu kitu kinateleza kurudi, kwa hiyo andika mpangilio mpya:

```elixir
def handle_event("reorder", params, socket),
  do: {:noreply, update(socket, :steps, &MojaUI.Components.Sortable.reorder(&1, params))}
```

`reorder/3` inatafuta thamani kwenye `:id`; toa ufunguo mwingine kama hoja ya tatu.

## Muundo

```text
sortable
├── :item (moja kwa kila kitu)
│   └── sortable_handle, kwa handle="custom" tu
└── :empty
```

```heex
<.sortable id="songs" label="Nyimbo" handle="custom" on_change="reorder">
  <:item :for={song <- @songs} value={song.id} label={song.name}>
    <.sortable_handle for="songs" label={song.name} />
    {song.name}
  </:item>
</.sortable>
```

## Kataa badiliko

Acha orodha ilivyokuwa, na kitu kinarudi. Eleza sababu kando ya orodha au kwa taarifa. Mpangilio unatoka kwenye kivinjari, kwa hiyo hakikisha hapo kwamba mtu huyo anaruhusiwa kuubadilisha.
