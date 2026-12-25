defmodule MojaUI.Examples.AlertDialog.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.AlertDialog
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Right to left")

  def description,
    do:
      dgettext(
        "examples",
        "The text starts on the right and the buttons take the mirrored order."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="p-6">
      <.alert_dialog id="alert-rtl">
        <.alert_dialog_trigger for="alert-rtl" variant="outline">
          {dgettext("examples", "Cancel the order")}
        </.alert_dialog_trigger>
        <.alert_dialog_content for="alert-rtl" dir="rtl">
          <.alert_dialog_header>
            <.alert_dialog_title for="alert-rtl">
              {dgettext("examples", "Cancel the order?")}
            </.alert_dialog_title>
            <.alert_dialog_description for="alert-rtl">
              {dgettext("examples", "The kitchen has not started on it yet.")}
            </.alert_dialog_description>
          </.alert_dialog_header>
          <.alert_dialog_footer>
            <.alert_dialog_cancel for="alert-rtl">
              <.button variant="outline">{dgettext("examples", "Keep it")}</.button>
            </.alert_dialog_cancel>
            <.alert_dialog_action for="alert-rtl">
              <.button>{dgettext("examples", "Cancel the order")}</.button>
            </.alert_dialog_action>
          </.alert_dialog_footer>
        </.alert_dialog_content>
      </.alert_dialog>
    </div>
    """
  end
end
