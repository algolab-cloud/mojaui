defmodule MojaUI.Examples.Empty.NoResults do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Empty
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "No results")

  def description,
    do: dgettext("examples", "After a search that found nothing, with a way back.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full p-6">
      <.empty class="border">
        <.empty_header>
          <.empty_media variant="icon"><.icon name="search" class="size-6" /></.empty_media>
          <.empty_title>{dgettext("examples", "No results found")}</.empty_title>
          <.empty_description>
            {dgettext("examples", "Nothing matches your filters. Try fewer words, or clear them.")}
          </.empty_description>
        </.empty_header>
        <.empty_content>
          <.button variant="outline">{dgettext("examples", "Clear filters")}</.button>
        </.empty_content>
      </.empty>
    </div>
    """
  end
end
