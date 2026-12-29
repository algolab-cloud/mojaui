defmodule MojaUI.Examples.IconTile.Tones do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.IconTile

  def title, do: dgettext("examples", "Colours of the theme")

  def description,
    do: dgettext("examples", "The tone names a token, so it follows the theme and the dark mode.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-4 p-6">
      <.icon_tile variant="soft" tone="primary"><.icon name="star" /></.icon_tile>
      <.icon_tile variant="soft" tone="success"><.icon name="circle-check" /></.icon_tile>
      <.icon_tile variant="soft" tone="warning"><.icon name="triangle-alert" /></.icon_tile>
      <.icon_tile variant="soft" tone="info"><.icon name="info" /></.icon_tile>
      <.icon_tile variant="soft" tone="destructive"><.icon name="circle-x" /></.icon_tile>
      <.icon_tile variant="solid" tone="success"><.icon name="check" /></.icon_tile>
      <.icon_tile variant="solid" tone="destructive"><.icon name="x" /></.icon_tile>
    </div>
    """
  end
end
