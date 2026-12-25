defmodule MojaUI.Examples.RadioGroup.Description do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.RadioGroup

  def title, do: dgettext("examples", "Descriptions")

  def description,
    do: dgettext("examples", "Each choice can explain itself in a second line.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.radio_group
        id={"#{@id}-delivery"}
        name="delivery"
        value="standard"
        aria-label={dgettext("examples", "Delivery")}
      >
        <:item
          value="standard"
          label={dgettext("examples", "Standard")}
          description={dgettext("examples", "Two to three days.")}
        />
        <:item
          value="same_day"
          label={dgettext("examples", "Same day")}
          description={dgettext("examples", "Order before 11:00.")}
        />
        <:item
          value="pickup"
          label={dgettext("examples", "Collect from the shop")}
          description={dgettext("examples", "Ready in one hour.")}
        />
      </.radio_group>
    </div>
    """
  end
end
