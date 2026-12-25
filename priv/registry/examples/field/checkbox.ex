defmodule MojaUI.Examples.Field.Checkbox do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Checkbox

  def title, do: dgettext("examples", "Checkbox")

  def description,
    do: dgettext("examples", "Boxes with their labels beside them.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6 p-6">
      <.field
        :let={c}
        id="field-checkbox-calls"
        name="field-checkbox-calls"
        label={dgettext("examples", "Missed calls")}
        orientation="horizontal"
      >
        <.checkbox {c} />
      </.field>
      <.field
        :let={c}
        id="field-checkbox-bills"
        name="field-checkbox-bills"
        label={dgettext("examples", "Bills")}
        orientation="horizontal"
      >
        <.checkbox {c} />
      </.field>
    </div>
    """
  end
end
