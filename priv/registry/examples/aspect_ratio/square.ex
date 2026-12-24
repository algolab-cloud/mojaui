defmodule MojaUI.Examples.AspectRatio.Square do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.AspectRatio

  def title, do: dgettext("examples", "Square and 4/3")

  def description,
    do: dgettext("examples", "The same box as a square and as 4 by 3.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-start gap-6 p-6">
      <div class="w-40">
        <.aspect_ratio
          ratio="1/1"
          id={"#{@id}-square"}
          class="rounded-lg bg-muted text-sm text-foreground"
        >
          <span class="absolute inset-0 flex items-center justify-center">1/1</span>
        </.aspect_ratio>
      </div>
      <div class="w-56">
        <.aspect_ratio
          ratio="4/3"
          id={"#{@id}-four-three"}
          class="rounded-lg bg-muted text-sm text-foreground"
        >
          <span class="absolute inset-0 flex items-center justify-center">4/3</span>
        </.aspect_ratio>
      </div>
    </div>
    """
  end
end
