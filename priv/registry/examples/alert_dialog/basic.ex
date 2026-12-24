defmodule MojaUI.Examples.AlertDialog.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.AlertDialog
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Confirm a deletion")

  def description,
    do:
      dgettext("examples", "Asks before something that cannot be undone. Focus starts on Cancel.")

  def render(assigns) do
    ~H"""
    <div id={@id}>
      <.alert_dialog id="alert-basic">
        <.alert_dialog_trigger for="alert-basic" variant="outline">
          {dgettext("examples", "Delete account")}
        </.alert_dialog_trigger>
        <.alert_dialog_content for="alert-basic">
          <.alert_dialog_header>
            <.alert_dialog_title for="alert-basic">
              {dgettext("examples", "Are you absolutely sure?")}
            </.alert_dialog_title>
            <.alert_dialog_description for="alert-basic">
              {dgettext(
                "examples",
                "This action cannot be undone. This will permanently delete your account and remove your data from our servers."
              )}
            </.alert_dialog_description>
          </.alert_dialog_header>
          <.alert_dialog_footer>
            <.alert_dialog_cancel for="alert-basic">
              <.button variant="outline">{dgettext("examples", "Cancel")}</.button>
            </.alert_dialog_cancel>
            <.alert_dialog_action for="alert-basic">
              <.button variant="destructive">{dgettext("examples", "Delete")}</.button>
            </.alert_dialog_action>
          </.alert_dialog_footer>
        </.alert_dialog_content>
      </.alert_dialog>
    </div>
    """
  end
end
