defmodule MojaUI.Examples.Calendar.ServerValue do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Calendar

  def title, do: dgettext("examples", "Value set by the server")

  def description,
    do: dgettext("examples", "The server sets and reads the chosen date.")

  # The example route sends a tick every second, so browser tests can check
  # that the calendar keeps its state across server patches.
  def tick?, do: true

  def mount(socket), do: {:ok, assign(socket, tick: 0, value: "2026-10-16", changes: 0)}

  def handle_event("set", %{"date" => value}, socket) do
    {:noreply, assign(socket, :value, if(value == "", do: nil, else: value))}
  end

  # on_change: the person's choice.
  def handle_event("changed", %{"value" => value}, socket) do
    {:noreply, assign(socket, value: value, changes: socket.assigns.changes + 1)}
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4 p-6">
      <.calendar
        id="calendar-server"
        value={@value}
        month="2026-10"
        on_change="changed"
        target={@myself}
        class="rounded-md border shadow-sm"
      />
      <div class="flex flex-wrap gap-2">
        <.button
          variant="outline"
          size="sm"
          id="calendar-server-set"
          phx-click="set"
          phx-value-date="2026-10-31"
          phx-target={@myself}
        >
          {dgettext("examples", "Choose October 31")}
        </.button>
        <.button
          variant="outline"
          size="sm"
          id="calendar-server-clear"
          phx-click="set"
          phx-value-date=""
          phx-target={@myself}
        >
          {dgettext("examples", "Clear")}
        </.button>
      </div>
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Value on the server:")}
        <span id="calendar-server-value" class="font-medium text-foreground">{@value}</span>
        <span id="calendar-server-changes" class="sr-only">{@changes}</span>
        <span id="calendar-server-tick" class="sr-only">{@tick}</span>
      </p>
    </div>
    """
  end
end
