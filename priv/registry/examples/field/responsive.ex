defmodule MojaUI.Examples.Field.Responsive do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "Responsive layout")

  def description,
    do:
      dgettext(
        "examples",
        "Fields sit side by side when there is room and stack when there is not."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-lg gap-6 p-6 sm:grid-cols-2">
      <.field
        :let={c}
        id="field-wide-first"
        name="field-wide-first"
        label={dgettext("examples", "First name")}
      >
        <.input {c} autocomplete="given-name" />
      </.field>
      <.field
        :let={c}
        id="field-wide-last"
        name="field-wide-last"
        label={dgettext("examples", "Last name")}
      >
        <.input {c} autocomplete="family-name" />
      </.field>
    </div>
    """
  end
end
