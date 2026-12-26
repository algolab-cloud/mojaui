defmodule MojaUI.Examples.Carousel.Autoplay do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Carousel

  def title, do: dgettext("examples", "Moves by itself")

  def description,
    do:
      dgettext(
        "examples",
        "Three seconds a slide. It waits under the mouse and the focus, and the button stops it."
      )

  def tick?, do: true

  def render(assigns) do
    ~H"""
    <div id={@id} data-tick={@tick} class="flex w-full min-w-0 justify-center p-6 px-16">
      <.carousel
        id="carousel-autoplay"
        label={dgettext("examples", "Photos that change by themselves")}
        autoplay={3000}
        loop
        class="w-full min-w-0 max-w-xs"
      >
        <.carousel_content>
          <.carousel_item :for={n <- 1..5}>
            <div class="p-1">
              <div class="flex aspect-square items-center justify-center rounded-xl border bg-card p-6 text-card-foreground shadow-sm">
                <span class="text-3xl font-semibold">{n}</span>
              </div>
            </div>
          </.carousel_item>
        </.carousel_content>
        <.carousel_play />
        <.carousel_previous />
        <.carousel_next />
      </.carousel>
    </div>
    """
  end
end
