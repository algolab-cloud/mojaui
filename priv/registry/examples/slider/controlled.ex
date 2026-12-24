defmodule MojaUI.Examples.Slider.Controlled do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Label
  import MojaUI.Components.Slider

  def title, do: dgettext("examples", "Controlled by the server")

  def description,
    do: dgettext("examples", "The server receives each change and shows the value.")

  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns)

    {:ok,
     socket
     |> assign_new(:minutes, fn -> 30 end)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <form id={@id} phx-change="change" phx-target={@myself} class="grid w-full max-w-sm gap-3">
      <div class="flex justify-between">
        <.label for={"#{@id}-slider"}>{dgettext("examples", "Remind me before")}</.label>
        <output class="text-sm tabular-nums text-muted-foreground">{dgettext(
          "examples",
          "%{n} minutes",
          n: @minutes
        )}</output>
      </div>
      <.slider id={"#{@id}-slider"} name="minutes" value={@minutes} min={5} max={120} step={5} />
    </form>
    """
  end

  @impl true
  def handle_event("change", %{"minutes" => minutes}, socket),
    do: {:noreply, assign(socket, :minutes, String.to_integer(minutes))}
end
