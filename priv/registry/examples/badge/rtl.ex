defmodule MojaUI.Examples.Badge.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The icon leads from the right.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="flex flex-wrap items-center gap-3 p-6">
      <.badge><.icon name="circle-check" />{dgettext("examples", "Verified")}</.badge>
      <.badge variant="secondary">{dgettext("examples", "Draft")}</.badge>
      <.badge variant="destructive">{dgettext("examples", "Overdue")}</.badge>
    </div>
    """
  end
end
