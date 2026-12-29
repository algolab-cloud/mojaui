defmodule MojaUI.Examples.Item.Hover do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Item
  import MojaUI.Components.Icon
  import MojaUI.Components.IconTile

  def title, do: dgettext("examples", "Movement under the pointer")

  def description,
    do:
      dgettext(
        "examples",
        "The first row goes up a little. In the second, the arrow moves and the icon turns."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-lg flex-col gap-4 p-6">
      <.item variant="outline" href="#lift" hover="lift">
        <.item_content>
          <.item_title>{dgettext("examples", "A plain link")}</.item_title>
          <.item_description>{dgettext("examples", "The whole row is the link.")}</.item_description>
        </.item_content>
      </.item>
      <.item variant="outline" href="#nudge" hover="nudge">
        <.item_media>
          <.icon_tile hover="tilt"><.icon name="bell" /></.icon_tile>
        </.item_media>
        <.item_content>
          <.item_title>{dgettext("examples", "Another link")}</.item_title>
          <.item_description>{dgettext("examples", "The whole row is the link.")}</.item_description>
        </.item_content>
        <.item_actions>
          <.icon name="chevron-right" class="rtl:-scale-x-100" />
        </.item_actions>
      </.item>
    </div>
    """
  end
end
