defmodule Parity.Cases.AlertDialog do
  use Parity.Cases
  import MojaUI.Components.AlertDialog
  import MojaUI.Components.Button

  def cases do
    assigns = %{}

    [
      {"closed", sample(%{open: false, size: "default"})},
      {"open small", sample(%{open: true, size: "sm"})},
      {"icon trigger",
       ~H"""
       <.alert_dialog id="ad">
         <.alert_dialog_trigger for="ad" size="icon" label="Remove">x</.alert_dialog_trigger>
         <.alert_dialog_content for="ad">
           <.alert_dialog_title for="ad">Remove?</.alert_dialog_title>
         </.alert_dialog_content>
       </.alert_dialog>
       """}
    ]
  end

  defp sample(assigns) do
    ~H"""
    <.alert_dialog id="confirm" open={@open} class="me-2">
      <.alert_dialog_trigger for="confirm" variant="destructive">Delete</.alert_dialog_trigger>
      <.alert_dialog_content for="confirm" size={@size} class="p-8">
        <.alert_dialog_header>
          <.alert_dialog_title for="confirm">Delete item?</.alert_dialog_title>
          <.alert_dialog_description for="confirm">Cannot be undone.</.alert_dialog_description>
        </.alert_dialog_header>
        <.alert_dialog_footer>
          <.alert_dialog_cancel for="confirm">
            <.button variant="outline">Cancel</.button>
          </.alert_dialog_cancel>
          <.alert_dialog_action for="confirm" id="confirm-yes">
            <.button variant="destructive">Yes</.button>
          </.alert_dialog_action>
        </.alert_dialog_footer>
      </.alert_dialog_content>
    </.alert_dialog>
    """
  end
end
