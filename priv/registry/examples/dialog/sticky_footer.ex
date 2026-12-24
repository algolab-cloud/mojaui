defmodule MojaUI.Examples.Dialog.StickyFooter do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Dialog
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Sticky footer")

  def description,
    do: dgettext("examples", "The body scrolls while the actions stay in view.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <.dialog id="dialog-sticky-footer">
        <.dialog_trigger for="dialog-sticky-footer" variant="outline">
          {dgettext("examples", "Terms of service")}
        </.dialog_trigger>
        <.dialog_content for="dialog-sticky-footer">
          <.dialog_header>
            <.dialog_title for="dialog-sticky-footer">
              {dgettext("examples", "Terms of service")}
            </.dialog_title>
            <.dialog_description for="dialog-sticky-footer">
              {dgettext("examples", "Read them before you continue.")}
            </.dialog_description>
          </.dialog_header>
          <div
            class="max-h-60 overflow-y-auto text-sm"
            tabindex="0"
            role="region"
            aria-label={dgettext("examples", "Terms")}
          >
            <p :for={n <- 1..8} class="mb-3">
              {dgettext(
                "examples",
                "Clause %{n}. Your data stays yours, and you may export or delete it at any time.",
                n: n
              )}
            </p>
          </div>
          <.dialog_footer>
            <.dialog_close for="dialog-sticky-footer">
              <.button variant="outline">{dgettext("examples", "Decline")}</.button>
            </.dialog_close>
            <.dialog_close for="dialog-sticky-footer" id="dialog-sticky-footer-close-2">
              <.button>{dgettext("examples", "Accept")}</.button>
            </.dialog_close>
          </.dialog_footer>
        </.dialog_content>
      </.dialog>
    </div>
    """
  end
end
