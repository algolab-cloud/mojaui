defmodule MojaUI.Examples.Bubble.Tooltip do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble
  import MojaUI.Components.Tooltip

  def title, do: dgettext("examples", "With a tooltip")

  def description,
    do: dgettext("examples", "A hint on the reaction says who reacted.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md p-6 pb-10">
      <.bubble variant="muted">
        <.bubble_content>{dgettext("examples", "The invoice is paid.")}</.bubble_content>
        <.bubble_reactions>
          <.tooltip id="bubble-tip">
            <.tooltip_trigger>
              <button
                type="button"
                aria-label={"👍 2 · " <> dgettext("examples", "Thumbs up from two people")}
                class="rounded-sm px-1.5 py-0.5 text-sm hover:bg-accent"
              >👍 2</button>
            </.tooltip_trigger>
            <.tooltip_content>{dgettext("examples", "Amina and Baraka")}</.tooltip_content>
          </.tooltip>
        </.bubble_reactions>
      </.bubble>
    </div>
    """
  end
end
