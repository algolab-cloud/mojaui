defmodule MojaUI.Examples.ToggleGroup.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ToggleGroup

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The first item is on the right.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="flex justify-center">
      <.toggle_group
        id={"#{@id}-align"}
        type="single"
        variant="outline"
        value="one"
        label="العرض"
      >
        <:item value="one">{"يوم"}</:item>
        <:item value="two">{"أسبوع"}</:item>
      </.toggle_group>
    </div>
    """
  end
end
