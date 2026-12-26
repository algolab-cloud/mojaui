defmodule MojaUI.Examples.Carousel.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Carousel

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "Slides run from right to left.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="flex w-full min-w-0 items-center justify-center p-6 px-16">
      <.carousel
        id="carousel-rtl"
        label={dgettext("examples", "Photos from right to left")}
        class="w-full min-w-0 max-w-xs"
      >
        <.carousel_content>
          <.carousel_item :for={n <- 1..5}>
            <div class="p-1">
              <div class="flex aspect-square items-center justify-center rounded-xl border bg-card p-6 text-card-foreground shadow-sm">
                <span class="text-4xl font-semibold">{n}</span>
              </div>
            </div>
          </.carousel_item>
        </.carousel_content>
        <.carousel_previous />
        <.carousel_next />
      </.carousel>
    </div>
    """
  end
end
