defmodule MojaUI.Examples.ScrollArea.Edges do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ScrollArea

  def title, do: dgettext("examples", "A shade where there is more")

  def description,
    do:
      dgettext(
        "examples",
        "The shade goes at the end of the content. The bar can be hidden then."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-md gap-6">
      <.scroll_area
        id={"#{@id}-rows"}
        edges="shadow"
        class="h-48 rounded-md border"
        label={dgettext("examples", "Orders")}
      >
        <ul class="divide-y px-4 text-sm">
          <li :for={n <- 1040..1056} class="py-2">
            {dgettext("examples", "Order %{number}", number: n)}
          </li>
        </ul>
      </.scroll_area>
      <.scroll_area
        id={"#{@id}-row"}
        orientation="horizontal"
        edges="shadow"
        scrollbar="none"
        label={dgettext("examples", "Villages")}
      >
        <ul class="flex w-max gap-6 px-2 py-3 text-sm">
          <li :for={n <- 1..16}>{dgettext("examples", "Village %{n}", n: n)}</li>
        </ul>
      </.scroll_area>
    </div>
    """
  end
end
