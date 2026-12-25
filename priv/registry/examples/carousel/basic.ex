defmodule MojaUI.Examples.Carousel.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Carousel

  def title, do: dgettext("examples", "Basic")

  def description,
    do: dgettext("examples", "One slide at a time, with previous and next buttons.")

  # The page re-renders every second, so the buttons and slide labels that the
  # hook sets show that a server patch does not undo them.
  def tick?, do: true

  def render(assigns) do
    ~H"""
    <div id={@id} data-tick={@tick} class="flex w-full min-w-0 items-center justify-center p-6 px-16">
      <.carousel
        id="carousel-basic"
        label={dgettext("examples", "Photos")}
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
