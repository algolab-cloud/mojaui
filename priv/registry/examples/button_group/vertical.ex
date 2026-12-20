defmodule MojaUI.Examples.ButtonGroup.Vertical do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ButtonGroup
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  @impl true
  def title, do: dgettext("examples", "Vertical")

  @impl true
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
