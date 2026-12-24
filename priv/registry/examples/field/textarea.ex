defmodule MojaUI.Examples.Field.Textarea do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Textarea

  def title, do: dgettext("examples", "Textarea")

  def description,
    do: dgettext("examples", "For more than a line.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6 p-6">
      <.field
        :let={c}
        id="field-textarea"
        name="field-textarea"
        label={dgettext("examples", "What happened?")}
        description={dgettext("examples", "A few sentences are enough.")}
      >
        <.textarea {c} rows="4" />
      </.field>
    </div>
    """
  end
end
