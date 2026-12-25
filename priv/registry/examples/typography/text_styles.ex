defmodule MojaUI.Examples.Typography.TextStyles do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Typography

  def title, do: dgettext("examples", "Text styles")

  def description,
    do: dgettext("examples", "Lead, large, small and muted text.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col gap-4 p-6">
      <.typography_lead>{dgettext("examples", "Lead: the opening line of a page.")}</.typography_lead>
      <.typography_large>{dgettext("examples", "Large: a line that matters.")}</.typography_large>
      <.typography_small>{dgettext("examples", "Small: fine print.")}</.typography_small>
      <.typography_muted>{dgettext("examples", "Muted: help text, dimmed.")}</.typography_muted>
      <p class="text-sm">
        {dgettext("examples", "Inline code looks like")}
        <.typography_code>{"mix moja_ui.add button"}</.typography_code>
      </p>
    </div>
    """
  end
end
