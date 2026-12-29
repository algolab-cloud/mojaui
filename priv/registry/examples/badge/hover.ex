defmodule MojaUI.Examples.Badge.Hover do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge

  def title, do: dgettext("examples", "Movement under the pointer")

  def description,
    do:
      dgettext(
        "examples",
        "A badge that is a link grows a little."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center justify-center gap-3 p-6">
      <.badge href="#all" variant="outline" hover="grow">{dgettext("examples", "All")}</.badge>
      <.badge href="#late" variant="destructive-soft" hover="grow">
        {dgettext("examples", "Late")}
      </.badge>
      <.badge href="#paid" variant="success" hover="grow">{dgettext("examples", "Paid")}</.badge>
    </div>
    """
  end
end
