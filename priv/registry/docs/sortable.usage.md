## Usage

Give each item a `value` and a `label`, the name that is read out.

```heex
<.sortable id="steps" label="Steps" on_change="reorder">
  <:item :for={step <- @steps} value={step.id} label={step.name}>{step.name}</:item>
</.sortable>
```

## Answer the event

Letting go sends `on_change` once. Without an answer the item slides back, so write the new order:

```elixir
def handle_event("reorder", params, socket),
  do: {:noreply, update(socket, :steps, &MojaUI.Components.Sortable.reorder(&1, params))}
```

`reorder/3` looks for the values in `:id`; give another key as the third argument.

## Composition

```text
sortable
├── :item (one for each)
│   └── sortable_handle, only with handle="custom"
└── :empty
```

```heex
<.sortable id="songs" label="Songs" handle="custom" on_change="reorder">
  <:item :for={song <- @songs} value={song.id} label={song.name}>
    <.sortable_handle for="songs" label={song.name} />
    {song.name}
  </:item>
</.sortable>
```

## Refuse a change

Leave the list as it was, and the item goes back. Say why beside the list or in a toast. The order comes from the browser, so check there that the person may change it.
