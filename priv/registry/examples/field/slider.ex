defmodule MojaUI.Examples.Field.Slider do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Slider

  def title, do: dgettext("examples", "Slider")

  def description,
    do: dgettext("examples", "A range with a label and help.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6 p-6">
      <.field
        :let={c}
        id="field-slider"
        name="field-slider"
        label={dgettext("examples", "Ring time")}
        description={dgettext("examples", "Seconds before the next person is rung.")}
      >
        <.slider {c} min={5} max={60} step={5} />
      </.field>
    </div>
    """
  end
end
