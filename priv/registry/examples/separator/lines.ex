defmodule MojaUI.Examples.Separator.Lines do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Separator

  def title, do: dgettext("examples", "Lines")

  def description,
    do: dgettext("examples", "A plain line, dashes, dots, and a line that is clear at both ends.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <.separator />
      <.separator variant="dashed" />
      <.separator variant="dotted" />
      <.separator variant="fade" />
      <div class="flex h-6 items-center justify-center gap-6 text-sm">
        <span>{dgettext("examples", "Home")}</span>
        <.separator orientation="vertical" variant="dashed" />
        <span>{dgettext("examples", "Reports")}</span>
        <.separator orientation="vertical" variant="fade" />
        <span>{dgettext("examples", "Sales")}</span>
      </div>
    </div>
    """
  end
end
