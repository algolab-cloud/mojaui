## Matumizi

```heex
<.kanban id="board" label="Oda" columns={@columns} on_change="move">
  <:card :let={card}>{card.label}</:card>
  <:empty>Hakuna kitu hapa.</:empty>
</.kanban>
```

`columns` ni orodha ya ramani, kila moja na kadi zake. `value` ya kadi ni ya pekee kwenye ubao mzima.

```elixir
[
  %{value: "todo", label: "Ya kufanya", cards: [%{value: "1", label: "Oda 21"}]},
  %{value: "doing", label: "Inaendelea", limit: 3, cards: [%{value: "2", label: "Oda 22"}]}
]
```

## Jibu tukio

Ukiachia, `on_change` inatumwa mara moja. Bila jibu kadi inateleza kurudi, kwa hiyo iweke kwenye safu yake mpya:

```elixir
def handle_event("move", params, socket),
  do: {:noreply, update(socket, :columns, &MojaUI.Components.Kanban.move(&1, params))}
```

## Muundo

```text
kanban
├── :card, :let={card}
├── :column_action, :let={column}
├── :column_footer, :let={column}
└── :empty, :let={column}
```

## Kataa uhamisho

Acha `columns` zilivyokuwa, na kadi inarudi. Eleza sababu kando ya ubao au kwa taarifa.

Kivinjari kinazuia kadi kwenye safu iliyojaa, lakini ni kumsaidia mtu tu. Angalia `limit` kwenye seva pia.
