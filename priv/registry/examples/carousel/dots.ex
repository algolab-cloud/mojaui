defmodule MojaUI.Examples.Carousel.Dots do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Carousel

  def title, do: dgettext("examples", "Dots")

  def description,
    do: dgettext("examples", "A dot for each slide. Press one to go to its slide.")

  # The page re-renders every second, so the mark that the hook sets shows that a
  # server patch does not undo it.
  def tick?, do: true

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} data-tick={@tick} class="w-full max-w-xs p-6">
      <.carousel id="carousel-dots" label={dgettext("examples", "Photos with dots")}>
        <.carousel_content>
          <.carousel_item :for={n <- 1..5}>
            <div class="flex aspect-video items-center justify-center rounded-xl border bg-card text-card-foreground shadow-sm">
              <span class="text-4xl font-semibold">{n}</span>
            </div>
          </.carousel_item>
        </.carousel_content>
        <.carousel_dots count={5} />
      </.carousel>
    </div>
    """
  end
end
