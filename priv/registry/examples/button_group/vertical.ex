defmodule MojaUI.Examples.ButtonGroup.Vertical do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ButtonGroup
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Vertical")

  def description,
    do: dgettext("examples", "`orientation=\"vertical\"` stacks the buttons.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.button_group
        id="group-vertical"
        orientation="vertical"
        label={dgettext("examples", "Zoom")}
        class="h-fit"
      >
        <.button variant="outline" size="icon" label={dgettext("examples", "Zoom in")}>
          <.icon name="plus" />
        </.button>
        <.button variant="outline" size="icon" label={dgettext("examples", "Zoom out")}>
          <.icon name="minus" />
        </.button>
      </.button_group>
    </div>
    """
  end
end
