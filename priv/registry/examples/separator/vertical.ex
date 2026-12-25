defmodule MojaUI.Examples.Separator.Vertical do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Separator

  def title, do: dgettext("examples", "Vertical")

  def description,
    do: dgettext("examples", "A line between items in a row.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="p-6">
      <div class="flex h-5 items-center gap-4 text-sm">
        <div>{dgettext("examples", "Blog")}</div>
        <.separator orientation="vertical" />
        <div>{dgettext("examples", "Docs")}</div>
        <.separator orientation="vertical" />
        <div>{dgettext("examples", "Source")}</div>
      </div>
    </div>
    """
  end
end
