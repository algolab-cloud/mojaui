defmodule MojaUI.Examples.DatePicker.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DatePicker

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Basic")

  # The example route sends a tick every second, so browser tests can check
  # that the popup stays open across a server patch.
  @impl true
  def tick?, do: true

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, value: nil, changes: 0)}

  @impl true
  def handle_event("changed", %{"value" => value}, socket) do
    {:noreply, assign(socket, value: value, changes: socket.assigns.changes + 1)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4 p-6">
      <.date_picker
        id="date-picker-basic"
        name="due"
        value={@value}
        label={dgettext("examples", "Due date")}
        on_change="changed"
        target={@myself}
        class="w-[240px]"
      />
      <span id="date-picker-basic-value" class="sr-only">{@value}</span>
      <span id="date-picker-basic-changes" class="sr-only">{@changes}</span>
      <span id="date-picker-basic-tick" class="sr-only">{@tick}</span>
    </div>
    """
  end
end
