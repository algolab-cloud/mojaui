defmodule MojaUI.Examples.Button.Loading do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Loading")

  def description,
    do: dgettext("examples", "`loading` shows a spinner and stops a second press.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-4 p-6">
      <.button loading>{dgettext("examples", "Saving")}</.button>
      <.button loading variant="outline">{dgettext("examples", "Saving")}</.button>
      <.button loading variant="secondary" size="sm">{dgettext("examples", "Saving")}</.button>
      <.button loading variant="destructive">{dgettext("examples", "Deleting")}</.button>
    </div>
    """
  end
end
