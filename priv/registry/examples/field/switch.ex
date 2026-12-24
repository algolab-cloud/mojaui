defmodule MojaUI.Examples.Field.Switch do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Switch

  def title, do: dgettext("examples", "Switch")

  def description,
    do: dgettext("examples", "A setting that takes effect at once, with its explanation.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6 p-6">
      <.field
        :let={c}
        id="field-switch"
        name="field-switch"
        label={dgettext("examples", "Night mode for calls")}
        description={dgettext("examples", "Send callers to voicemail after 18:00.")}
        orientation="horizontal"
      >
        <.switch {c} checked />
      </.field>
    </div>
    """
  end
end
