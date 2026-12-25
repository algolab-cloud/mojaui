defmodule MojaUI.Examples.AlertDialog.SmallMedia do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.AlertDialog
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Small with an icon")

  def description,
    do: dgettext("examples", "The narrow dialog with a centred icon.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.alert_dialog id="alert-small-media">
        <.alert_dialog_trigger for="alert-small-media" variant="outline">
          {dgettext("examples", "Sign out")}
        </.alert_dialog_trigger>
        <.alert_dialog_content for="alert-small-media" size="sm">
          <.alert_dialog_header>
            <div class="mx-auto mb-2 flex size-12 items-center justify-center rounded-lg bg-muted">
              <.icon name="log-out" class="size-6" />
            </div>
            <.alert_dialog_title for="alert-small-media">
              {dgettext("examples", "Sign out?")}
            </.alert_dialog_title>
            <.alert_dialog_description for="alert-small-media">
              {dgettext("examples", "You will need your password to come back.")}
            </.alert_dialog_description>
          </.alert_dialog_header>
          <.alert_dialog_footer>
            <.alert_dialog_cancel for="alert-small-media">
              <.button variant="outline">{dgettext("examples", "Stay")}</.button>
            </.alert_dialog_cancel>
            <.alert_dialog_action for="alert-small-media">
              <.button>{dgettext("examples", "Sign out")}</.button>
            </.alert_dialog_action>
          </.alert_dialog_footer>
        </.alert_dialog_content>
      </.alert_dialog>
    </div>
    """
  end
end
