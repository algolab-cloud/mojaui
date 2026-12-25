defmodule MojaUI.Examples.Item.Links do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Item
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Links")

  def description,
    do: dgettext("examples", "A whole row can be a link.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-lg flex-col gap-4 p-6">
      <.item variant="outline" href="#plain">
        <.item_content>
          <.item_title>{dgettext("examples", "A plain link")}</.item_title>
          <.item_description>{dgettext("examples", "The whole row is the link.")}</.item_description>
        </.item_content>
        <.item_actions>
          <.icon name="chevron-right" class="rtl:-scale-x-100" />
        </.item_actions>
      </.item>
      <.item variant="outline" navigate="/components/item">
        <.item_content>
          <.item_title>{dgettext("examples", "Another link")}</.item_title>
          <.item_description>{dgettext("examples", "It dims on hover.")}</.item_description>
        </.item_content>
        <.item_actions>
          <.icon name="chevron-right" class="rtl:-scale-x-100" />
        </.item_actions>
      </.item>
    </div>
    """
  end
end
