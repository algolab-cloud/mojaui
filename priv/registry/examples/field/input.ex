defmodule MojaUI.Examples.Field.Input do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "Input")

  def description,
    do: dgettext("examples", "A label, a text field and help under it.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6 p-6">
      <.field
        :let={c}
        id="field-input-name"
        name="field-input-name"
        label={dgettext("examples", "Full name")}
      >
        <.input {c} autocomplete="name" />
      </.field>
      <.field
        :let={c}
        id="field-input-phone"
        name="field-input-phone"
        label={dgettext("examples", "Phone number")}
        description={dgettext("examples", "We send your receipt here.")}
      >
        <.input {c} type="tel" />
      </.field>
    </div>
    """
  end
end
