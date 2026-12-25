defmodule MojaUI.Examples.InputGroup.BlockStart do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.InputGroup

  def title, do: dgettext("examples", "Block start")

  def description,
    do: dgettext("examples", "An addon on its own row above the control.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <.input_group>
        <.input_group_addon align="block-start">
          <.input_group_text>{dgettext("examples", "Full name")}</.input_group_text>
        </.input_group_addon>
        <.input_group_input
          name="name"
          aria-label={dgettext("examples", "Full name")}
          placeholder={dgettext("examples", "As it is on your ID")}
        />
      </.input_group>
      <.input_group>
        <.input_group_addon align="block-start">
          <.input_group_text>{dgettext("examples", "Note to the driver")}</.input_group_text>
        </.input_group_addon>
        <.input_group_textarea
          name="note"
          rows="3"
          aria-label={dgettext("examples", "Note to the driver")}
          placeholder={dgettext("examples", "Gate, floor or landmark")}
        />
      </.input_group>
    </div>
    """
  end
end
