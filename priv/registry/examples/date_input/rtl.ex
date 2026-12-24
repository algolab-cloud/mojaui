defmodule MojaUI.Examples.DateInput.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.DateInput
  import MojaUI.Components.Label

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The label starts on the right.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="grid w-full max-w-xs gap-2 p-6">
      <.label for="date-input-rtl">{dgettext("examples", "Delivery date")}</.label>
      <.date_input
        id="date-input-rtl"
        name="date"
        value="2027-03-10"
        label={dgettext("examples", "Delivery date")}
      />
    </div>
    """
  end
end
