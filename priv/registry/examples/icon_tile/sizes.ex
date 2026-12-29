defmodule MojaUI.Examples.IconTile.Sizes do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.IconTile

  def title, do: dgettext("examples", "Sizes")

  def description,
    do: dgettext("examples", "The icon and the corners grow with the tile.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-4 p-6">
      <.icon_tile :for={size <- ~w(xs sm default lg xl)} size={size} variant="frame">
        <.icon name="credit-card" />
      </.icon_tile>
    </div>
    """
  end
end
