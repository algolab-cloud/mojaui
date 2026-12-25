defmodule MojaUI.Examples.InputGroup.InlineEnd do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.InputGroup

  def title, do: dgettext("examples", "Inline end")

  def description,
    do: dgettext("examples", "An addon after the text, for a unit or a status.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.input_group>
        <.input_group_input
          name="weight"
          inputmode="decimal"
          aria-label={dgettext("examples", "Weight in kilograms")}
          placeholder="0.0"
        />
        <.input_group_addon align="inline-end">
          <.input_group_text>{"kg"}</.input_group_text>
        </.input_group_addon>
      </.input_group>
    </div>
    """
  end
end
