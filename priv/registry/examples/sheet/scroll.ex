defmodule MojaUI.Examples.Sheet.Scroll do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Sheet
  import MojaUI.Components.Button

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Long content")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "Long content scrolls between a fixed head and foot.")

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :sections, 1..12)

    ~H"""
    <div id={@id}>
      <.sheet id="sheet-scroll">
        <.sheet_trigger for="sheet-scroll" variant="outline">
          {dgettext("examples", "Read the terms")}
        </.sheet_trigger>
        <.sheet_content for="sheet-scroll">
          <.sheet_header>
            <.sheet_title for="sheet-scroll">{dgettext("examples", "Terms of use")}</.sheet_title>
            <.sheet_description for="sheet-scroll">
              {dgettext("examples", "The text scrolls; the title and the buttons stay.")}
            </.sheet_description>
          </.sheet_header>
          <div id="sheet-scroll-body" tabindex="0" class="min-h-0 flex-1 overflow-y-auto px-4">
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
          <.sheet_footer>
            <.sheet_close for="sheet-scroll" id="sheet-scroll-accept">
              <.button class="w-full">{dgettext("examples", "Accept")}</.button>
            </.sheet_close>
            <.sheet_close for="sheet-scroll">
              <.button variant="outline" class="w-full">{dgettext("examples", "Decline")}</.button>
            </.sheet_close>
          </.sheet_footer>
        </.sheet_content>
      </.sheet>
    </div>
    """
  end
end
