defmodule MojaUI.Examples.Button.WithIcon do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "With an icon")

  def description,
    do: dgettext("examples", "An icon before or after the text.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center justify-center gap-3 p-6">
      <.button><.icon name="plus" />{dgettext("examples", "New contact")}</.button>
      <.button variant="outline"><.icon name="download" />{dgettext("examples", "Download")}</.button>
      <.button variant="secondary">{dgettext("examples", "Next step")}<.icon
        name="arrow-right"
        class="rtl:-scale-x-100"
      /></.button>
    </div>
    """
  end
end
