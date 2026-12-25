defmodule MojaUI.Examples.Progress.Controlled do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Progress

  def title, do: dgettext("examples", "Controlled by the server")

  def description,
    do: dgettext("examples", "Buttons change the value on the server and the bar follows.")

  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns)

    {:ok,
     socket
     |> assign_new(:value, fn -> 40 end)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-4">
      <.progress id={"#{@id}-bar"} value={@value} label={dgettext("examples", "Packing the order")} />
      <div class="flex items-center justify-between gap-2">
        <.button variant="outline" size="sm" phx-click="step" phx-value-by="-20" phx-target={@myself}>{dgettext(
          "examples",
          "Back"
        )}</.button>
        <span class="text-sm tabular-nums text-muted-foreground" role="status">{@value}%</span>
        <.button size="sm" phx-click="step" phx-value-by="20" phx-target={@myself}>{dgettext(
          "examples",
          "Next"
        )}</.button>
      </div>
    </div>
    """
  end

  @impl true
  def handle_event("step", %{"by" => by}, socket) do
    value = (socket.assigns.value + String.to_integer(by)) |> max(0) |> min(100)
    {:noreply, assign(socket, :value, value)}
  end
end
