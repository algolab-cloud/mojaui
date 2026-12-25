defmodule MojaUI.Examples.Bubble.Rtl do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble

  def title, do: dgettext("examples", "Right to left")

  def description,
    do: dgettext("examples", "The start side is on the right.")

  def render(assigns) do
    ~H"""
    <div id={@id} dir="rtl" class="flex w-full max-w-md flex-col gap-3 p-6">
      <.bubble variant="muted">
        <.bubble_content>{dgettext("examples", "Good morning.")}</.bubble_content>
      </.bubble>
      <.bubble align="end">
        <.bubble_content>{dgettext("examples", "Good morning, how can we help?")}</.bubble_content>
      </.bubble>
    </div>
    """
  end
end
