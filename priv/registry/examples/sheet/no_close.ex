defmodule MojaUI.Examples.Sheet.NoClose do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Sheet

  def title, do: dgettext("examples", "No close button")

  def description,
    do:
      dgettext(
        "examples",
        "The corner button can be left out. Escape and a press outside still close it."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id}>
      <.sheet id={"#{@id}-sheet"}>
        <.sheet_trigger for={"#{@id}-sheet"} variant="outline">
          {dgettext("examples", "Show opening hours")}
        </.sheet_trigger>
        <.sheet_content for={"#{@id}-sheet"} show_close={false}>
          <.sheet_header>
            <.sheet_title for={"#{@id}-sheet"}>{dgettext("examples", "Opening hours")}</.sheet_title>
            <.sheet_description for={"#{@id}-sheet"}>
              {dgettext("examples", "Monday to Saturday, 08:00 to 18:00.")}
            </.sheet_description>
          </.sheet_header>
        </.sheet_content>
      </.sheet>
    </div>
    """
  end
end
