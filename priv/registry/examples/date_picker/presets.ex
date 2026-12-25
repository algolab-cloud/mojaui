defmodule MojaUI.Examples.DatePicker.Presets do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DatePicker

  def title, do: dgettext("examples", "With presets")

  def description,
    do: dgettext("examples", "Shortcuts for the common choices.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, value: nil)}

  def handle_event("changed", %{"value" => value}, socket) do
    {:noreply, assign(socket, :value, value)}
  end

  def render(assigns) do
    assigns = assign(assigns, :today, Date.utc_today())

    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4 p-6">
      <.date_picker
        id="date-picker-presets"
        name="due"
        value={@value}
        label={dgettext("examples", "Due date")}
        show_today
        on_change="changed"
        target={@myself}
        class="w-[240px]"
      >
        <:preset value={Date.add(@today, 1)}>{dgettext("examples", "Tomorrow")}</:preset>
        <:preset value={Date.add(@today, 3)}>{dgettext("examples", "In 3 days")}</:preset>
        <:preset value={Date.add(@today, 7)}>{dgettext("examples", "In a week")}</:preset>
      </.date_picker>
      <span id="date-picker-presets-value" class="sr-only">{@value}</span>
    </div>
    """
  end
end
