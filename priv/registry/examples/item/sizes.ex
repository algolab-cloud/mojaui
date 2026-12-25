defmodule MojaUI.Examples.Item.Sizes do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.Item

  def title, do: dgettext("examples", "Size")

  def description,
    do: dgettext("examples", "The small size for dense lists.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-md gap-4">
      <.item variant="outline">
        <.item_media><.icon name="circle-check" /></.item_media>
        <.item_content>
          <.item_title>{dgettext("examples", "Payment received")}</.item_title>
        </.item_content>
      </.item>
      <.item variant="outline" size="sm">
        <.item_media><.icon name="circle-check" /></.item_media>
        <.item_content>
          <.item_title>{dgettext("examples", "Payment received, small")}</.item_title>
        </.item_content>
      </.item>
    </div>
    """
  end
end
