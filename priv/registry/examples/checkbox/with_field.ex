defmodule MojaUI.Examples.Checkbox.WithField do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Checkbox
  import MojaUI.Components.Field

  def title, do: dgettext("examples", "In a field")

  def description,
    do: dgettext("examples", "Label, description and error from `field`.")

  def render(assigns) do
    assigns = assign(assigns, :errors, [dgettext("examples", "You must accept the terms.")])

    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-8">
      <.field
        :let={c}
        id={"#{@id}-news"}
        orientation="horizontal"
        label={dgettext("examples", "Send me the newsletter")}
        description={dgettext("examples", "One short email a month. Leave any time.")}
      >
        <.checkbox {c} name="news" />
      </.field>

      <.field
        :let={c}
        id={"#{@id}-terms"}
        orientation="horizontal"
        label={dgettext("examples", "Accept terms and conditions")}
        description={dgettext("examples", "You can read them at any time.")}
        errors={@errors}
      >
        <.checkbox {c} name="terms" />
      </.field>
    </div>
    """
  end
end
