defmodule MojaUI.Examples.Button.Default do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Default")

  def description,
    do: dgettext("examples", "The primary action of a screen. Use one.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center justify-center gap-3 p-6">
      <.button variant="default">{dgettext("examples", "Create order")}</.button>
      <.button variant="default" disabled>{dgettext("examples", "Disabled")}</.button>
    </div>
    """
  end
end
