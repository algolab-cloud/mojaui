defmodule MojaUI.Examples.HoverCard.Sides do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.HoverCard

  def title, do: dgettext("examples", "Sides")

  def description,
    do:
      dgettext(
        "examples",
        "Open above, below or beside the trigger. It moves to another side when there is no room."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center justify-center gap-3 p-24">
      <.hover_card
        :for={
          {side, label} <- [
            {"left", dgettext("examples", "Left")},
            {"top", dgettext("examples", "Top")},
            {"bottom", dgettext("examples", "Bottom")},
            {"right", dgettext("examples", "Right")}
          ]
        }
        id={"#{@id}-#{side}"}
        delay={100}
      >
        <.hover_card_trigger>
          <.button variant="outline">{label}</.button>
        </.hover_card_trigger>
        <.hover_card_content side={side} class="w-48">
          <p class="text-sm font-medium">{dgettext("examples", "Delivery window")}</p>
          <p class="text-sm text-muted-foreground">
            {dgettext("examples", "Between 9:00 and 12:00.")}
          </p>
        </.hover_card_content>
      </.hover_card>
    </div>
    """
  end
end
