defmodule MojaUI.Examples.Kanban.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Kanban

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The columns begin at the right, and the arrow keys turn round.")

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:columns, fn ->
       [
         %{value: "a", label: dgettext("examples", "To do"), cards: cards(1..3)},
         %{value: "b", label: dgettext("examples", "Done"), cards: cards(4..4)}
       ]
     end)}
  end

  defp cards(numbers) do
    for n <- numbers,
        do: %{value: n, label: dgettext("examples", "Ticket %{number}", number: n)}
  end

  @impl true
  def handle_event("move", params, socket),
    do: {:noreply, update(socket, :columns, &move(&1, params))}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="w-full">
      <.kanban
        id="board-rtl"
        label={dgettext("examples", "Tickets")}
        columns={@columns}
        on_change="move"
        target={@myself}
      >
        <:card :let={card}>{card.label}</:card>
      </.kanban>
    </div>
    """
  end
end
