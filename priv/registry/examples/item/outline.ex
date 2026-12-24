defmodule MojaUI.Examples.Item.Outline do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Item
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Variants and sizes")

  def description,
    do: dgettext("examples", "A bordered or filled row that stands on its own.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-lg flex-col gap-4 p-6">
      <.item variant="outline">
        <.item_content>
          <.item_title>{dgettext("examples", "Outline")}</.item_title>
          <.item_description>{dgettext("examples", "A border, no fill.")}</.item_description>
        </.item_content>
        <.item_actions>
          <.button size="sm">{dgettext("examples", "Open")}</.button>
        </.item_actions>
      </.item>
      <.item variant="muted">
        <.item_content>
          <.item_title>{dgettext("examples", "Muted")}</.item_title>
          <.item_description>{dgettext("examples", "A soft fill.")}</.item_description>
        </.item_content>
        <.item_actions>
          <.button size="sm" variant="outline">{dgettext("examples", "Open")}</.button>
        </.item_actions>
      </.item>
      <.item variant="outline" size="sm">
        <.item_media><.icon name="circle-check" class="text-success" /></.item_media>
        <.item_content>
          <.item_title>{dgettext("examples", "Small, with an icon")}</.item_title>
        </.item_content>
      </.item>
    </div>
    """
  end
end
