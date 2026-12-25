defmodule MojaUI.Examples.Marker.LinksButtons do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.Marker

  def title, do: dgettext("examples", "Links and buttons")

  def description,
    do: dgettext("examples", "With href it is a link, with type it is a button.")

  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns)

    {:ok,
     socket
     |> assign_new(:shown, fn -> false end)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-md flex-col gap-3">
      <.marker href="#history">
        <.marker_icon><.icon name="external-link" /></.marker_icon>
        <.marker_content>{dgettext("examples", "Open the full history")}</.marker_content>
      </.marker>
      <.marker type="button" phx-click="toggle" phx-target={@myself} aria-expanded={to_string(@shown)}>
        <.marker_icon><.icon name="info" /></.marker_icon>
        <.marker_content>{dgettext("examples", "What changed?")}</.marker_content>
      </.marker>
      <p :if={@shown} class="text-sm">{dgettext("examples", "The delivery day moved to Friday.")}</p>
    </div>
    """
  end

  @impl true
  def handle_event("toggle", _params, socket), do: {:noreply, update(socket, :shown, &(!&1))}
end
