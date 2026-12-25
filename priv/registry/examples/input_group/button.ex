defmodule MojaUI.Examples.InputGroup.Button do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.InputGroup

  def title, do: dgettext("examples", "Button")

  def description,
    do: dgettext("examples", "A button inside the box acts on what was typed.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-4">
      <.input_group>
        <.input_group_input
          name="link"
          readonly
          value="https://example.com/r/4821"
          aria-label={dgettext("examples", "Link to share")}
        />
        <.input_group_addon align="inline-end">
          <.input_group_button size="icon-xs" label={dgettext("examples", "Copy link")}><.icon name="copy" /></.input_group_button>
        </.input_group_addon>
      </.input_group>
      <.input_group>
        <.input_group_input
          name="coupon"
          aria-label={dgettext("examples", "Discount code")}
          placeholder={dgettext("examples", "Discount code")}
        />
        <.input_group_addon align="inline-end">
          <.input_group_button variant="secondary">{dgettext("examples", "Apply")}</.input_group_button>
        </.input_group_addon>
      </.input_group>
    </div>
    """
  end
end
