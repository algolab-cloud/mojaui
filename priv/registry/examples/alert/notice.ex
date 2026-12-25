defmodule MojaUI.Examples.Alert.Notice do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Alert
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Notice")

  def description,
    do: dgettext("examples", "A title alone, a description alone, and a destructive title.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-xl items-start gap-4 p-6">
      <.alert>
        <.alert_title>{dgettext("examples", "Profile saved.")}</.alert_title>
      </.alert>
      <.alert>
        <:icon><.icon name="triangle-alert" /></:icon>
        <.alert_description>
          {dgettext("examples", "Your changes are kept on this device until you are online.")}
        </.alert_description>
      </.alert>
      <.alert variant="destructive">
        <.alert_title>{dgettext("examples", "The file could not be uploaded.")}</.alert_title>
      </.alert>
    </div>
    """
  end
end
