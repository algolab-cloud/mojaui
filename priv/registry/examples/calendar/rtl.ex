defmodule MojaUI.Examples.Calendar.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Calendar

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The week runs from right to left.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="flex justify-center p-6">
      <.calendar
        id="calendar-rtl"
        month="2027-03"
        value="2027-03-10"
        class="rounded-md border shadow-sm"
      />
    </div>
    """
  end
end
