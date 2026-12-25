defmodule MojaUI.Examples.Carousel.Spacing do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Carousel

  def title, do: dgettext("examples", "Spacing")

  def description,
    do:
      dgettext(
        "examples",
        "The gap between slides is a padding on each item and a negative margin on the row."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full min-w-0 justify-center p-6 px-16">
      <.carousel id="carousel-spacing" label={dgettext("examples", "Numbers")} class="w-full max-w-xs">
        <.carousel_content class="-ms-2">
          <.carousel_item :for={n <- 1..8} class="basis-1/3 ps-2">
            <div class="flex aspect-square items-center justify-center rounded-xl border text-xl font-semibold">
              {n}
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
