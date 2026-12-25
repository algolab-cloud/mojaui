defmodule MojaUI.Examples.InputGroup.Disabled do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.InputGroup

  def title, do: dgettext("examples", "Disabled")

  def description,
    do: dgettext("examples", "A disabled group dims the input and its addons together.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <.input_group disabled>
        <.input_group_addon>
          <.icon name="search" />
        </.input_group_addon>
        <.input_group_input
          id={"#{@id}-search"}
          disabled
          aria-label={dgettext("examples", "Search")}
          placeholder={dgettext("examples", "Search…")}
        />
        <.input_group_addon align="inline-end">
          <.input_group_button disabled>{dgettext("examples", "Go")}</.input_group_button>
        </.input_group_addon>
      </.input_group>
    </div>
    """
  end
end
