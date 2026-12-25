defmodule MojaUI.Examples.Calendar.Presets do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Calendar
  import MojaUI.Components.Card

  def title, do: dgettext("examples", "Presets")

  def description,
    do: dgettext("examples", "Buttons under the calendar set the value on the server.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, value: nil)}

  def handle_event("changed", %{"value" => value}, socket),
    do: {:noreply, assign(socket, :value, value)}

  def handle_event("jump", %{"days" => days}, socket) do
    date = Date.add(Date.utc_today(), String.to_integer(days))
    {:noreply, assign(socket, :value, Date.to_iso8601(date))}
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center p-6">
      <.card class="w-fit gap-3 py-3">
        <.card_content class="px-3">
          <.calendar id="calendar-presets" value={@value} on_change="changed" target={@myself} />
        </.card_content>
        <.card_footer class="flex max-w-64 flex-wrap gap-2 border-t px-3 pt-3">
          <.button
            :for={
              {label, days} <- [
                {dgettext("examples", "Today"), 0},
                {dgettext("examples", "Tomorrow"), 1},
                {dgettext("examples", "In a week"), 7}
              ]
            }
            variant="outline"
            size="sm"
            phx-click="jump"
            phx-value-days={days}
            phx-target={@myself}
          >
            {label}
          </.button>
        </.card_footer>
      </.card>
    </div>
    """
  end
end
