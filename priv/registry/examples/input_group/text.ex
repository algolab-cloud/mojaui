defmodule MojaUI.Examples.InputGroup.Text do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.InputGroup

  def title, do: dgettext("examples", "Text")

  def description,
    do:
      dgettext(
        "examples",
        "Fixed text such as a currency or a domain stays in the box and is not typed."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-4">
      <.input_group>
        <.input_group_addon>
          <.input_group_text>{"TZS"}</.input_group_text>
        </.input_group_addon>
        <.input_group_input
          name="price"
          inputmode="numeric"
          aria-label={dgettext("examples", "Price in shillings")}
          placeholder="0"
        />
      </.input_group>
      <.input_group>
        <.input_group_input
          name="address"
          aria-label={dgettext("examples", "Page address")}
          placeholder={dgettext("examples", "your-shop")}
        />
        <.input_group_addon align="inline-end">
          <.input_group_text>{".example.com"}</.input_group_text>
        </.input_group_addon>
      </.input_group>
    </div>
    """
  end
end
