defmodule MojaUI.Examples.Calendar.Multiple do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Calendar

  def title, do: dgettext("examples", "Several days")

  def description,
    do: dgettext("examples", "Each press turns a day on or off. The value is a list of dates.")

  def mount(socket),
    do: {:ok, assign(socket, tick: 0, days: ["2026-10-06", "2026-10-08", "2026-10-13"])}

  def handle_event("changed", %{"value" => days}, socket),
    do: {:noreply, assign(socket, :days, days || [])}

  def handle_event("clear", _params, socket), do: {:noreply, assign(socket, :days, [])}

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-center gap-4 p-6">
      <.calendar
        id="calendar-multiple"
        mode="multiple"
        month="2026-10"
        value={@days}
        on_change="changed"
        target={@myself}
        class="rounded-md border shadow-sm"
      />
      <div class="flex items-center gap-4 text-sm text-muted-foreground">
        <p>
          {dgettext("examples", "Shifts this month")}:
          <span id="calendar-multiple-count" class="font-medium text-foreground tabular-nums">
            {length(@days)}
          </span>
        </p>
        <.button
          id="calendar-multiple-clear"
          variant="outline"
          size="sm"
          phx-click="clear"
          phx-target={@myself}
        >
          {dgettext("examples", "Clear all")}
        </.button>
      </div>
    </div>
    """
  end
end
