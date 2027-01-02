defmodule Parity.Cases.ScrollArea do
  use Parity.Cases
  import MojaUI.Components.ScrollArea

  def cases do
    for orientation <- ~w(vertical horizontal both),
        edges <- ~w(none shadow),
        scrollbar <- ~w(thin none auto) do
      assigns = %{orientation: orientation, edges: edges, scrollbar: scrollbar}

      {"#{orientation} #{edges} #{scrollbar}",
       ~H|<.scroll_area orientation={@orientation} edges={@edges} scrollbar={@scrollbar} class="h-32">
  Body
</.scroll_area>|}
    end
  end
end
