defmodule MojaUI.Examples.Marker.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.Marker

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The icon starts at the right.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="flex w-full max-w-md flex-col gap-3">
      <.marker variant="separator">
        <.marker_content>{"اليوم"}</.marker_content>
      </.marker>
      <.marker>
        <.marker_icon><.icon name="check" /></.marker_icon>
        <.marker_content>{"تم تسليم الطلب"}</.marker_content>
      </.marker>
    </div>
    """
  end
end
