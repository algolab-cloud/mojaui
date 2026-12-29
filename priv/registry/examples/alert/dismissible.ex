defmodule MojaUI.Examples.Alert.Dismissible do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Alert
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Can be closed")

  def description,
    do: dgettext("examples", "The cross fades the alert away.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-lg">
      <.alert id={"#{@id}-alert"} variant="info" dismissible animate>
        <:icon><.icon name="info" /></:icon>
        <.alert_title>{dgettext("examples", "Prices change on Monday")}</.alert_title>
        <.alert_description>
          {dgettext("examples", "Orders you place today keep the old price.")}
        </.alert_description>
      </.alert>
    </div>
    """
  end
end
