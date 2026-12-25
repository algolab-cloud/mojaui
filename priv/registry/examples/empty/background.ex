defmodule MojaUI.Examples.Empty.Background do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Empty
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "With a background")

  def description,
    do: dgettext("examples", "A soft surface in place of a border.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.empty class="bg-muted/50">
        <.empty_header>
          <.empty_media variant="icon"><.icon name="bell" class="size-6" /></.empty_media>
          <.empty_title>{dgettext("examples", "No notifications")}</.empty_title>
          <.empty_description>{dgettext("examples", "You are up to date.")}</.empty_description>
        </.empty_header>
        <.empty_content>
          <.button variant="outline" size="sm">{dgettext("examples", "Refresh")}</.button>
        </.empty_content>
      </.empty>
    </div>
    """
  end
end
