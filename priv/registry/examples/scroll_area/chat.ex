defmodule MojaUI.Examples.ScrollArea.Chat do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ScrollArea

  def title, do: dgettext("examples", "A panel of messages")

  def description,
    do: dgettext("examples", "The header stays while the list under it scrolls.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-sm rounded-xl border">
      <p class="border-b px-4 py-3 text-sm font-medium">{dgettext("examples", "Call notes")}</p>
      <.scroll_area id={"#{@id}-notes"} label={dgettext("examples", "Call notes")} class="h-64">
        <ul class="grid gap-3 p-4 text-sm">
          <li :for={n <- 1..14} class="flex justify-between gap-4">
            <span>{dgettext("examples", "Asked about the delivery day")}</span>
            <span class="text-muted-foreground tabular-nums">{n}</span>
          </li>
        </ul>
      </.scroll_area>
    </div>
    """
  end
end
