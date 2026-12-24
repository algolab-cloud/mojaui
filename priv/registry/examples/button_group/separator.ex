defmodule MojaUI.Examples.ButtonGroup.Separator do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.ButtonGroup

  def title, do: dgettext("examples", "Separator")

  def description,
    do:
      dgettext(
        "examples",
        "`button_group_separator` divides buttons that have no border of their own."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center p-6">
      <.button_group label={dgettext("examples", "Clipboard")}>
        <.button variant="secondary" size="sm">{dgettext("examples", "Copy")}</.button>
        <.button_group_separator />
        <.button variant="secondary" size="sm">{dgettext("examples", "Paste")}</.button>
      </.button_group>
    </div>
    """
  end
end
