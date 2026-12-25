defmodule MojaUI.Examples.Skeleton.Avatar do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Skeleton

  def title, do: dgettext("examples", "Avatar")

  def description,
    do: dgettext("examples", "A circle and two lines for a person still loading.")

  @impl true
  def render(assigns) do
    ~H"""
    <div
      id={@id}
      class="flex items-center gap-4"
      role="status"
      aria-label={dgettext("examples", "Loading")}
    >
      <.skeleton class="size-10 rounded-full" />
      <div class="grid gap-2">
        <.skeleton class="h-4 w-48" />
        <.skeleton class="h-4 w-32" />
      </div>
    </div>
    """
  end
end
