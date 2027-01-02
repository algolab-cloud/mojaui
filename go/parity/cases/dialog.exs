defmodule Parity.Cases.Dialog do
  use Parity.Cases
  import MojaUI.Components.Button
  import MojaUI.Components.Dialog

  def cases do
    assigns = %{}

    [
      {"closed", edit(%{open: false})},
      {"open", edit(%{open: true})},
      {"no close button",
       ~H"""
       <.dialog id="d">
         <.dialog_trigger for="d" size="icon" label="Open">x</.dialog_trigger>
         <.dialog_content for="d" show_close={false}>
           <.dialog_title for="d">T</.dialog_title>
         </.dialog_content>
       </.dialog>
       """}
    ]
  end

  defp edit(assigns) do
    ~H"""
    <.dialog id="edit" open={@open} class="me-2">
      <.dialog_trigger for="edit" variant="outline">Edit profile</.dialog_trigger>
      <.dialog_content for="edit" class="sm:max-w-md">
        <.dialog_header>
          <.dialog_title for="edit">Edit profile</.dialog_title>
          <.dialog_description for="edit">Save when you are done.</.dialog_description>
        </.dialog_header>
        <p>Body</p>
        <.dialog_footer>
          <.dialog_close for="edit"><.button variant="outline">Cancel</.button></.dialog_close>
        </.dialog_footer>
      </.dialog_content>
    </.dialog>
    """
  end
end
