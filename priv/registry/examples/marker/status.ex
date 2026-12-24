defmodule MojaUI.Examples.Marker.Status do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Marker
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Status")

  def description,
    do:
      dgettext(
        "examples",
        "A running task, a finished one and a link, as quiet rows in a conversation."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-lg flex-col gap-4 p-6">
      <.marker role="status">
        <.marker_icon>
          <.icon name="loader-circle" class="animate-spin motion-reduce:animate-none" />
        </.marker_icon>
        <.marker_content>{dgettext("examples", "Searching the notes…")}</.marker_content>
      </.marker>
      <.marker>
        <.marker_icon><.icon name="check" /></.marker_icon>
        <.marker_content>
          {dgettext("examples", "Notes found · %{count} matches", count: 3)}
        </.marker_content>
      </.marker>
      <.marker href="#results">
        <.marker_icon><.icon name="chevron-right" class="rtl:-scale-x-100" /></.marker_icon>
        <.marker_content>{dgettext("examples", "Show all results")}</.marker_content>
      </.marker>
    </div>
    """
  end
end
