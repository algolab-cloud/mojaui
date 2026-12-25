defmodule MojaUI.Examples.Tooltip.Shortcut do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.Kbd
  import MojaUI.Components.Tooltip

  def title, do: dgettext("examples", "With a keyboard shortcut")

  def description,
    do: dgettext("examples", "Name the action and show its keys.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center p-12">
      <.tooltip id={"#{@id}-tip"}>
        <.tooltip_trigger>
          <.button variant="outline" size="icon" label={dgettext("examples", "Save")}><.icon name="download" /></.button>
        </.tooltip_trigger>
        <.tooltip_content>
          {dgettext("examples", "Save")}
          <.kbd>{"Ctrl S"}</.kbd>
        </.tooltip_content>
      </.tooltip>
    </div>
    """
  end
end
