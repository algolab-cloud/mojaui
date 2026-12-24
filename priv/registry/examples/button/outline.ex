defmodule MojaUI.Examples.Button.Outline do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Outline")

  def description,
    do: dgettext("examples", "A secondary action with a border.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center justify-center gap-3 p-6">
      <.button variant="outline">{dgettext("examples", "Export")}</.button>
      <.button variant="outline" disabled>{dgettext("examples", "Disabled")}</.button>
    </div>
    """
  end
end
