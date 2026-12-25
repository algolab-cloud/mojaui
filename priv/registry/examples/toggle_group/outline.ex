defmodule MojaUI.Examples.ToggleGroup.Outline do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ToggleGroup

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Outline, in three sizes")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Joined buttons with a border.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4">
      <.toggle_group
        :for={size <- ~w(sm default lg)}
        id={"toggle-group-outline-#{size}"}
        variant="outline"
        size={size}
        value="left"
        label={dgettext("examples", "Alignment")}
      >
        <:item value="left">{dgettext("examples", "Left")}</:item>
        <:item value="center">{dgettext("examples", "Centre")}</:item>
        <:item value="right">{dgettext("examples", "Right")}</:item>
      </.toggle_group>
    </div>
    """
  end
end
