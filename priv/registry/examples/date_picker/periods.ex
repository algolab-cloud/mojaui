defmodule MojaUI.Examples.DatePicker.Periods do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DatePicker

  def title, do: dgettext("examples", "Ready-made periods")

  def description,
    do:
      dgettext(
        "examples",
        "The periods a report asks for most, counted from today, with one of your own at the end."
      )

  def mount(socket), do: {:ok, assign(socket, tick: 0, value: nil)}

  def handle_event("changed", %{"value" => value}, socket),
    do: {:noreply, assign(socket, :value, value)}

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4 p-6">
      <.date_picker
        id="date-picker-periods"
        mode="range"
        name="period"
        value={@value}
        label={dgettext("examples", "Report period")}
        periods={~w(today last_7_days last_30_days this_month last_month this_year)}
        today="2026-10-16"
        on_change="changed"
        target={@myself}
        class="w-[280px]"
      >
        <:preset value={{~D[2026-07-01], ~D[2026-09-30]}}>
          {dgettext("examples", "Third quarter")}
        </:preset>
      </.date_picker>
      <span id="date-picker-periods-value" class="sr-only">{inspect(@value)}</span>
    </div>
    """
  end
end
