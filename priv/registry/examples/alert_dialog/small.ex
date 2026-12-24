defmodule MojaUI.Examples.AlertDialog.Small do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.AlertDialog
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Small")

  def description,
    do:
      dgettext(
        "examples",
        "`size=\"sm\"` gives a narrow dialog with two equal buttons, good for a yes or no."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.alert_dialog id="alert-small">
        <.alert_dialog_trigger for="alert-small" variant="outline">
          {dgettext("examples", "Allow notifications")}
        </.alert_dialog_trigger>
        <.alert_dialog_content for="alert-small" size="sm">
          <.alert_dialog_header>
            <.alert_dialog_title for="alert-small">
              {dgettext("examples", "Allow notifications?")}
            </.alert_dialog_title>
            <.alert_dialog_description for="alert-small">
              {dgettext("examples", "We tell you when a call is waiting.")}
            </.alert_dialog_description>
          </.alert_dialog_header>
          <.alert_dialog_footer>
            <.alert_dialog_cancel for="alert-small">
              <.button variant="outline">{dgettext("examples", "Not now")}</.button>
            </.alert_dialog_cancel>
            <.alert_dialog_action for="alert-small">
              <.button>{dgettext("examples", "Allow")}</.button>
            </.alert_dialog_action>
          </.alert_dialog_footer>
        </.alert_dialog_content>
      </.alert_dialog>
    </div>
    """
  end
end
