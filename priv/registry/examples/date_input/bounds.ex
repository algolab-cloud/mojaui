defmodule MojaUI.Examples.DateInput.Bounds do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DateInput
  import MojaUI.Components.Label

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Within a range")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-xs gap-2">
      <.label id={"#{@id}-delivery-label"} for={"#{@id}-delivery"}>
        {dgettext("examples", "Delivery date")}
      </.label>
      <.date_input
        id={"#{@id}-delivery"}
        name="delivery"
        min="2027-01-04"
        max="2027-03-31"
        calendar
      />
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "From 4 January to 31 March 2027.")}
      </p>
    </div>
    """
  end
end
