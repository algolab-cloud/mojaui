defmodule MojaUI.Examples.Carousel.Sizes do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Carousel

  def title, do: dgettext("examples", "Several slides")

  def description,
    do: dgettext("examples", "Several slides at once with basis classes.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full min-w-0 items-center justify-center p-6 px-16">
      <.carousel
        id="carousel-sizes"
        label={dgettext("examples", "Gallery")}
        class="w-full min-w-0 max-w-sm [--carousel-gap:0.25rem]"
      >
        <.carousel_content>
          <.carousel_item :for={n <- 1..6} class="basis-1/3">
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
