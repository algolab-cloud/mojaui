defmodule MojaUI.Examples.Badge.Variants do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge

  def title, do: dgettext("examples", "Variants")

  def description,
    do: dgettext("examples", "The six variants.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-4 p-6">
      <.badge>{dgettext("examples", "Default")}</.badge>
      <.badge variant="secondary">{dgettext("examples", "Secondary")}</.badge>
      <.badge variant="destructive">{dgettext("examples", "Destructive")}</.badge>
      <.badge variant="outline">{dgettext("examples", "Outline")}</.badge>
      <.badge variant="ghost">{dgettext("examples", "Ghost")}</.badge>
      <.badge variant="link">{dgettext("examples", "Link")}</.badge>
    </div>
    """
  end
end
