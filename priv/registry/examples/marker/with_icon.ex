defmodule MojaUI.Examples.Marker.WithIcon do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.Marker

  def title, do: dgettext("examples", "With icon")

  def description,
    do:
      dgettext(
        "examples",
        "An icon says what happened. It is decoration, so the words carry the meaning."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-md flex-col gap-3">
      <.marker :for={
        {name, text} <- [
          {"user", dgettext("examples", "The chat was given to the front desk")},
          {"file-text", dgettext("examples", "A receipt was attached")},
          {"circle-check", dgettext("examples", "The request was closed")}
        ]
      }>
        <.marker_icon><.icon name={name} /></.marker_icon>
        <.marker_content>{text}</.marker_content>
      </.marker>
    </div>
    """
  end
end
