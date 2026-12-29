defmodule MojaUI.Examples.AnimatedNumber.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.AnimatedNumber
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Updated by the server")

  def description,
    do: dgettext("examples", "Only the digits that changed roll.")

  @impl true
  def update(assigns, socket),
    do: {:ok, socket |> assign(assigns) |> assign_new(:orders, fn -> 962 end)}

  @impl true
  def handle_event("add", %{"by" => by}, socket),
    do: {:noreply, update(socket, :orders, &(&1 + String.to_integer(by)))}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid justify-items-start gap-4">
      <p class="grid gap-1">
        <span class="text-sm text-muted-foreground">{dgettext("examples", "Orders today")}</span>
        <.animated_number
          id={"#{@id}-orders"}
          value={@orders}
          class="text-4xl font-semibold tracking-tight"
        />
      </p>
      <div class="flex gap-2">
        <.button variant="outline" size="sm" phx-click="add" phx-value-by="1" phx-target={@myself}>
          {dgettext("examples", "Add one")}
        </.button>
        <.button variant="outline" size="sm" phx-click="add" phx-value-by="137" phx-target={@myself}>
          {dgettext("examples", "Add 137")}
        </.button>
      </div>
    </div>
    """
  end
end
