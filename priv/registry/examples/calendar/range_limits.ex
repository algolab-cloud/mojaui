defmodule MojaUI.Examples.Calendar.RangeLimits do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Calendar

  def title, do: dgettext("examples", "Range with limits")

  def description,
    do:
      dgettext(
        "examples",
        "A stay of 2 to 7 days that cannot run over the days that are already booked."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center p-6">
      <.calendar
        id="calendar-limits"
        mode="range"
        month="2027-03"
        value={Date.range(~D[2027-03-09], ~D[2027-03-12])}
        min_days={2}
        max_days={7}
        unavailable={[Date.range(~D[2027-03-15], ~D[2027-03-17]), "2027-03-26"]}
        class="rounded-md border shadow-sm"
      />
    </div>
    """
  end
end
