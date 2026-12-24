defmodule MojaUI.Examples.Dialog.CustomClose do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Dialog
  import MojaUI.Components.Button
  import MojaUI.Components.Input

  def title, do: dgettext("examples", "Your own close button")

  def description,
    do:
      dgettext(
        "examples",
        "The corner button is turned off and a button in the footer closes it."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.dialog id="dialog-custom-close">
        <.dialog_trigger for="dialog-custom-close" variant="outline">
          {dgettext("examples", "Share link")}
        </.dialog_trigger>
        <.dialog_content for="dialog-custom-close" show_close={false} class="sm:max-w-md">
          <.dialog_header>
            <.dialog_title for="dialog-custom-close">
              {dgettext("examples", "Share link")}
            </.dialog_title>
            <.dialog_description for="dialog-custom-close">
              {dgettext("examples", "Anyone with the link can view.")}
            </.dialog_description>
          </.dialog_header>
          <.input
            readonly
            value="https://example.com/r/7Q2K"
            aria-label={dgettext("examples", "Link")}
          />
          <.dialog_footer class="sm:justify-start">
            <.dialog_close for="dialog-custom-close">
              <.button variant="secondary">{dgettext("examples", "Close")}</.button>
            </.dialog_close>
          </.dialog_footer>
        </.dialog_content>
      </.dialog>
    </div>
    """
  end
end
