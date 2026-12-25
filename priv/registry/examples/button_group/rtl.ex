defmodule MojaUI.Examples.ButtonGroup.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.ButtonGroup

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The rounded ends follow the direction.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="flex justify-center p-6">
      <.button_group label={dgettext("examples", "Message actions")}>
        <.button variant="outline">{dgettext("examples", "Reply")}</.button>
        <.button variant="outline">{dgettext("examples", "Forward")}</.button>
        <.button variant="outline">{dgettext("examples", "Delete")}</.button>
      </.button_group>
    </div>
    """
  end
end
