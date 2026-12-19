defmodule MojaUI.Examples.Calendar.MinMax do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Calendar

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Bounds and unavailable dates")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4 p-6">
      <p id="calendar-bounds-hint" class="max-w-sm text-sm text-muted-foreground">
        {dgettext(
          "examples",
          "Only dates from October 5 to November 20 can be chosen; weekend bookings on October 17 and 18 are full."
        )}
      </p>
      <.calendar
        id="calendar-bounds"
        value="2026-10-16"
        min="2026-10-05"
        max={~D[2026-11-20]}
        unavailable={["2026-10-17", ~D[2026-10-18]]}
        aria-describedby="calendar-bounds-hint"
        class="rounded-md border shadow-sm"
      />
    </div>
    """
  end
end
