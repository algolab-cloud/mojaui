defmodule MojaUI.Examples.Carousel.Loop do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Carousel

  def title, do: dgettext("examples", "Round and round")

  def description,
    do:
      dgettext(
        "examples",
        "After the last slide comes the first. Three are in view, one on a phone."
      )

  def tick?, do: true

  def render(assigns) do
    ~H"""
    <div id={@id} data-tick={@tick} class="flex w-full min-w-0 justify-center p-6 px-16">
      <.carousel
        id="carousel-loop"
        label={dgettext("examples", "Photos in a circle")}
        loop
        class="w-full min-w-0 max-w-md sm:[--per-view:3]"
      >
        <.carousel_content>
          <.carousel_item :for={n <- 1..6}>
            <div class="p-1">
              <div class="flex aspect-square items-center justify-center rounded-xl border bg-card p-6 text-card-foreground shadow-sm">
                <span class="text-3xl font-semibold">{n}</span>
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
