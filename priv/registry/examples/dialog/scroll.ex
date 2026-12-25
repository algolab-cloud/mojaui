defmodule MojaUI.Examples.Dialog.Scroll do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Dialog
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Long content")

  def description,
    do: dgettext("examples", "A long body scrolls inside the dialog.")

  def render(assigns) do
    assigns = assign(assigns, :sections, 1..12)

    ~H"""
    <div id={@id}>
      <.dialog id="dialog-scroll">
        <.dialog_trigger for="dialog-scroll" variant="outline">
          {dgettext("examples", "Read the terms")}
        </.dialog_trigger>
        <.dialog_content for="dialog-scroll">
          <.dialog_header>
            <.dialog_title for="dialog-scroll">{dgettext("examples", "Terms of use")}</.dialog_title>
            <.dialog_description for="dialog-scroll">
              {dgettext("examples", "The text scrolls; the title and the buttons stay.")}
            </.dialog_description>
          </.dialog_header>
          <div
            id="dialog-scroll-body"
            tabindex="0"
            class="-mx-6 max-h-[50vh] overflow-y-auto px-6"
          >
            <section :for={n <- @sections} class="mb-4">
              <h3 class="mb-1 text-sm font-medium">
                {dgettext("examples", "Section %{number}", number: n)}
              </h3>
              <p class="text-sm leading-relaxed text-muted-foreground">
                {dgettext(
                  "examples",
                  "Keep your account details correct and up to date. Tell us at once if someone else uses your account. We keep a record of changes so that you can see who did what and when."
                )}
              </p>
            </section>
          </div>
          <.dialog_footer>
            <.dialog_close for="dialog-scroll">
              <.button variant="outline">{dgettext("examples", "Decline")}</.button>
            </.dialog_close>
            <.dialog_close for="dialog-scroll" id="dialog-scroll-accept">
              <.button>{dgettext("examples", "Accept")}</.button>
            </.dialog_close>
          </.dialog_footer>
        </.dialog_content>
      </.dialog>
    </div>
    """
  end
end
