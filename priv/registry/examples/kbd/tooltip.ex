defmodule MojaUI.Examples.Kbd.Tooltip do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.Kbd
  import MojaUI.Components.Tooltip

  def title, do: dgettext("examples", "Tooltip")

  def description,
    do: dgettext("examples", "A tooltip can name an action and its shortcut.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center p-12">
      <.tooltip id={"#{@id}-tip"}>
        <.tooltip_trigger>
          <.button size="icon" variant="outline" label={dgettext("examples", "Copy")}><.icon name="copy" /></.button>
        </.tooltip_trigger>
        <.tooltip_content>
          {dgettext("examples", "Copy")}
          <.kbd>{"Ctrl C"}</.kbd>
        </.tooltip_content>
      </.tooltip>
    </div>
    """
  end
end
