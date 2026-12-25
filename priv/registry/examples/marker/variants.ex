defmodule MojaUI.Examples.Marker.Variants do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Marker

  def title, do: dgettext("examples", "Variants")

  def description,
    do: dgettext("examples", "Default, separator and border.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-md flex-col gap-4">
      <.marker>
        <.marker_content>{dgettext("examples", "A quiet note")}</.marker_content>
      </.marker>
      <.marker variant="separator">
        <.marker_content>{dgettext("examples", "A separator")}</.marker_content>
      </.marker>
      <.marker variant="border">
        <.marker_content>{dgettext("examples", "A row with a line under it")}</.marker_content>
      </.marker>
    </div>
    """
  end
end
