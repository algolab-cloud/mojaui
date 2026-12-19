defmodule MojaUI.Examples.Spinner.Sizes do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Spinner

  def title, do: dgettext("examples", "Sizes")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-6 p-6">
      <.spinner size="sm" />
      <.spinner />
      <.spinner size="lg" />
      <.spinner size="xl" />
    </div>
    """
  end
end
