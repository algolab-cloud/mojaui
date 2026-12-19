defmodule MojaUI.Examples.Badge.Link do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge

  def title, do: dgettext("examples", "As a link")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-4 p-6">
      <.badge navigate="/components/badge">{dgettext("examples", "Navigate")}</.badge>
      <.badge href="/docs/installation" variant="secondary">
        {dgettext("examples", "Plain link")}
      </.badge>
      <.badge href="/docs/installation" variant="outline">
        {dgettext("examples", "Outline link")}
      </.badge>
    </div>
    """
  end
end
