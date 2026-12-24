defmodule MojaUI.Examples.Alert.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Alert
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Basic")

  def description,
    do: dgettext("examples", "A title and a short description with an icon.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-xl items-start gap-4 p-6">
      <.alert>
        <:icon><.icon name="circle-check" /></:icon>
        <.alert_title>{dgettext("examples", "Payment received")}</.alert_title>
        <.alert_description>
          {dgettext("examples", "The invoice was marked as paid and a receipt was sent.")}
        </.alert_description>
      </.alert>
      <.alert>
        <:icon><.icon name="info" /></:icon>
        <.alert_title>{dgettext("examples", "Heads up")}</.alert_title>
        <.alert_description>
          {dgettext("examples", "You can change the currency of an account in its settings.")}
        </.alert_description>
      </.alert>
    </div>
    """
  end
end
