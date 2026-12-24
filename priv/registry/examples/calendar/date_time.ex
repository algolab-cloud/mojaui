defmodule MojaUI.Examples.Calendar.DateTime do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Calendar
  import MojaUI.Components.Card
  import MojaUI.Components.Field
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "Date and time")

  def description,
    do: dgettext("examples", "A day from the calendar and a time from a native time field.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center p-6">
      <.card class="w-fit gap-3 py-3">
        <.card_content class="px-3">
          <.calendar id="calendar-date-time" />
        </.card_content>
        <.card_footer class="grid gap-3 border-t px-3 pt-3">
          <.field
            :let={c}
            id="calendar-date-time-start"
            name="start"
            label={dgettext("examples", "Starts at")}
          >
            <.input {c} type="time" value="09:00" />
          </.field>
          <.field
            :let={c}
            id="calendar-date-time-end"
            name="end"
            label={dgettext("examples", "Ends at")}
          >
            <.input {c} type="time" value="11:00" />
          </.field>
        </.card_footer>
      </.card>
    </div>
    """
  end
end
