defmodule MojaUI.Examples.Collapsible.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Collapsible
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The heading reads from the right.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="w-full max-w-sm p-6">
      <.collapsible id="collapsible-rtl">
        <.collapsible_trigger class="flex w-full items-center justify-between rounded-md border px-3 py-2 text-sm font-medium">
          {dgettext("examples", "Order details")} <.icon name="chevrons-up-down" />
        </.collapsible_trigger>
        <.collapsible_content class="mt-2 rounded-md border px-3 py-2 text-sm">
          {dgettext("examples", "Two items, delivered on Friday.")}
        </.collapsible_content>
      </.collapsible>
    </div>
    """
  end
end
