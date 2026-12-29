defmodule MojaUI.Examples.Alert.CustomColors do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Alert
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Success and warning colours")

  def description,
    do:
      dgettext(
        "examples",
        "A light tint with a coloured icon; the text keeps the colour of the page."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-xl gap-4 p-6">
      <.alert variant="success">
        <:icon><.icon name="circle-check" /></:icon>
        <.alert_title class="line-clamp-none">
          {dgettext("examples", "Payment received")}
        </.alert_title>
        <.alert_description>
          {dgettext("examples", "TZS 45,000 is now on your account.")}
        </.alert_description>
      </.alert>
      <.alert variant="warning">
        <:icon><.icon name="triangle-alert" /></:icon>
        <.alert_title class="line-clamp-none">
          {dgettext("examples", "Your trial ends in three days")}
        </.alert_title>
        <.alert_description>
          {dgettext("examples", "Add a way to pay to keep your numbers.")}
        </.alert_description>
      </.alert>
      <.alert variant="info">
        <:icon><.icon name="info" /></:icon>
        <.alert_title class="line-clamp-none">
          {dgettext("examples", "Scheduled maintenance on Sunday")}
        </.alert_title>
      </.alert>
    </div>
    """
  end
end
