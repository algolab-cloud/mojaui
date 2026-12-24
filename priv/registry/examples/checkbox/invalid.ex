defmodule MojaUI.Examples.Checkbox.Invalid do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Checkbox
  import MojaUI.Components.Field

  def title, do: dgettext("examples", "Invalid")

  def description,
    do: dgettext("examples", "The box and the message show what has to be fixed.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm p-6">
      <.field
        :let={c}
        id="checkbox-invalid"
        orientation="horizontal"
        label={dgettext("examples", "Confirm the address is correct")}
        errors={[dgettext("examples", "Tick this box to continue.")]}
      >
        <.checkbox {c} name="checkbox-invalid" />
      </.field>
    </div>
    """
  end
end
