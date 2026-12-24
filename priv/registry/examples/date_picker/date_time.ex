defmodule MojaUI.Examples.DatePicker.DateTime do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DatePicker
  import MojaUI.Components.Field
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "Date and time")

  def description,
    do: dgettext("examples", "A date picker beside a native time field.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-end gap-4 p-6">
      <.field :let={c} id="date-picker-time-day" name="day" label={dgettext("examples", "Date")}>
        <.date_picker {c} placeholder={dgettext("examples", "Pick a day")} class="w-44" />
      </.field>
      <.field :let={c} id="date-picker-time-hour" name="time" label={dgettext("examples", "Time")}>
        <.input {c} type="time" value="10:30" class="w-32" />
      </.field>
    </div>
    """
  end
end
