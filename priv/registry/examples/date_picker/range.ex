defmodule MojaUI.Examples.DatePicker.Range do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.DatePicker

  def title, do: dgettext("examples", "Range")

  def description,
    do:
      dgettext(
        "examples",
        "A first and a last day from two months. The popup closes when the last day is chosen."
      )

  def tick?, do: true

  def mount(socket), do: {:ok, assign(socket, tick: 0, value: {~D[2026-10-12], ~D[2026-10-16]})}

  def handle_event("changed", %{"value" => value}, socket),
    do: {:noreply, assign(socket, :value, value)}

  def handle_event("extend", _params, socket),
    do: {:noreply, assign(socket, :value, {~D[2026-10-12], ~D[2026-11-02]})}

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4 p-6" data-tick={@tick}>
      <div class="flex flex-wrap items-center gap-2">
        <.date_picker
          id="date-picker-range"
          mode="range"
          name="stay"
          value={@value}
          label={dgettext("examples", "Dates of the stay")}
          on_change="changed"
          target={@myself}
          class="w-[280px]"
        />
        <.button
          id="date-picker-range-extend"
          variant="outline"
          phx-click="extend"
          phx-target={@myself}
        >
          {dgettext("examples", "Stay until November 2")}
        </.button>
      </div>
      <span id="date-picker-range-value" class="sr-only">{inspect(@value)}</span>
    </div>
    """
  end
end
