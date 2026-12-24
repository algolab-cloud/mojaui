defmodule MojaUI.Examples.Switch.WithField do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Field
  import MojaUI.Components.Switch

  def title, do: dgettext("examples", "In a field")

  def description,
    do: dgettext("examples", "In a field with help text and an error.")

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :errors, [dgettext("examples", "Turn this on to continue.")])

    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-8">
      <.field
        :let={c}
        id={"#{@id}-alerts"}
        orientation="horizontal"
        label={dgettext("examples", "Security alerts")}
        description={dgettext("examples", "Get an email when someone signs in.")}
      >
        <.switch {c} name="alerts" checked />
      </.field>

      <.field
        :let={c}
        id={"#{@id}-consent"}
        orientation="horizontal"
        label={dgettext("examples", "Share usage data")}
        description={dgettext("examples", "It helps us fix problems sooner.")}
        errors={@errors}
      >
        <.switch {c} name="consent" />
      </.field>
    </div>
    """
  end
end
