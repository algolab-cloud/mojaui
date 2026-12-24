defmodule MojaUI.Examples.Button.ButtonGroup do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.ButtonGroup
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Button group")

  def description,
    do: dgettext("examples", "Related actions joined into one control.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center justify-center gap-3 p-6">
      <.button_group label={dgettext("examples", "Message actions")}>
        <.button variant="outline">{dgettext("examples", "Reply")}</.button>
        <.button variant="outline">{dgettext("examples", "Forward")}</.button>
        <.button variant="outline" size="icon" label={dgettext("examples", "More options")}><.icon name="ellipsis" /></.button>
      </.button_group>
    </div>
    """
  end
end
