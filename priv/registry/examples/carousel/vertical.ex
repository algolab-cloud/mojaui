defmodule MojaUI.Examples.Carousel.Vertical do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Carousel

  def title, do: dgettext("examples", "Vertical")

  def description,
    do: dgettext("examples", "Slides in a column.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex items-center justify-center px-6 py-16">
      <.carousel
        id="carousel-vertical"
        orientation="vertical"
        label={dgettext("examples", "News")}
        class="w-full max-w-xs [--carousel-gap:0.25rem]"
      >
        <.carousel_content class="h-[200px]">
          <.carousel_item :for={n <- 1..5} class="basis-1/2">
            <div class="p-1">
              <div class="flex items-center justify-center rounded-xl border bg-card p-6 text-card-foreground shadow-sm">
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
