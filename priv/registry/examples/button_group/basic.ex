defmodule MojaUI.Examples.ButtonGroup.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ButtonGroup
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Basic")

  def description,
    do: dgettext("examples", "Joined buttons for related actions.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-6 p-6">
      <.button_group id="group-basic" label={dgettext("examples", "Message actions")}>
        <.button variant="outline">{dgettext("examples", "Archive")}</.button>
        <.button variant="outline">{dgettext("examples", "Report")}</.button>
        <.button variant="outline">{dgettext("examples", "Snooze")}</.button>
      </.button_group>
      <.button_group id="group-separator" label={dgettext("examples", "Message actions")}>
        <.button variant="secondary">{dgettext("examples", "Copy")}</.button>
        <.button_group_separator />
        <.button variant="secondary">{dgettext("examples", "Paste")}</.button>
      </.button_group>
    </div>
    """
  end
end
