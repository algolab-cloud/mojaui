defmodule MojaUI.Examples.Carousel.Start do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Carousel
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Start and centre")

  def description,
    do:
      dgettext(
        "examples",
        "It starts at the third slide, in the middle. The server moves it with a button."
      )

  def tick?, do: true

  def mount(socket), do: {:ok, assign(socket, tick: 0, slide: 2)}

  def handle_event("moved", %{"value" => slide}, socket),
    do: {:noreply, assign(socket, :slide, slide)}

  def handle_event("first", _params, socket), do: {:noreply, assign(socket, :slide, 0)}

  def render(assigns) do
    ~H"""
    <div
      id={@id}
      data-tick={@tick}
      class="flex w-full min-w-0 flex-col items-center gap-4 p-6 px-16"
    >
      <.carousel
        id="carousel-start"
        label={dgettext("examples", "Strip of photos")}
        value={@slide}
        align="center"
        on_change="moved"
        target={@myself}
        class="w-full min-w-0 max-w-sm"
      >
        <.carousel_content>
          <.carousel_item :for={n <- 1..5} class="basis-3/5">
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
      <div class="flex items-center gap-3">
        <p id="carousel-start-slide" class="text-sm text-muted-foreground tabular-nums">
          {dgettext("examples", "Slide %{number} of 5", number: @slide + 1)}
        </p>
        <.button
          id="carousel-start-first"
          variant="outline"
          size="sm"
          phx-click="first"
          phx-target={@myself}
        >
          {dgettext("examples", "Back to the first")}
        </.button>
      </div>
    </div>
    """
  end
end
