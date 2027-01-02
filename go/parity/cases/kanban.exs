defmodule Parity.Cases.Kanban do
  use Parity.Cases
  import MojaUI.Components.Kanban

  def cases do
    assigns = %{
      columns: [
        %{
          value: "a",
          label: "Backlog",
          tone: "primary",
          limit: 1,
          cards: [
            %{value: "1", label: "One"},
            %{value: "2", label: "Two", disabled: true}
          ]
        },
        %{
          value: "b",
          label: "Empty",
          tone: "warning",
          collapsed: false,
          disabled: true,
          cards: []
        },
        %{value: "c", label: "Folded", collapsed: true, cards: [%{value: "3", label: "Three"}]}
      ]
    }

    [
      {"plain lg end handle allow over limit",
       ~H"""
       <.kanban
         id="kb"
         label="Board"
         columns={@columns}
         variant="plain"
         size="sm"
         column_width="lg"
         handle="end"
         indicator="line"
         when_full="allow"
         on_change="move"
         on_column_change="cols"
         on_open_change="fold"
         class="mt-2"
         column_class="p-1"
         list_class="max-h-48"
         card_class="bg-muted"
       >
         <:card :let={c}>{c.label}</:card>
       </.kanban>
       """},
      {"disabled board",
       ~H"""
       <.kanban id="kb" label="Board" columns={@columns} disabled>
         <:card :let={c}>{c.label}</:card>
       </.kanban>
       """}
    ]
  end
end
