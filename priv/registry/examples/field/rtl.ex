defmodule MojaUI.Examples.Field.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "Labels and help start on the right.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="grid w-full max-w-sm gap-6 p-6">
      <.field
        :let={c}
        id="field-rtl"
        name="field-rtl"
        label={dgettext("examples", "Email")}
        description={dgettext("examples", "We never share it.")}
      >
        <.input {c} type="email" />
      </.field>
    </div>
    """
  end
end
