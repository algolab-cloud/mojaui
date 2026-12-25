defmodule MojaUI.Examples.Alert.Action do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Alert
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "With an action")

  def description,
    do: dgettext("examples", "A button at the end of the alert, placed with utility classes.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-xl gap-4 p-6">
      <.alert class="relative pe-28">
        <:icon><.icon name="info" /></:icon>
        <.alert_title class="line-clamp-none">
          {dgettext("examples", "A new version is ready")}
        </.alert_title>
        <.alert_description>
          {dgettext("examples", "Reload to get the latest changes.")}
        </.alert_description>
        <div class="absolute end-3 top-3">
          <.button size="sm" variant="outline">{dgettext("examples", "Reload")}</.button>
        </div>
      </.alert>
    </div>
    """
  end
end
