defmodule MojaUI.Examples.Item.Icon do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.Item

  def title, do: dgettext("examples", "Icon")

  def description,
    do: dgettext("examples", "An icon in a small box before the text.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.item variant="outline">
        <.item_media variant="icon"><.icon name="triangle-alert" /></.item_media>
        <.item_content>
          <.item_title>{dgettext("examples", "New sign-in to your account")}</.item_title>
          <.item_description>
            {dgettext("examples", "From a browser we have not seen before.")}
          </.item_description>
        </.item_content>
        <.item_actions>
          <.button size="sm" variant="outline">{dgettext("examples", "Review")}</.button>
        </.item_actions>
      </.item>
    </div>
    """
  end
end
