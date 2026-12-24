defmodule MojaUI.Examples.Alert.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Alert
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The icon moves to the right and the text follows.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="w-full max-w-xl p-6">
      <.alert>
        <:icon><.icon name="circle-check" /></:icon>
        <.alert_title>{dgettext("examples", "Changes saved")}</.alert_title>
        <.alert_description>{dgettext("examples", "Your profile is up to date.")}</.alert_description>
      </.alert>
    </div>
    """
  end
end
