defmodule MojaUI.Examples.Calendar.WeekNumbers do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Calendar

  def title, do: dgettext("examples", "Week numbers")

  def description,
    do: dgettext("examples", "The ISO week number stands before each week.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center p-6">
      <.calendar
        id="calendar-weeks"
        month="2026-12"
        value="2026-12-16"
        week_starts_on={1}
        show_week_numbers
        class="rounded-md border shadow-sm"
      />
    </div>
    """
  end
end
