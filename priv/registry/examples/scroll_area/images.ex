defmodule MojaUI.Examples.ScrollArea.Images do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ScrollArea

  @impl true
  def title, do: dgettext("examples", "Horizontal")

  @impl true
  def description,
    do: dgettext("examples", "A row that scrolls sideways.")

  @impl true
  def render(assigns) do
    # Tinted tiles stand in for pictures, so the example needs no image files.
    assigns =
      assign(assigns, :tiles, [
        {dgettext("examples", "Sunrise"), "bg-chart-1/40"},
        {dgettext("examples", "Market"), "bg-chart-2/40"},
        {dgettext("examples", "Harbour"), "bg-chart-3/40"},
        {dgettext("examples", "Savanna"), "bg-chart-4/40"},
        {dgettext("examples", "Mountain"), "bg-chart-5/40"},
        {dgettext("examples", "Coast"), "bg-accent"}
      ])

    ~H"""
    <div id={@id} class="p-6">
      <.scroll_area
        id="scroll-images"
        orientation="horizontal"
        label={dgettext("examples", "Pictures")}
        class="w-96 max-w-full rounded-md border whitespace-nowrap"
      >
        <div class="flex w-max gap-4 p-4">
          <figure :for={{name, color} <- @tiles} class="shrink-0">
            <div role="img" aria-label={name} class={["h-40 w-32 rounded-md", color]}></div>
            <figcaption class="pt-2 text-xs text-muted-foreground">{name}</figcaption>
          </figure>
        </div>
      </.scroll_area>
    </div>
    """
  end
end
