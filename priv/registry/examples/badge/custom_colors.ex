defmodule MojaUI.Examples.Badge.CustomColors do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "Status colours")

  def description,
    do: dgettext("examples", "A light tint with a coloured icon, for how a thing stands.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-3 p-6">
      <.badge variant="success">
        <.icon name="circle-check" />{dgettext("examples", "Paid")}
      </.badge>
      <.badge variant="warning">
        <.icon name="circle-alert" />{dgettext("examples", "Due soon")}
      </.badge>
      <.badge variant="info">
        <.icon name="info" />{dgettext("examples", "In review")}
      </.badge>
      <.badge variant="destructive-soft">
        <.icon name="triangle-alert" />{dgettext("examples", "Overdue")}
      </.badge>
    </div>
    """
  end
end
