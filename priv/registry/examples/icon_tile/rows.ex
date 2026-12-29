defmodule MojaUI.Examples.IconTile.Rows do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.IconTile

  def title, do: dgettext("examples", "In a list")

  def description,
    do: dgettext("examples", "One size of tile lines up the text of every row.")

  def render(assigns) do
    ~H"""
    <ul id={@id} class="grid w-full max-w-sm gap-4 p-6 text-sm">
      <li class="flex items-center gap-3">
        <.icon_tile variant="soft" tone="success"><.icon name="download" /></.icon_tile>
        <div>
          <p class="font-medium">{dgettext("examples", "Payment received")}</p>
          <p class="text-muted-foreground">{dgettext("examples", "Added to the main account")}</p>
        </div>
      </li>
      <li class="flex items-center gap-3">
        <.icon_tile variant="soft" tone="warning"><.icon name="calendar" /></.icon_tile>
        <div>
          <p class="font-medium">{dgettext("examples", "Invoice due soon")}</p>
          <p class="text-muted-foreground">{dgettext("examples", "Three days left")}</p>
        </div>
      </li>
    </ul>
    """
  end
end
