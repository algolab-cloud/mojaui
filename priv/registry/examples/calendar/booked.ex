defmodule MojaUI.Examples.Calendar.Booked do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Calendar

  def title, do: dgettext("examples", "Booked days")

  def description,
    do:
      dgettext(
        "examples",
        "`unavailable` lists days that are shown struck through and cannot be chosen."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center p-6">
      <.calendar
        id="calendar-booked"
        month="2027-03"
        value="2027-03-10"
        unavailable={["2027-03-15", "2027-03-16", "2027-03-17", "2027-03-22", "2027-03-23"]}
        class="rounded-md border shadow-sm"
      />
    </div>
    """
  end
end
