defmodule MojaUI.Examples.Kanban.Limits do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Kanban

  def title, do: dgettext("examples", "A limit per column")

  def description,
    do:
      dgettext(
        "examples",
        "The column in the middle holds two cards and is full: it takes no third one until a card leaves."
      )

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:columns, fn ->
       [
         column("todo", dgettext("examples", "To do"), nil, [1, 2, 3]),
         column("doing", dgettext("examples", "In progress"), 2, [4, 5]),
         column("done", dgettext("examples", "Done"), nil, [])
       ]
     end)}
  end

  defp column(value, label, limit, numbers) do
    cards =
      for n <- numbers,
          do: %{value: n, label: dgettext("examples", "Ticket %{number}", number: n)}

    %{value: value, label: label, limit: limit, cards: cards}
  end

  @impl true
  def handle_event("move", %{"from" => from, "to" => to} = params, socket) do
    column = Enum.find(socket.assigns.columns, &(&1.value == to))
    full = column.limit && length(column.cards) >= column.limit

    # The browser helps, the server decides.
    if from != to and full,
      do: {:noreply, socket},
      else: {:noreply, update(socket, :columns, &move(&1, params))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.kanban
        id="limits"
        label={dgettext("examples", "Tickets")}
        columns={@columns}
        column_width="fill"
        variant="outline"
        indicator="gap"
        on_change="move"
        target={@myself}
      >
        <:card :let={card}>{card.label}</:card>
        <:empty>{dgettext("examples", "Drop a finished ticket here.")}</:empty>
      </.kanban>
    </div>
    """
  end
end
