defmodule MojaUI.Examples.Badge.CustomColors do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Status colours")

  def description,
    do: dgettext("examples", "The theme's success, warning and info colours through `class`.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-3 p-6">
      <.badge variant="outline" class="border-success/30 bg-success/10">
        <.icon name="circle-check" class="text-success" />{dgettext("examples", "Paid")}
      </.badge>
      <.badge variant="outline" class="border-warning/40 bg-warning/10">
        <.icon name="circle-alert" class="text-warning" />{dgettext("examples", "Due soon")}
      </.badge>
      <.badge variant="outline" class="border-info/30 bg-info/10">
        <.icon name="info" class="text-info" />{dgettext("examples", "In review")}
      </.badge>
      <.badge variant="outline" class="border-destructive/30 bg-destructive/10">
        <.icon name="triangle-alert" class="text-destructive" />{dgettext("examples", "Overdue")}
      </.badge>
    </div>
    """
  end
end
