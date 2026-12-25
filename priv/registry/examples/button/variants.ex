defmodule MojaUI.Examples.Button.Variants do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Variants")

  def description,
    do: dgettext("examples", "All six variants side by side.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-4 p-6">
      <.button variant="default">{dgettext("examples", "Default")}</.button>
      <.button variant="secondary">{dgettext("examples", "Secondary")}</.button>
      <.button variant="destructive">{dgettext("examples", "Destructive")}</.button>
      <.button variant="outline">{dgettext("examples", "Outline")}</.button>
      <.button variant="ghost">{dgettext("examples", "Ghost")}</.button>
      <.button variant="link">{dgettext("examples", "Link")}</.button>
      <.button disabled>{dgettext("examples", "Disabled")}</.button>
    </div>
    """
  end
end
