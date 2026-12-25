defmodule MojaUI.Examples.AlertDialog.Media do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.AlertDialog
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "With an icon")

  def description,
    do: dgettext("examples", "An icon above the title shows at a glance what is being asked.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.alert_dialog id="alert-media">
        <.alert_dialog_trigger for="alert-media" variant="outline">
          {dgettext("examples", "Share file")}
        </.alert_dialog_trigger>
        <.alert_dialog_content for="alert-media">
          <.alert_dialog_header>
            <div class="mb-2 flex size-12 items-center justify-center justify-self-center rounded-lg bg-muted sm:justify-self-start">
              <.icon name="file-text" class="size-6" />
            </div>
            <.alert_dialog_title for="alert-media">
              {dgettext("examples", "Share this file?")}
            </.alert_dialog_title>
            <.alert_dialog_description for="alert-media">
              {dgettext("examples", "Everyone in the team will be able to read it.")}
            </.alert_dialog_description>
          </.alert_dialog_header>
          <.alert_dialog_footer>
            <.alert_dialog_cancel for="alert-media">
              <.button variant="outline">{dgettext("examples", "Cancel")}</.button>
            </.alert_dialog_cancel>
            <.alert_dialog_action for="alert-media">
              <.button>{dgettext("examples", "Share")}</.button>
            </.alert_dialog_action>
          </.alert_dialog_footer>
        </.alert_dialog_content>
      </.alert_dialog>
    </div>
    """
  end
end
