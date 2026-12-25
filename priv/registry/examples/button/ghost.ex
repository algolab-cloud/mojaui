defmodule MojaUI.Examples.Button.Ghost do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Ghost")

  def description,
    do: dgettext("examples", "No surface until hovered, for toolbars and rows.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center justify-center gap-3 p-6">
      <.button variant="ghost">{dgettext("examples", "Skip for now")}</.button>
      <.button variant="ghost" disabled>{dgettext("examples", "Disabled")}</.button>
    </div>
    """
  end
end
