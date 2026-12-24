defmodule MojaUI.Examples.Button.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Buttons")

  def description,
    do: dgettext("examples", "The actions of a form: one primary, the rest quieter.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center justify-center gap-3 p-6">
      <.button>{dgettext("examples", "Send quote")}</.button>
      <.button variant="outline">{dgettext("examples", "Save draft")}</.button>
      <.button variant="ghost">{dgettext("examples", "Discard")}</.button>
      <.button variant="outline" size="icon" label={dgettext("examples", "More options")}><.icon name="ellipsis" /></.button>
    </div>
    """
  end
end
