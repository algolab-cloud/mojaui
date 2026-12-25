defmodule MojaUI.Examples.ToggleGroup.Size do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ToggleGroup

  def title, do: dgettext("examples", "Size")

  def description,
    do: dgettext("examples", "Small, default and large.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid justify-items-center gap-4">
      <.toggle_group
        :for={size <- ["sm", "default", "lg"]}
        id={"#{@id}-#{size}"}
        type="single"
        variant="outline"
        size={size}
        value="day"
        label={dgettext("examples", "Period")}
      >
        <:item value="day">{dgettext("examples", "Day")}</:item>
        <:item value="week">{dgettext("examples", "Week")}</:item>
        <:item value="month">{dgettext("examples", "Month")}</:item>
      </.toggle_group>
    </div>
    """
  end
end
