defmodule MojaUI.Examples.Dialog.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Dialog
  import MojaUI.Components.Button
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "Right to left")

  def description,
    do:
      dgettext(
        "examples",
        "The title starts on the right and the close button moves to the left."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="p-6">
      <.dialog id="dialog-rtl">
        <.dialog_trigger for="dialog-rtl" variant="outline">
          {dgettext("examples", "Rename")}
        </.dialog_trigger>
        <.dialog_content for="dialog-rtl" dir="rtl">
          <.dialog_header>
            <.dialog_title for="dialog-rtl">{dgettext("examples", "Rename the file")}</.dialog_title>
            <.dialog_description for="dialog-rtl">
              {dgettext("examples", "The link stays the same.")}
            </.dialog_description>
          </.dialog_header>
          <.input name="name" value="report.pdf" aria-label={dgettext("examples", "File name")} />
          <.dialog_footer>
            <.dialog_close for="dialog-rtl">
              <.button variant="outline">{dgettext("examples", "Cancel")}</.button>
            </.dialog_close>
            <.dialog_close for="dialog-rtl" id="dialog-rtl-close-2">
              <.button>{dgettext("examples", "Save")}</.button>
            </.dialog_close>
          </.dialog_footer>
        </.dialog_content>
      </.dialog>
    </div>
    """
  end
end
