defmodule MojaUI.Examples.Calendar.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Calendar

  def title, do: dgettext("examples", "Basic")

  def description,
    do: dgettext("examples", "One month to choose a date from.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, value: "2026-10-16")}

  def handle_event("changed", %{"value" => value}, socket) do
    {:noreply, assign(socket, :value, value)}
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4 p-6">
      <.calendar
        id="calendar-basic"
        value={@value}
        on_change="changed"
        target={@myself}
        class="rounded-md border shadow-sm"
      />
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Due date")}:
        <span id="calendar-basic-value" class="font-medium text-foreground">{@value}</span>
      </p>
    </div>
    """
  end
end
