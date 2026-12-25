defmodule MojaUI.Examples.DatePicker.DateTime do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DatePicker
  import MojaUI.Components.Field

  def title, do: dgettext("examples", "Date and time")

  def description,
    do: dgettext("examples", "One value for the day and the time, as a NaiveDateTime takes it.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, value: "2026-10-16T14:30")}

  def handle_event("changed", %{"value" => value}, socket),
    do: {:noreply, assign(socket, :value, value)}

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-4 p-6">
      <.field :let={c} id="date-picker-time" name="at" label={dgettext("examples", "Delivery")}>
        <.date_picker
          {c}
          time
          value={@value}
          on_change="changed"
          target={@myself}
          class="w-[260px]"
        />
      </.field>
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Sent to the server")}:
        <code id="date-picker-time-value" class="font-mono text-foreground">{@value}</code>
      </p>
    </div>
    """
  end
end
