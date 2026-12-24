defmodule MojaUI.Examples.Item.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.Item

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "Media starts at the right and actions end at the left.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="w-full max-w-md">
      <.item variant="outline">
        <.item_media variant="icon"><.icon name="bell" /></.item_media>
        <.item_content>
          <.item_title>{"التنبيهات"}</.item_title>
          <.item_description>{"اختر ما نخبرك به."}</.item_description>
        </.item_content>
        <.item_actions><.button size="sm" variant="outline">{"إدارة"}</.button></.item_actions>
      </.item>
    </div>
    """
  end
end
