defmodule MojaUI.Examples.InputGroup.Kbd do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.InputGroup
  import MojaUI.Components.Kbd

  def title, do: dgettext("examples", "Keyboard hint")

  def description,
    do: dgettext("examples", "Show the shortcut that moves focus here.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.input_group>
        <.input_group_addon><.icon name="search" /></.input_group_addon>
        <.input_group_input
          name="docs"
          aria-label={dgettext("examples", "Search the help pages")}
          placeholder={dgettext("examples", "Search the help pages")}
        />
        <.input_group_addon align="inline-end">
          <.kbd>{"Ctrl K"}</.kbd>
        </.input_group_addon>
      </.input_group>
    </div>
    """
  end
end
