defmodule MojaUI.Examples.Skeleton.Text do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Skeleton

  def title, do: dgettext("examples", "Text")

  def description,
    do: dgettext("examples", "Lines of different lengths look like a paragraph.")

  @impl true
  def render(assigns) do
    ~H"""
    <div
      id={@id}
      class="grid w-full max-w-sm gap-2"
      role="status"
      aria-label={dgettext("examples", "Loading")}
    >
      <.skeleton class="h-5 w-1/2" />
      <.skeleton class="h-4 w-full" />
      <.skeleton class="h-4 w-full" />
      <.skeleton class="h-4 w-3/4" />
    </div>
    """
  end
end
