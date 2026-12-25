defmodule MojaUI.Examples.InputGroup.Icon do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.InputGroup

  def title, do: dgettext("examples", "Icon")

  def description,
    do: dgettext("examples", "Icons say what the field is for, at either end.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-4">
      <.input_group>
        <.input_group_addon><.icon name="search" /></.input_group_addon>
        <.input_group_input
          name="q"
          aria-label={dgettext("examples", "Search")}
          placeholder={dgettext("examples", "Search…")}
        />
      </.input_group>
      <.input_group>
        <.input_group_addon><.icon name="phone" /></.input_group_addon>
        <.input_group_input
          name="phone"
          type="tel"
          aria-label={dgettext("examples", "Phone number")}
          placeholder={dgettext("examples", "Phone number")}
        />
        <.input_group_addon align="inline-end"><.icon name="circle-check" /></.input_group_addon>
      </.input_group>
    </div>
    """
  end
end
