defmodule MojaUI.Examples.BarList.Empty do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.BarList

  def title, do: dgettext("examples", "No data")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.bar_list id={"#{@id}-list"} title={dgettext("examples", "Call topics")} items={[]} />
    </div>
    """
  end
end
