defmodule MojaUI.Examples.Checkbox.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Checkbox
  import MojaUI.Components.Field

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The box leads from the right.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="w-full max-w-sm p-6">
      <.field
        :let={c}
        id="checkbox-rtl"
        orientation="horizontal"
        label={dgettext("examples", "Remember me")}
        description={dgettext("examples", "Stay signed in on this device.")}
      >
        <.checkbox {c} name="checkbox-rtl" />
      </.field>
    </div>
    """
  end
end
