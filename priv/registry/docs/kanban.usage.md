## Usage

```heex
<.kanban id="board" label="Orders" columns={@columns} on_change="move">
  <:card :let={card}>{card.label}</:card>
  <:empty>Nothing here.</:empty>
</.kanban>
```

`columns` is a list of maps, each with its cards. The `value` of a card is unique on the whole board.

```elixir
[
  %{value: "todo", label: "To do", cards: [%{value: "1", label: "Order 21"}]},
  %{value: "doing", label: "In progress", limit: 3, cards: [%{value: "2", label: "Order 22"}]}
]
```

## Answer the event

Letting go sends `on_change` once. Without an answer the card slides back, so put it in its new column:

```elixir
def handle_event("move", params, socket),
  do: {:noreply, update(socket, :columns, &MojaUI.Components.Kanban.move(&1, params))}
```

## Composition

```text
kanban
├── :card, :let={card}
├── :column_action, :let={column}
├── :column_footer, :let={column}
└── :empty, :let={column}
```

## Refuse a move

Leave `columns` as they were, and the card goes back. Say why beside the board or in a toast.

The browser stops a card at a full column, but only to help the person. Check the `limit` in your event handler too.
