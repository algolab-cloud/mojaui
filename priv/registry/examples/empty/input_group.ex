defmodule MojaUI.Examples.Empty.InputGroup do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Empty
  import MojaUI.Components.Icon
  import MojaUI.Components.InputGroup

  def title, do: dgettext("examples", "With a search field")

  def description,
    do: dgettext("examples", "Search again without leaving the empty screen.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.empty>
        <.empty_header>
          <.empty_media variant="icon"><.icon name="search" class="size-6" /></.empty_media>
          <.empty_title>{dgettext("examples", "Page not found")}</.empty_title>
          <.empty_description>
            {dgettext("examples", "Search for what you need instead.")}
          </.empty_description>
        </.empty_header>
        <.empty_content>
          <.input_group class="sm:w-3/4">
            <.input_group_addon><.icon name="search" /></.input_group_addon>
            <.input_group_input
              aria-label={dgettext("examples", "Search")}
              placeholder={dgettext("examples", "Search pages…")}
            />
          </.input_group>
        </.empty_content>
      </.empty>
    </div>
    """
  end
end
