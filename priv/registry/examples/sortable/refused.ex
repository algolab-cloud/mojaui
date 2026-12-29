defmodule MojaUI.Examples.Sortable.Refused do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Sortable

  def title, do: dgettext("examples", "A change the server refuses")

  def description,
    do:
      dgettext(
        "examples",
        "Payment has to come before delivery. Another order goes back to where it was."
      )

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:refused, fn -> false end)
     |> assign_new(:steps, fn ->
       [
         %{id: "order", name: dgettext("examples", "Order placed")},
         %{id: "payment", name: dgettext("examples", "Payment")},
         %{id: "delivery", name: dgettext("examples", "Delivery")}
       ]
     end)}
  end

  @impl true
  def handle_event("reorder", params, socket) do
    steps = reorder(socket.assigns.steps, params)
    place = &Enum.find_index(steps, fn step -> step.id == &1 end)

    if place.("payment") < place.("delivery"),
      do: {:noreply, assign(socket, steps: steps, refused: false)},
      else: {:noreply, assign(socket, refused: true)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="mx-auto grid w-full max-w-md gap-3">
      <.sortable
        id="rules"
        label={dgettext("examples", "Steps")}
        on_change="reorder"
        target={@myself}
      >
        <:item :for={step <- @steps} value={step.id} label={step.name}>{step.name}</:item>
      </.sortable>
      <p role="status" class="min-h-5 text-sm text-destructive">
        {if @refused, do: dgettext("examples", "Payment comes before delivery.")}
      </p>
    </div>
    """
  end
end
