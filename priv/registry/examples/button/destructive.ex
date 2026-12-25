defmodule MojaUI.Examples.Button.Destructive do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Destructive")

  def description,
    do: dgettext("examples", "For actions that remove something.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center justify-center gap-3 p-6">
      <.button variant="destructive">{dgettext("examples", "Delete account")}</.button>
      <.button variant="destructive" disabled>{dgettext("examples", "Disabled")}</.button>
    </div>
    """
  end
end
