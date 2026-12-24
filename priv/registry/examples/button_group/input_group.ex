defmodule MojaUI.Examples.ButtonGroup.InputGroup do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.ButtonGroup
  import MojaUI.Components.Icon
  import MojaUI.Components.InputGroup

  def title, do: dgettext("examples", "With an input group")

  def description,
    do: dgettext("examples", "A field with an icon inside, joined to buttons.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm p-6">
      <.button_group class="w-full" label={dgettext("examples", "Search contacts")}>
        <.input_group>
          <.input_group_addon><.icon name="search" /></.input_group_addon>
          <.input_group_input
            aria-label={dgettext("examples", "Search contacts")}
            placeholder={dgettext("examples", "Name or number")}
          />
        </.input_group>
        <.button variant="outline">{dgettext("examples", "Search")}</.button>
      </.button_group>
    </div>
    """
  end
end
