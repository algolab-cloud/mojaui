defmodule MojaUI.Examples.Calendar.MonthYear do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Calendar

  def title, do: dgettext("examples", "Month and year")

  def description,
    do:
      dgettext(
        "examples",
        "`caption=\"dropdown\"` gives lists of months and years, for dates far away."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center p-6">
      <.calendar
        id="calendar-month-year"
        value="1994-06-14"
        caption="dropdown"
        min="1930-01-01"
        max="2012-12-31"
        class="rounded-md border shadow-sm"
      />
    </div>
    """
  end
end
