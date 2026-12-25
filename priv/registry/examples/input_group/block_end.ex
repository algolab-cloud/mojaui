defmodule MojaUI.Examples.InputGroup.BlockEnd do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.InputGroup

  def title, do: dgettext("examples", "Block end")

  def description,
    do: dgettext("examples", "A footer row under the control, for a count and the main action.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.input_group>
        <.input_group_textarea
          name="reply"
          rows="3"
          aria-label={dgettext("examples", "Reply")}
          placeholder={dgettext("examples", "Write a reply…")}
        />
        <.input_group_addon align="block-end">
          <.input_group_text>{dgettext("examples", "Up to 160 characters")}</.input_group_text>
          <.input_group_button variant="default" size="sm" class="ms-auto">{dgettext(
            "examples",
            "Send"
          )}</.input_group_button>
        </.input_group_addon>
      </.input_group>
    </div>
    """
  end
end
