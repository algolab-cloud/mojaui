defmodule MojaUI.Examples.AlertDialog.Destructive do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.AlertDialog
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Destructive")

  def description,
    do: dgettext("examples", "A red icon and a red action for deleting.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.alert_dialog id="alert-destructive">
        <.alert_dialog_trigger for="alert-destructive" variant="destructive">
          {dgettext("examples", "Delete conversation")}
        </.alert_dialog_trigger>
        <.alert_dialog_content for="alert-destructive" size="sm">
          <.alert_dialog_header>
            <div class="mx-auto mb-2 flex size-12 items-center justify-center rounded-lg bg-destructive/10 text-destructive">
              <.icon name="triangle-alert" class="size-6" />
            </div>
            <.alert_dialog_title for="alert-destructive">
              {dgettext("examples", "Delete this conversation?")}
            </.alert_dialog_title>
            <.alert_dialog_description for="alert-destructive">
              {dgettext("examples", "The messages and their files are removed for good.")}
            </.alert_dialog_description>
          </.alert_dialog_header>
          <.alert_dialog_footer>
            <.alert_dialog_cancel for="alert-destructive">
              <.button variant="outline">{dgettext("examples", "Cancel")}</.button>
            </.alert_dialog_cancel>
            <.alert_dialog_action for="alert-destructive">
              <.button variant="destructive">{dgettext("examples", "Delete")}</.button>
            </.alert_dialog_action>
          </.alert_dialog_footer>
        </.alert_dialog_content>
      </.alert_dialog>
    </div>
    """
  end
end
