defmodule MojaUI.Examples.Skeleton.Card do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Skeleton

  def title, do: dgettext("examples", "Profile")

  def description,
    do: dgettext("examples", "Grey shapes where a card will appear.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} aria-busy="true" class="flex items-center gap-4 p-6">
      <.skeleton class="size-12 rounded-full" />
      <div class="space-y-2">
        <.skeleton class="h-4 w-[250px]" />
        <.skeleton class="h-4 w-[200px]" />
      </div>
    </div>
    """
  end
end
