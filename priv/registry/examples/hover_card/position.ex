defmodule MojaUI.Examples.HoverCard.Position do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.HoverCard

  def title, do: dgettext("examples", "Moved along its trigger")

  def description,
    do:
      dgettext(
        "examples",
        "The end of the card is lined up with the end of the link, then moved by 8 px."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex justify-center p-6 pt-40">
      <.hover_card id="hover-position">
        <.hover_card_trigger>
          <a href="#arusha" class="text-sm font-medium underline underline-offset-4">
            {dgettext("examples", "Branch in Arusha")}
          </a>
        </.hover_card_trigger>
        <.hover_card_content side="top" align="end" align_offset={8} class="w-60">
          <p class="text-sm font-medium">{dgettext("examples", "Branch in Arusha")}</p>
          <p class="text-sm text-muted-foreground">
            {dgettext("examples", "Open from 08:00 to 17:00.")}
          </p>
        </.hover_card_content>
      </.hover_card>
    </div>
    """
  end
end
