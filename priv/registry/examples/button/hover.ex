defmodule MojaUI.Examples.Button.Hover do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Movement under the pointer")

  def description,
    do:
      dgettext(
        "examples",
        "An arrow that leads on, and one that leads back. Rest the pointer on them, or use Tab."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center justify-center gap-3 p-6">
      <.button variant="outline" hover="nudge-back">
        <.icon name="arrow-left" class="rtl:-scale-x-100" />{dgettext("examples", "Back")}
      </.button>
      <.button hover="nudge">
        {dgettext("examples", "Next step")}<.icon name="arrow-right" class="rtl:-scale-x-100" />
      </.button>
    </div>
    """
  end
end
