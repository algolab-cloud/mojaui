defmodule MojaUI.Examples.Bubble.Alignment do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble

  def title, do: dgettext("examples", "Alignment")

  def description,
    do:
      dgettext(
        "examples",
        "`align=\"start\"` or `\"end\"` puts a bubble on its side of the column."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-md flex-col gap-3 p-6">
      <.bubble variant="muted" align="start">
        <.bubble_content>{dgettext("examples", "This one is at the start.")}</.bubble_content>
      </.bubble>
      <.bubble align="end">
        <.bubble_content>{dgettext("examples", "This one is at the end.")}</.bubble_content>
      </.bubble>
    </div>
    """
  end
end
