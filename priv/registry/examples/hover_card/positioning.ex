defmodule MojaUI.Examples.HoverCard.Positioning do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.HoverCard

  def title, do: dgettext("examples", "Positioning")

  def description,
    do:
      dgettext(
        "examples",
        "The card can open on any side and line up with the start, middle or end of its trigger."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center justify-center gap-3 p-20">
      <.hover_card
        :for={
          {align, label} <- [
            {"start", dgettext("examples", "Align start")},
            {"center", dgettext("examples", "Align centre")},
            {"end", dgettext("examples", "Align end")}
          ]
        }
        id={"#{@id}-#{align}"}
        delay={100}
      >
        <.hover_card_trigger>
          <.button variant="outline">{label}</.button>
        </.hover_card_trigger>
        <.hover_card_content align={align} side="top">
          <p class="text-sm">{dgettext("examples", "This card sits above its button.")}</p>
        </.hover_card_content>
      </.hover_card>
    </div>
    """
  end
end
