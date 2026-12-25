defmodule MojaUI.Examples.Bubble.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble

  def title, do: dgettext("examples", "A conversation")

  def description,
    do:
      dgettext(
        "examples",
        "Two people writing: theirs muted at the start, yours primary at the end."
      )

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-md flex-col gap-3 p-6">
      <.bubble variant="muted">
        <.bubble_content>
          {dgettext("examples", "Hello, is the order still on the way?")}
        </.bubble_content>
      </.bubble>
      <.bubble align="end">
        <.bubble_content>
          {dgettext("examples", "Yes, the driver left ten minutes ago.")}
        </.bubble_content>
      </.bubble>
      <.bubble variant="muted">
        <.bubble_content>
          {dgettext("examples", "Great. Please ring the bell at the gate.")}
        </.bubble_content>
      </.bubble>
      <.bubble align="end">
        <.bubble_content>{dgettext("examples", "I will tell them now.")}</.bubble_content>
        <.bubble_reactions align="start">👍</.bubble_reactions>
      </.bubble>
    </div>
    """
  end
end
