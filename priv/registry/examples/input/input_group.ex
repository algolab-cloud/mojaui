defmodule MojaUI.Examples.Input.InputGroup do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.InputGroup

  def title, do: dgettext("examples", "Input group")

  def description,
    do: dgettext("examples", "Put an icon, a unit or a button inside the box.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.input_group>
        <.input_group_input
          name="q"
          aria-label={dgettext("examples", "Search orders")}
          placeholder={dgettext("examples", "Search orders")}
        />
        <.input_group_addon><.icon name="search" /></.input_group_addon>
      </.input_group>
    </div>
    """
  end
end
