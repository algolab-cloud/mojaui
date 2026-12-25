defmodule MojaUI.Examples.Sheet.Sides do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Sheet
  import MojaUI.Components.Button

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Sides")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "It can come from any of the four sides.")

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns, :sides, [
        {"start", dgettext("examples", "Start"), dgettext("examples", "From the start edge")},
        {"end", dgettext("examples", "End"), dgettext("examples", "From the end edge")},
        {"top", dgettext("examples", "Top"), dgettext("examples", "From the top edge")},
        {"bottom", dgettext("examples", "Bottom"), dgettext("examples", "From the bottom edge")}
      ])

    ~H"""
    <div id={@id} class="grid grid-cols-2 gap-2">
      <.sheet :for={{side, label, heading} <- @sides} id={"sheet-side-#{side}"} side={side}>
        <.sheet_trigger for={"sheet-side-#{side}"} variant="outline">{label}</.sheet_trigger>
        <.sheet_content for={"sheet-side-#{side}"}>
          <.sheet_header>
            <.sheet_title for={"sheet-side-#{side}"}>
              {heading}
            </.sheet_title>
            <.sheet_description for={"sheet-side-#{side}"}>
              {dgettext("examples", "Close it with Escape, the overlay or the button below.")}
            </.sheet_description>
          </.sheet_header>
          <.sheet_footer>
            <.sheet_close for={"sheet-side-#{side}"}>
              <.button class="w-full">{dgettext("examples", "Done")}</.button>
            </.sheet_close>
          </.sheet_footer>
        </.sheet_content>
      </.sheet>
    </div>
    """
  end
end
