defmodule MojaUI.Examples.Separator.Menu do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Separator

  def title, do: dgettext("examples", "In a menu of links")

  def description,
    do: dgettext("examples", "Vertical lines between links with a line of help each.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex items-stretch gap-4 text-sm">
      <div>
        <p class="font-medium">{dgettext("examples", "Orders")}</p><p class="text-muted-foreground">
          {dgettext("examples", "Today's work")}
        </p>
      </div>
      <.separator orientation="vertical" class="h-auto" />
      <div>
        <p class="font-medium">{dgettext("examples", "Stock")}</p><p class="text-muted-foreground">
          {dgettext("examples", "What is left")}
        </p>
      </div>
      <.separator orientation="vertical" class="hidden h-auto sm:block" />
      <div class="hidden sm:block">
        <p class="font-medium">{dgettext("examples", "Reports")}</p><p class="text-muted-foreground">
          {dgettext("examples", "Each week")}
        </p>
      </div>
    </div>
    """
  end
end
