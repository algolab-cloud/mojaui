defmodule MojaUI.Examples.Carousel.Thumbnails do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Carousel

  def title, do: dgettext("examples", "Small pictures")

  def description,
    do:
      dgettext(
        "examples",
        "The slide in view stands out, and the small pictures go to the others."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md p-6">
      <.carousel
        id="carousel-thumbnails"
        label={dgettext("examples", "Photos with small pictures")}
        align="center"
        effect="scale"
        class="[--per-view:1.5]"
      >
        <.carousel_content>
          <.carousel_item :for={n <- 1..5}>
            <div class="flex aspect-video items-center justify-center rounded-xl border bg-card text-card-foreground shadow-sm">
              <span class="text-4xl font-semibold">{n}</span>
            </div>
          </.carousel_item>
        </.carousel_content>
        <.carousel_thumbnails>
          <.carousel_thumbnail :for={n <- 1..5} index={n - 1} hover="grow" class="size-10">
            <span class="flex size-full items-center justify-center bg-card text-sm font-medium">
              {n}
            </span>
          </.carousel_thumbnail>
        </.carousel_thumbnails>
      </.carousel>
    </div>
    """
  end
end
