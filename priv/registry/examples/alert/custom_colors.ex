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
        "The theme's success, warning and info tokens colour an alert through class."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-xl gap-4 p-6">
      <.alert class="border-success/40 bg-success/10">
        <:icon><.icon name="circle-check" /></:icon>
        <.alert_title class="line-clamp-none">
          {dgettext("examples", "Payment received")}
        </.alert_title>
        <.alert_description class="text-foreground">
          {dgettext("examples", "TZS 45,000 is now on your account.")}
        </.alert_description>
      </.alert>
      <.alert class="border-warning/50 bg-warning/10 [&>svg]:text-warning">
        <:icon><.icon name="triangle-alert" /></:icon>
        <.alert_title class="line-clamp-none">
          {dgettext("examples", "Your trial ends in three days")}
        </.alert_title>
        <.alert_description class="text-foreground">
          {dgettext("examples", "Add a way to pay to keep your numbers.")}
        </.alert_description>
      </.alert>
      <.alert class="border-info/40 bg-info/10 [&>svg]:text-info">
        <:icon><.icon name="info" /></:icon>
        <.alert_title class="line-clamp-none">
          {dgettext("examples", "Scheduled maintenance on Sunday")}
        </.alert_title>
      </.alert>
    </div>
    """
  end
end
