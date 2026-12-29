defmodule MojaUI.Examples.Calendar.Round do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Calendar

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Round days")

  @impl MojaUIDocs.Example
  def description, do: dgettext("examples", "The days as circles, for one date and for a range.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-start gap-6 p-6">
      <.calendar
        id="calendar-round"
        value="2026-10-16"
        day_shape="round"
        class="rounded-md border shadow-sm"
      />
      <.calendar
        id="calendar-round-range"
        mode="range"
        value={["2026-10-13", "2026-10-22"]}
        day_shape="round"
        class="rounded-md border shadow-sm"
      />
    </div>
    """
  end
end
