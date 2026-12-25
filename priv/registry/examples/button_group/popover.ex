defmodule MojaUI.Examples.ButtonGroup.Popover do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.ButtonGroup
  import MojaUI.Components.Icon
  import MojaUI.Components.Popover

  def title, do: dgettext("examples", "With a popover")

  def description,
    do: dgettext("examples", "The second button opens more settings beside it.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center p-6">
      <.button_group label={dgettext("examples", "Call actions")}>
        <.button variant="outline"><.icon name="phone" />{dgettext("examples", "Call")}</.button>
        <.popover id="group-popover">
          <.popover_trigger
            for="group-popover"
            variant="outline"
            size="icon"
            label={dgettext("examples", "Call options")}
          >
            <.icon name="chevron-down" />
          </.popover_trigger>
          <.popover_content for="group-popover" align="end" class="w-64 text-sm">
            {dgettext("examples", "Calls go out from your company number.")}
          </.popover_content>
        </.popover>
      </.button_group>
    </div>
    """
  end
end
