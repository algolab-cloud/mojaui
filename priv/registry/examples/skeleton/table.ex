defmodule MojaUI.Examples.Skeleton.Table do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Skeleton

  def title, do: dgettext("examples", "Table")

  def description,
    do: dgettext("examples", "Rows and columns in the size of the real table, so nothing jumps.")

  @impl true
  def render(assigns) do
    ~H"""
    <div
      id={@id}
      class="grid w-full max-w-md gap-3"
      role="status"
      aria-label={dgettext("examples", "Loading")}
    >
      <div :for={_ <- 1..5} class="grid grid-cols-[1fr_6rem_4rem] gap-4">
        <.skeleton class="h-4" />
        <.skeleton class="h-4" />
        <.skeleton class="h-4" />
      </div>
    </div>
    """
  end
end
