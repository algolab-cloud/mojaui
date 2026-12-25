defmodule MojaUI.Examples.Button.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "Icons stay on the leading side and arrows flip.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="flex flex-wrap items-center gap-3 p-6">
      <.button><.icon name="plus" />{dgettext("examples", "New contact")}</.button>
      <.button variant="outline">{dgettext("examples", "Next step")}<.icon
        name="arrow-right"
        class="rtl:-scale-x-100"
      /></.button>
    </div>
    """
  end
end
