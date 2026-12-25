defmodule MojaUI.Examples.Carousel.ServerIndex do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Carousel

  def title, do: dgettext("examples", "Slide index to the server")

  def description,
    do: dgettext("examples", "The server is told which slide is in view.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, index: 0, changes: 0)}

  def handle_event("moved", %{"value" => index}, socket) do
    {:noreply, assign(socket, index: index, changes: socket.assigns.changes + 1)}
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full min-w-0 flex-col items-center gap-4 p-6 px-16">
      <.carousel
        id="carousel-server"
        label={dgettext("examples", "Reports")}
        class="w-full min-w-0 max-w-xs"
        on_change="moved"
        target={@myself}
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
      <p id="carousel-server-index" class="text-sm text-muted-foreground">
        {dgettext("examples", "Slide %{index}, %{changes} updates",
          index: @index,
          changes: @changes
        )}
      </p>
    </div>
    """
  end
end
