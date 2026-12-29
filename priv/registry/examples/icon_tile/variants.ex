defmodule MojaUI.Examples.IconTile.Variants do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.IconTile

  def title, do: dgettext("examples", "Surfaces")

  def description,
    do: dgettext("examples", "A line, a raised chip, a soft tint, a fill and a small frame.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-4 p-6">
      <.icon_tile><.icon name="bell" /></.icon_tile>
      <.icon_tile variant="raised"><.icon name="mail" /></.icon_tile>
      <.icon_tile variant="soft"><.icon name="sparkles" /></.icon_tile>
      <.icon_tile variant="solid"><.icon name="package" /></.icon_tile>
      <.icon_tile variant="frame"><.icon name="layers" /></.icon_tile>
    </div>
    """
  end
end
