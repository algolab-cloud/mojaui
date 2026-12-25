defmodule MojaUI.Examples.Icon.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Built-in icons")

  def description,
    do: dgettext("examples", "Lucide icons drawn as inline SVG.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col gap-6 p-6">
      <div class="flex items-center gap-4">
        <span class="w-24 text-sm text-muted-foreground">
          {dgettext("examples", "Default size")}
        </span>
        <.icon name="check" />
        <.icon name="chevron-down" />
        <.icon name="search" />
        <.icon name="x" />
      </div>
      <div class="flex items-center gap-4">
        <span class="w-24 text-sm text-muted-foreground">
          {dgettext("examples", "Larger")}
        </span>
        <.icon name="circle-check" class="size-6" />
        <.icon name="triangle-alert" class="size-6" />
        <.icon name="info" class="size-6" />
      </div>
      <div class="flex items-center gap-4">
        <span class="w-24 text-sm text-muted-foreground">
          {dgettext("examples", "Colour")}
        </span>
        <.icon name="circle-check" class="text-success" />
        <.icon name="triangle-alert" class="text-warning" />
        <.icon name="circle-alert" class="text-destructive" />
      </div>
      <div class="flex items-center gap-4">
        <span class="w-24 text-sm text-muted-foreground">
          {dgettext("examples", "Spinning")}
        </span>
        <.icon name="loader-circle" class="motion-safe:animate-spin" />
      </div>
    </div>
    """
  end
end
