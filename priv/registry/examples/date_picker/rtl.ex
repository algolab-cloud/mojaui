defmodule MojaUI.Examples.DatePicker.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DatePicker

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The calendar and its button follow the direction.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="flex justify-center p-6">
      <.date_picker
        id="date-picker-rtl"
        name="due"
        value="2027-03-10"
        label={dgettext("examples", "Due date")}
        class="w-60"
      />
    </div>
    """
  end
end
