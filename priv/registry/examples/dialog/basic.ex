defmodule MojaUI.Examples.Dialog.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Dialog
  import MojaUI.Components.Button
  import MojaUI.Components.Input
  import MojaUI.Components.Label

  def title, do: dgettext("examples", "Edit profile")

  def description,
    do: dgettext("examples", "A form over the page, closed by Cancel, Escape or the overlay.")

  def render(assigns) do
    ~H"""
    <div id={@id}>
      <.dialog id="dialog-basic">
        <.dialog_trigger for="dialog-basic" variant="outline">
          {dgettext("examples", "Edit profile")}
        </.dialog_trigger>
        <.dialog_content for="dialog-basic" class="sm:max-w-[425px]">
          <.dialog_header>
            <.dialog_title for="dialog-basic">{dgettext("examples", "Edit profile")}</.dialog_title>
            <.dialog_description for="dialog-basic">
              {dgettext("examples", "Make changes to your profile here. Click save when you're done.")}
            </.dialog_description>
          </.dialog_header>
          <div class="grid gap-4">
            <div class="grid gap-3">
              <.label for="dialog-basic-name">{dgettext("examples", "Name")}</.label>
              <.input
                id="dialog-basic-name"
                name="name"
                placeholder={dgettext("examples", "Your name")}
              />
            </div>
            <div class="grid gap-3">
              <.label for="dialog-basic-username">{dgettext("examples", "Username")}</.label>
              <.input
                id="dialog-basic-username"
                name="username"
                placeholder={dgettext("examples", "Your username")}
              />
            </div>
          </div>
          <.dialog_footer>
            <.dialog_close for="dialog-basic">
              <.button variant="outline">{dgettext("examples", "Cancel")}</.button>
            </.dialog_close>
            <.button type="submit">{dgettext("examples", "Save changes")}</.button>
          </.dialog_footer>
        </.dialog_content>
      </.dialog>
    </div>
    """
  end
end
