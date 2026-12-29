defmodule MojaUI.Examples.HoverCard.Sizes do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.HoverCard

  def title, do: dgettext("examples", "Sizes")

  def description,
    do: dgettext("examples", "Small for a line or two, large for a profile.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-8 text-sm">
      <.hover_card
        :for={
          {size, name} <- [
            {"sm", dgettext("examples", "Small")},
            {"default", dgettext("examples", "Medium")},
            {"lg", dgettext("examples", "Large")}
          ]
        }
        id={"hover-card-size-#{size}"}
        delay={100}
      >
        <.hover_card_trigger>
          <a
            id={"hover-card-size-#{size}-link"}
            href="#amani"
            class="font-medium underline underline-offset-4"
          >
            {name}
          </a>
        </.hover_card_trigger>
        <.hover_card_content size={size}>
          <p class="font-semibold">{"@amani"}</p>
          <p class="text-muted-foreground">
            {dgettext("examples", "Amani Mushi designs forms and writes about them.")}
          </p>
        </.hover_card_content>
      </.hover_card>
    </div>
    """
  end
end
