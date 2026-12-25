defmodule MojaUI.Examples.Icon.Colours do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Colour")

  def description,
    do: dgettext("examples", "Icons take the colour of the text around them.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid gap-2 text-sm">
      <p class="flex items-center gap-2 text-success">
        <.icon name="circle-check" />{dgettext("examples", "Delivered")}
      </p>
      <p class="flex items-center gap-2 text-destructive">
        <.icon name="circle-x" />{dgettext("examples", "Failed")}
      </p>
      <p class="flex items-center gap-2 text-muted-foreground">
        <.icon name="info" />{dgettext("examples", "Waiting")}
      </p>
    </div>
    """
  end
end
