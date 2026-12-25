defmodule MojaUI.Examples.Marker.Separator do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Marker

  def title, do: dgettext("examples", "Separator and border")

  def description,
    do: dgettext("examples", "A label between two lines marks a new day or a new part.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-lg flex-col gap-6 p-6">
      <.marker variant="separator">
        <.marker_content>{dgettext("examples", "Today")}</.marker_content>
      </.marker>
      <.marker variant="separator">
        <.marker_content>{dgettext("examples", "Unread")}</.marker_content>
      </.marker>
      <.marker variant="border">
        <.marker_content>{dgettext("examples", "Session ended")}</.marker_content>
      </.marker>
    </div>
    """
  end
end
