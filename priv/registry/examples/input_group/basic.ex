defmodule MojaUI.Examples.InputGroup.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.InputGroup

  def title, do: dgettext("examples", "Input group")

  def description,
    do: dgettext("examples", "Addons with an icon, text and a button around one input.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <.input_group>
        <.input_group_addon>
          <.icon name="search" />
        </.input_group_addon>
        <.input_group_input
          id={"#{@id}-search"}
          aria-label={dgettext("examples", "Search")}
          placeholder={dgettext("examples", "Search…")}
        />
        <.input_group_addon align="inline-end">
          <.input_group_text>{dgettext("examples", "12 results")}</.input_group_text>
        </.input_group_addon>
      </.input_group>

      <.input_group>
        <.input_group_addon>
          <.input_group_text>{"https://"}</.input_group_text>
        </.input_group_addon>
        <.input_group_input
          id={"#{@id}-site"}
          aria-label={dgettext("examples", "Website")}
          placeholder="example.com"
        />
        <.input_group_addon align="inline-end">
          <.input_group_text>{".com"}</.input_group_text>
        </.input_group_addon>
      </.input_group>
    </div>
    """
  end
end
