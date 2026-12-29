defmodule MojaUI.Examples.Kanban.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Avatar
  import MojaUI.Components.Badge
  import MojaUI.Components.Kanban

  def title, do: dgettext("examples", "A board")

  def description,
    do:
      dgettext(
        "examples",
        "Drag a card, or go to it with Tab, press Space and use the arrow keys."
      )

  @impl true
  def update(assigns, socket),
    do: {:ok, socket |> assign(assigns) |> assign_new(:columns, &columns/0)}

  @impl true
  def handle_event("move", params, socket),
    do: {:noreply, update(socket, :columns, &move(&1, params))}

  defp columns do
    [
      %{
        value: "todo",
        label: dgettext("examples", "To do"),
        tone: "muted",
        cards: [
          card("roof", dgettext("examples", "Measure the roof"), "AM", "warning"),
          card("quote", dgettext("examples", "Send the quote"), "JK", nil),
          card("permit", dgettext("examples", "Ask for the permit"), "AM", nil)
        ]
      },
      %{
        value: "doing",
        label: dgettext("examples", "In progress"),
        tone: "info",
        cards: [
          card("panels", dgettext("examples", "Order the panels"), "LN", "destructive-soft"),
          card("cables", dgettext("examples", "Lay the cables"), "JK", nil)
        ]
      },
      %{
        value: "done",
        label: dgettext("examples", "Done"),
        tone: "success",
        cards: [card("visit", dgettext("examples", "First visit"), "LN", nil)]
      }
    ]
  end

  defp card(value, label, who, urgent),
    do: %{value: value, label: label, who: who, urgent: urgent}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.kanban
        id="board"
        label={dgettext("examples", "Installations")}
        columns={@columns}
        column_width="fill"
        on_change="move"
        target={@myself}
      >
        <:card :let={card}>
          <p class="font-medium">{card.label}</p>
          <div class="mt-2 flex items-center gap-2">
            <.badge :if={card.urgent} variant={card.urgent}>
              {if card.urgent == "warning",
                do: dgettext("examples", "This week"),
                else: dgettext("examples", "Late")}
            </.badge>
            <.avatar size="sm" class="ms-auto">
              <.avatar_fallback>{card.who}</.avatar_fallback>
            </.avatar>
          </div>
        </:card>
      </.kanban>
    </div>
    """
  end
end
