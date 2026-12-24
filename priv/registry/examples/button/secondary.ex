defmodule MojaUI.Examples.Button.Secondary do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Secondary")

  def description,
    do: dgettext("examples", "A filled but quiet action.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center justify-center gap-3 p-6">
      <.button variant="secondary">{dgettext("examples", "Preview")}</.button>
      <.button variant="secondary" disabled>{dgettext("examples", "Disabled")}</.button>
    </div>
    """
  end
end
