defmodule MojaUI.Examples.IconTile.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.IconTile

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The tile stands at the start of the row, on the right.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="flex items-center gap-3 p-6 text-sm">
      <.icon_tile variant="frame"><.icon name="users" /></.icon_tile>
      <span class="font-medium">{dgettext("examples", "Team")}</span>
    </div>
    """
  end
end
