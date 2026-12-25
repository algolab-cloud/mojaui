defmodule MojaUI.Examples.Field.Radio do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.RadioGroup

  def title, do: dgettext("examples", "Radio group")

  def description,
    do: dgettext("examples", "One choice with a line about each.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6 p-6">
      <fieldset class="grid gap-3">
        <legend class="mb-2 text-sm font-medium">
          {dgettext("examples", "How often do you want a report?")}
        </legend>
        <.radio_group
          id="field-radio"
          name="report"
          value="week"
          aria-label={dgettext("examples", "Report frequency")}
        >
          <:item value="day" label={dgettext("examples", "Every day")} />
          <:item value="week" label={dgettext("examples", "Every week")} />
          <:item value="month" label={dgettext("examples", "Every month")} />
        </.radio_group>
      </fieldset>
    </div>
    """
  end
end
