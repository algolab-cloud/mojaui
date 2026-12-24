defmodule MojaUI.Examples.Alert.Destructive do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Alert
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Destructive")

  def description,
    do: dgettext("examples", "For something that failed and needs the person to act.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-xl items-start gap-4 p-6">
      <.alert variant="destructive">
        <:icon><.icon name="circle-alert" /></:icon>
        <.alert_title>{dgettext("examples", "Payment failed")}</.alert_title>
        <.alert_description>
          <p>{dgettext("examples", "Check the card details and try again.")}</p>
          <ul class="list-inside list-disc text-sm">
            <li>{dgettext("examples", "The card number is correct")}</li>
            <li>{dgettext("examples", "The card has not expired")}</li>
          </ul>
        </.alert_description>
      </.alert>
    </div>
    """
  end
end
