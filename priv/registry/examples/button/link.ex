defmodule MojaUI.Examples.Button.Link do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button

  def title, do: dgettext("examples", "As a link")

  def description,
    do: dgettext("examples", "With `navigate`, `patch` or `href` the button is a real link.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-4 p-6">
      <.button navigate="/components/button">{dgettext("examples", "Navigate")}</.button>
      <.button href="/docs/installation" variant="outline">
        {dgettext("examples", "Plain link")}
      </.button>
      <.button href="/docs/installation" variant="link">
        {dgettext("examples", "Text link")}
      </.button>
      <.button href="/docs/installation" variant="secondary" disabled>
        {dgettext("examples", "Disabled link")}
      </.button>
    </div>
    """
  end
end
