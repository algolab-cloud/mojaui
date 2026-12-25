defmodule MojaUI.Examples.ToggleGroup.Spacing do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ToggleGroup

  def title, do: dgettext("examples", "Spaced")

  def description,
    do: dgettext("examples", "A gap between the buttons instead of joined edges.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center">
      <.toggle_group
        id={"#{@id}-days"}
        type="multiple"
        variant="outline"
        value={["mon", "wed"]}
        label={dgettext("examples", "Delivery days")}
        class="gap-2 [&_button]:rounded-md! [&_button]:border!"
      >
        <:item value="mon">{dgettext("examples", "Mon")}</:item>
        <:item value="wed">{dgettext("examples", "Wed")}</:item>
        <:item value="fri">{dgettext("examples", "Fri")}</:item>
      </.toggle_group>
    </div>
    """
  end
end
