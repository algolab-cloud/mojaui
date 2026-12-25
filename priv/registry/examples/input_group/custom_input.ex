defmodule MojaUI.Examples.InputGroup.CustomInput do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.InputGroup

  def title, do: dgettext("examples", "Auto-growing text")

  def description,
    do:
      dgettext(
        "examples",
        "The textarea grows with what you type in browsers that support field-sizing."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.input_group>
        <.input_group_textarea
          name="message"
          class="field-sizing-content min-h-16"
          aria-label={dgettext("examples", "Message")}
          placeholder={dgettext("examples", "Type and watch it grow…")}
        />
        <.input_group_addon align="block-end">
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
