defmodule MojaUI.Examples.Field.Group do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Input
  import MojaUI.Components.Checkbox
  import MojaUI.Components.Separator
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Field group")

  def description,
    do: dgettext("examples", "Sections of one form, divided by a line.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6 p-6">
      <.field
        :let={c}
        id="field-group-name"
        name="field-group-name"
        label={dgettext("examples", "Company name")}
      >
        <.input {c} />
      </.field>
      <.separator />
      <.field
        :let={c}
        id="field-group-mail"
        name="field-group-mail"
        label={dgettext("examples", "Email me a summary")}
        orientation="horizontal"
      >
        <.checkbox {c} />
      </.field>
      <.button type="button">{dgettext("examples", "Continue")}</.button>
    </div>
    """
  end
end
