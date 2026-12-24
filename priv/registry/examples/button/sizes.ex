defmodule MojaUI.Examples.Button.Sizes do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Sizes")

  def description,
    do: dgettext("examples", "`xs`, `sm`, the default and `lg`.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-4 p-6">
      <.button size="xs" variant="outline">{dgettext("examples", "Extra small")}</.button>
      <.button size="sm" variant="outline">{dgettext("examples", "Small")}</.button>
      <.button size="default" variant="outline">{dgettext("examples", "Default")}</.button>
      <.button size="lg" variant="outline">{dgettext("examples", "Large")}</.button>
    </div>
    """
  end
end
