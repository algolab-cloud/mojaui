defmodule MojaUI.Examples.Marker.Border do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.Marker

  def title, do: dgettext("examples", "Border")

  def description,
    do: dgettext("examples", "A line under the row splits a long history into parts.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-md flex-col gap-3">
      <.marker variant="border">
        <.marker_icon><.icon name="calendar" /></.marker_icon>
        <.marker_content>{dgettext("examples", "Monday")}</.marker_content>
      </.marker>
      <p class="text-sm">{dgettext("examples", "Order placed and paid.")}</p>
      <.marker variant="border">
        <.marker_icon><.icon name="calendar" /></.marker_icon>
        <.marker_content>{dgettext("examples", "Tuesday")}</.marker_content>
      </.marker>
      <p class="text-sm">{dgettext("examples", "Parcel handed to the driver.")}</p>
    </div>
    """
  end
end
