defmodule MojaUI.Examples.RadioGroup.Horizontal do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.RadioGroup

  def title, do: dgettext("examples", "Horizontal")

  def description,
    do: dgettext("examples", "Items side by side.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md">
      <.radio_group
        id={"#{@id}-size"}
        name="size"
        value="m"
        orientation="horizontal"
        aria-label={dgettext("examples", "Size")}
      >
        <:item value="s" label={dgettext("examples", "Small")} />
        <:item value="m" label={dgettext("examples", "Medium")} />
        <:item value="l" label={dgettext("examples", "Large")} />
      </.radio_group>
    </div>
    """
  end
end
