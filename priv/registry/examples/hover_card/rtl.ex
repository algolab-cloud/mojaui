defmodule MojaUI.Examples.HoverCard.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.HoverCard

  def title, do: dgettext("examples", "Right to left")

  def description,
    do:
      dgettext(
        "examples",
        "In a right-to-left block the card and its text follow the reading direction."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" lang="ar" class="flex justify-center p-16">
      <.hover_card id={"#{@id}-card"}>
        <.hover_card_trigger>
          <.button variant="link">{"مركز المساعدة"}</.button>
        </.hover_card_trigger>
        <.hover_card_content class="w-64">
          <p class="text-sm font-semibold">{"مركز المساعدة"}</p>
          <p class="text-sm text-muted-foreground">{"إجابات قصيرة عن الأسئلة الأكثر تكرارًا."}</p>
        </.hover_card_content>
      </.hover_card>
    </div>
    """
  end
end
