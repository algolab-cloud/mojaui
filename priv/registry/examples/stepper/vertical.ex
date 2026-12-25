defmodule MojaUI.Examples.Stepper.Vertical do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Stepper

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Down the page")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Steps down the page with a line of help each.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm">
      <.stepper
        id="stepper-vertical"
        orientation="vertical"
        value={3}
        label={dgettext("examples", "Delivery")}
      >
        <:step
          label={dgettext("examples", "Order received")}
          description={dgettext("examples", "Monday, 09:12")}
        />
        <:step
          label={dgettext("examples", "Packed")}
          description={dgettext("examples", "Monday, 11:40")}
        />
        <:step
          label={dgettext("examples", "On the way")}
          description={dgettext("examples", "The rider has left the shop.")}
        />
        <:step label={dgettext("examples", "Delivered")} />
      </.stepper>
    </div>
    """
  end
end
