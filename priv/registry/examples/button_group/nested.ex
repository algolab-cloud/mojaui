defmodule MojaUI.Examples.ButtonGroup.Nested do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ButtonGroup
  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "Nested")

  def description,
    do: dgettext("examples", "Groups inside a group, with a gap between them.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.button_group id="group-nested" label={dgettext("examples", "Toolbar")}>
        <.button_group>
          <.button variant="outline" size="icon" label={dgettext("examples", "Add")}>
            <.icon name="plus" />
          </.button>
        </.button_group>
        <.button_group>
          <.input
            placeholder={dgettext("examples", "Search…")}
            aria-label={dgettext("examples", "Search")}
          />
          <.button variant="outline" size="icon" label={dgettext("examples", "Search")}>
            <.icon name="search" />
          </.button>
        </.button_group>
        <.button_group>
          <.button variant="outline" size="icon" label={dgettext("examples", "Previous")}>
            <.icon name="arrow-left" />
          </.button>
          <.button variant="outline" size="icon" label={dgettext("examples", "Next")}>
            <.icon name="arrow-right" />
          </.button>
        </.button_group>
      </.button_group>
    </div>
    """
  end
end
