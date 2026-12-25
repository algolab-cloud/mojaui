defmodule MojaUI.Examples.InputGroup.Textarea do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.InputGroup

  def title, do: dgettext("examples", "Textarea")

  def description,
    do: dgettext("examples", "A toolbar and a footer around several lines of text.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.input_group>
        <.input_group_addon align="block-start" class="border-b">
          <.input_group_text>
            <.icon name="file-text" />{dgettext("examples", "delivery-note.txt")}
          </.input_group_text>
          <.input_group_button size="icon-xs" class="ms-auto" label={dgettext("examples", "Copy")}><.icon name="copy" /></.input_group_button>
        </.input_group_addon>
        <.input_group_textarea
          name="doc"
          rows="5"
          aria-label={dgettext("examples", "Delivery note")}
          value={dgettext("examples", "Two cartons, leave at the front desk.")}
        />
        <.input_group_addon align="block-end">
          <.input_group_text>{dgettext("examples", "Line 1, column 1")}</.input_group_text>
          <.input_group_button variant="default" size="sm" class="ms-auto">{dgettext(
            "examples",
            "Save"
          )}</.input_group_button>
        </.input_group_addon>
      </.input_group>
    </div>
    """
  end
end
