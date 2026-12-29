defmodule MojaUI.Examples.Kanban.Refused do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Kanban

  def title, do: dgettext("examples", "A move the server refuses")

  def description,
    do:
      dgettext("examples", "Only a paid order may be sent. Another one goes back to its column.")

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:refused, fn -> nil end)
     |> assign_new(:columns, fn ->
       [
         %{
           value: "ready",
           label: dgettext("examples", "Ready"),
           cards: [
             %{
               value: "a",
               label: dgettext("examples", "Order %{number}", number: 21),
               paid: true
             },
             %{
               value: "b",
               label: dgettext("examples", "Order %{number}", number: 22),
               paid: false
             }
           ]
         },
         %{value: "sent", label: dgettext("examples", "Sent"), cards: []}
       ]
     end)}
  end

  @impl true
  def handle_event("move", %{"item" => item, "to" => to} = params, socket) do
    card =
      socket.assigns.columns |> Enum.flat_map(& &1.cards) |> Enum.find(&(&1.value == item))

    if to == "sent" and not card.paid do
      {:noreply, assign(socket, refused: card.label)}
    else
      {:noreply, socket |> assign(refused: nil) |> update(:columns, &move(&1, params))}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="mx-auto grid w-full max-w-2xl gap-3">
      <.kanban
        id="sending"
        label={dgettext("examples", "Orders")}
        columns={@columns}
        column_width="fill"
        on_change="move"
        target={@myself}
      >
        <:card :let={card}>
          <p class="font-medium">{card.label}</p>
          <p class="text-xs text-muted-foreground">
            {if card.paid, do: dgettext("examples", "Paid"), else: dgettext("examples", "Not paid")}
          </p>
        </:card>
      </.kanban>
      <p role="status" class="min-h-5 text-sm text-destructive">
        {if @refused, do: dgettext("examples", "%{name} is not paid yet.", name: @refused)}
      </p>
    </div>
    """
  end
end
