defmodule MojaUI.Examples.DatePicker.Linked do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.DatePicker

  def title, do: dgettext("examples", "Two pickers that limit each other")

  def description,
    do: dgettext("examples", "The end cannot be before the start.")

  # A tick every second: the end picker stays open while the server changes
  # its earliest date.
  def tick?, do: true

  def mount(socket), do: {:ok, assign(socket, tick: 0, from: "2026-10-05", to: "2026-10-25")}

  def handle_event("range", %{"start" => from, "end" => to}, socket),
    do: {:noreply, assign(socket, from: date(from), to: date(to))}

  def handle_event("move", _params, socket), do: {:noreply, assign(socket, :from, "2026-10-20")}

  # What a form sends need not be a date.
  defp date(value) do
    case Date.from_iso8601(value) do
      {:ok, _date} -> value
      {:error, _} -> nil
    end
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4 p-6">
      <form id="linked-form" phx-change="range" phx-target={@myself} class="flex flex-wrap gap-2">
        <.date_picker
          id="linked-start"
          name="start"
          value={@from}
          max={@to}
          label={dgettext("examples", "From")}
          class="w-[240px]"
        />
        <.date_picker
          id="linked-end"
          name="end"
          value={@to}
          min={@from}
          label={dgettext("examples", "To")}
          class="w-[240px]"
        />
      </form>
      <.button
        variant="outline"
        size="sm"
        id="linked-move"
        phx-click="move"
        phx-target={@myself}
      >
        {dgettext("examples", "Start on October 20")}
      </.button>
      <p id="linked-state" data-tick={@tick} class="text-sm text-muted-foreground">{@from} {@to}</p>
    </div>
    """
  end
end
