defmodule MojaUI.Examples.Kanban.Live do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Kanban

  def title, do: dgettext("examples", "With other people")

  def description,
    do:
      dgettext(
        "examples",
        "The server changes the cards every second. The button moves one as if a colleague did."
      )

  def tick?, do: true

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:tick, fn -> 0 end)
     |> assign_new(:columns, fn ->
       [
         column("waiting", dgettext("examples", "Waiting"), 1..4),
         column("talking", dgettext("examples", "Talking"), 5..6),
         column("closed", dgettext("examples", "Finished"), 7..7)
       ]
     end)}
  end

  defp column(value, label, numbers) do
    cards =
      for n <- numbers,
          do: %{
            value: n,
            label: dgettext("examples", "Customer %{number}", number: n),
            start: n * 7
          }

    %{value: value, label: label, cards: cards}
  end

  @impl true
  def handle_event("move", params, socket),
    do: {:noreply, update(socket, :columns, &move(&1, params))}

  # The last one that waits goes to the top of the next column.
  def handle_event("colleague", _params, socket) do
    {:noreply,
     update(socket, :columns, fn [waiting | _] = columns ->
       case List.last(waiting.cards) do
         nil -> columns
         card -> move(columns, %{"item" => card.value, "to" => "talking", "index" => 0})
       end
     end)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full justify-items-start gap-4">
      <.button variant="outline" size="sm" phx-click="colleague" phx-target={@myself}>
        {dgettext("examples", "A colleague takes one")}
      </.button>
      <.kanban
        id="desk"
        label={dgettext("examples", "Customers")}
        columns={@columns}
        column_width="fill"
        class="w-full"
        on_change="move"
        target={@myself}
      >
        <:card :let={card}>
          <span class="flex justify-between gap-2">
            {card.label}
            <span class="text-muted-foreground tabular-nums">
              {dgettext("examples", "%{count} s", count: card.start + @tick)}
            </span>
          </span>
        </:card>
      </.kanban>
    </div>
    """
  end
end
