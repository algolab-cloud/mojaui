defmodule MojaUI.Examples.Dialog.NoClose do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Dialog

  def title, do: dgettext("examples", "No close button")

  def description,
    do: dgettext("examples", "Without the corner button, Escape and the overlay still close it.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.dialog id="dialog-no-close">
        <.dialog_trigger for="dialog-no-close" variant="outline">
          {dgettext("examples", "What changed")}
        </.dialog_trigger>
        <.dialog_content for="dialog-no-close" show_close={false}>
          <.dialog_header>
            <.dialog_title for="dialog-no-close">
              {dgettext("examples", "What changed")}
            </.dialog_title>
            <.dialog_description for="dialog-no-close">
              {dgettext("examples", "Calls can now be moved to a colleague with one press.")}
            </.dialog_description>
          </.dialog_header>
        </.dialog_content>
      </.dialog>
    </div>
    """
  end
end
