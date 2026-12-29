defmodule MojaUI.Examples.Sortable.Live do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Sortable

  def title, do: dgettext("examples", "Changes while you hold it")

  def description,
    do:
      dgettext(
        "examples",
        "The server changes the list every second. What you hold stays in your hand."
      )

  def tick?, do: true

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:tick, fn -> 0 end)
     |> assign_new(:queue, fn ->
       for n <- 1..5, do: %{id: n, name: dgettext("examples", "Ticket %{number}", number: n)}
     end)}
  end

  @impl true
  def handle_event("reorder", params, socket),
    do: {:noreply, update(socket, :queue, &reorder(&1, params))}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="mx-auto w-full max-w-md">
      <.sortable
        id="queue"
        label={dgettext("examples", "Queue")}
        on_change="reorder"
        target={@myself}
      >
        <:item :for={ticket <- @queue} value={ticket.id} label={ticket.name}>
          <span class="flex justify-between gap-2">
            {ticket.name}
            <span class="text-muted-foreground tabular-nums">
              {dgettext("examples", "%{count} s", count: @tick + ticket.id)}
            </span>
          </span>
        </:item>
      </.sortable>
    </div>
    """
  end
end
