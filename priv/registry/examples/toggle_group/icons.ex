defmodule MojaUI.Examples.ToggleGroup.Icons do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ToggleGroup

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "With icons")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Icons only, each with a name.")

  # An icon-only item needs `label`, its accessible name.
  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4">
      <.toggle_group
        id="toggle-group-sort"
        variant="outline"
        value="up"
        label={dgettext("examples", "Sort order")}
      >
        <:item value="up" icon="arrow-up" label={dgettext("examples", "Sort ascending")} />
        <:item value="down" icon="arrow-down" label={dgettext("examples", "Sort descending")} />
      </.toggle_group>
      <.toggle_group
        id="toggle-group-visibility"
        type="multiple"
        value={["shown"]}
        label={dgettext("examples", "Show")}
      >
        <:item value="shown" icon="eye">{dgettext("examples", "Visible")}</:item>
        <:item value="hidden" icon="eye-off">{dgettext("examples", "Hidden")}</:item>
      </.toggle_group>
    </div>
    """
  end
end
