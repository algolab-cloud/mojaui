defmodule MojaUI.Examples.Progress.Indeterminate do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Progress

  def title, do: dgettext("examples", "Indeterminate")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md p-6">
      <.progress id={"#{@id}-bar"} value={nil} label={dgettext("examples", "Preparing your report")} />
    </div>
    """
  end
end
