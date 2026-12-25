defmodule MojaUI.Examples.ListState.Loading do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.ListState

  @impl true
  def title, do: dgettext("examples", "Loading")

  @impl true
  def description,
    do: dgettext("examples", "Placeholder rows in the shape of the list while it loads.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-6">
      <.list_skeleton class="rounded-md border" />
    </div>
    """
  end
end
