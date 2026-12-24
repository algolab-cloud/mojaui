defmodule MojaUI.Examples.AspectRatio.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.AspectRatio
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The box keeps its ratio in either direction.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="w-full max-w-sm p-6">
      <.aspect_ratio ratio="16/9" class="overflow-hidden rounded-lg bg-muted">
        <div class="flex size-full items-center justify-center gap-2 text-sm text-muted-foreground">
          <.icon name="image" />
          {dgettext("examples", "Cover picture")}
        </div>
      </.aspect_ratio>
    </div>
    """
  end
end
