defmodule MojaUI.Examples.Calendar.Range do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Calendar

  def title, do: dgettext("examples", "Range")

  def description,
    do:
      dgettext(
        "examples",
        "The first press starts the range and the second ends it. The server hears of it once, when it is whole."
      )

  def tick?, do: true

  def mount(socket), do: {:ok, assign(socket, tick: 0, value: {"2026-10-12", "2026-11-06"})}

  def handle_event("changed", %{"value" => value}, socket),
    do: {:noreply, assign(socket, :value, value)}

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-center gap-4 p-6">
      <.calendar
        id="calendar-range"
        mode="range"
        months={2}
        value={@value}
        on_change="changed"
        target={@myself}
        class="rounded-md border shadow-sm"
      />
      <p class="text-sm text-muted-foreground" data-tick={@tick}>
        {dgettext("examples", "Nights")}:
        <span id="calendar-range-value" class="font-medium text-foreground tabular-nums">
          {nights(@value)}
        </span>
      </p>
    </div>
    """
  end

  defp nights({from, to}), do: nights([from, to])

  defp nights([from, to]),
    do: Date.diff(Date.from_iso8601!(to), Date.from_iso8601!(from))

  defp nights(nil), do: 0
end
