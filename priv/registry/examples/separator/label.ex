defmodule MojaUI.Examples.Separator.Label do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Separator

  def title, do: dgettext("examples", "With words in the line")

  def description,
    do:
      dgettext("examples", "Words between two choices, or at the start of a new part of a list.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-sm gap-6">
      <.separator>{dgettext("examples", "or")}</.separator>
      <.separator align="start">{dgettext("examples", "Today")}</.separator>
      <.separator align="end" variant="dashed">{dgettext("examples", "Total")}</.separator>
      <.separator variant="fade">{dgettext("examples", "Next step")}</.separator>
    </div>
    """
  end
end
