defmodule MojaUI.Examples.Kbd.Looks do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Kbd

  def title, do: dgettext("examples", "Sizes and surfaces")

  def description,
    do:
      dgettext(
        "examples",
        "Three sizes, a line, and a key that stands up. Hold K on your keyboard and the last one sinks."
      )

  @impl true
  def mount(socket), do: {:ok, assign(socket, :held, false)}

  # A key that is held down repeats, so only a change is worth an answer.
  @impl true
  def handle_event("down", %{"key" => key}, socket) when key in ["k", "K"],
    do: {:noreply, assign(socket, :held, true)}

  def handle_event("up", %{"key" => key}, socket) when key in ["k", "K"],
    do: {:noreply, assign(socket, :held, false)}

  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl true
  def render(assigns) do
    ~H"""
    <div
      id={@id}
      class="grid justify-items-center gap-5"
      phx-window-keydown="down"
      phx-window-keyup="up"
      phx-target={@myself}
    >
      <div :for={variant <- ["default", "outline", "raised"]} class="flex items-center gap-3">
        <.kbd :for={size <- ["sm", "default", "lg"]} variant={variant} size={size}>{"Esc"}</.kbd>
      </div>
      <p class="flex items-center gap-2 text-sm">
        {dgettext("examples", "Hold")}
        <.kbd id={"#{@id}-key"} variant="raised" size="lg" pressed={@held}>{"K"}</.kbd>
      </p>
    </div>
    """
  end
end
