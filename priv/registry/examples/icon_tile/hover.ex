defmodule MojaUI.Examples.IconTile.Hover do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.IconTile
  import MojaUI.Components.Icon
  import MojaUI.Components.Card

  def title, do: dgettext("examples", "Movement under the pointer")

  def description,
    do:
      dgettext(
        "examples",
        "A tile that grows, one whose icon turns, and one that follows its card."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center justify-center gap-6 p-6">
      <.icon_tile hover="grow" variant="soft" size="lg"><.icon name="package" /></.icon_tile>
      <.icon_tile hover="tilt" variant="soft" size="lg"><.icon name="bell" /></.icon_tile>
      <.card size="sm" variant="outline">
        <.card_content class="flex items-center gap-3 text-sm">
          <.icon_tile hover="tilt"><.icon name="calendar" /></.icon_tile>
          {dgettext("examples", "Invoice due soon")}
        </.card_content>
      </.card>
    </div>
    """
  end
end
