defmodule MojaUI.Examples.Button.TextLink do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Link")

  def description,
    do: dgettext("examples", "A button that looks like a text link.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center justify-center gap-3 p-6">
      <.button variant="link">{dgettext("examples", "Read the terms")}</.button>
      <.button variant="link" disabled>{dgettext("examples", "Disabled")}</.button>
    </div>
    """
  end
end
