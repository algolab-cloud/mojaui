defmodule MojaUI.Examples.DatePicker.ServerValue do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.DatePicker

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Value set by the server")

  # The example route sends a tick every second, so browser tests can check
  # that the popup stays open across server patches.
  @impl true
  def tick?, do: true

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, value: "2026-10-16", changes: 0)}

  @impl true
  def handle_event("set", %{"date" => value}, socket) do
    {:noreply, assign(socket, :value, if(value == "", do: nil, else: value))}
  end

  # on_change: the person's choice.
  def handle_event("changed", %{"value" => value}, socket) do
    {:noreply, assign(socket, value: value, changes: socket.assigns.changes + 1)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4 p-6">
      <.date_picker
        id="date-picker-server"
        name="due"
        value={@value}
        label={dgettext("examples", "Due date")}
        on_change="changed"
        target={@myself}
        class="w-[240px]"
      />
      <div class="flex flex-wrap gap-2">
        <.button
          variant="outline"
          size="sm"
          id="date-picker-server-set"
          phx-click="set"
          phx-value-date="2026-10-31"
          phx-target={@myself}
        >
          {dgettext("examples", "Choose October 31")}
        </.button>
        <.button
          variant="outline"
          size="sm"
          id="date-picker-server-december"
          phx-click="set"
          phx-value-date="2026-12-05"
          phx-target={@myself}
        >
          {dgettext("examples", "Choose December 5")}
        </.button>
        <.button
          variant="outline"
          size="sm"
          id="date-picker-server-clear"
          phx-click="set"
          phx-value-date=""
          phx-target={@myself}
        >
          {dgettext("examples", "Clear")}
        </.button>
      </div>
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Value on the server:")}
        <span id="date-picker-server-value" class="font-medium text-foreground">{@value}</span>
        <span id="date-picker-server-changes" class="sr-only">{@changes}</span>
        <span id="date-picker-server-tick" class="sr-only">{@tick}</span>
      </p>
    </div>
    """
  end
end
