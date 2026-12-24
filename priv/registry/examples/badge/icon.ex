defmodule MojaUI.Examples.Badge.Icon do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.Icon

  def title, do: dgettext("examples", "With an icon")

  def description,
    do: dgettext("examples", "An icon before the text.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-wrap items-center gap-4 p-6">
      <.badge variant="secondary">
        <.icon name="circle-check" />{dgettext("examples", "Verified")}
      </.badge>
      <.badge variant="outline">
        <.icon name="info" />{dgettext("examples", "Typography")}
      </.badge>
      <.badge>{dgettext("examples", "Jogging")}</.badge>
      <.badge variant="destructive" class="tabular-nums">8</.badge>
    </div>
    """
  end
end
