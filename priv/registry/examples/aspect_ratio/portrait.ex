defmodule MojaUI.Examples.AspectRatio.Portrait do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.AspectRatio
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Portrait")

  def description,
    do: dgettext("examples", "A tall ratio such as 9 by 16, for a phone photo or a story.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-48 p-6">
      <.aspect_ratio ratio="9/16" class="overflow-hidden rounded-lg bg-muted">
        <div class="flex size-full items-center justify-center text-muted-foreground">
          <.icon name="image" class="size-8" />
          <span class="sr-only">{dgettext("examples", "Portrait placeholder")}</span>
        </div>
      </.aspect_ratio>
    </div>
    """
  end
end
