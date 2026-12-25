defmodule MojaUI.Examples.Bubble.Collapsible do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble
  import MojaUI.Components.Collapsible

  def title, do: dgettext("examples", "Show more")

  def description,
    do: dgettext("examples", "A long message is cut short until the person asks for the rest.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md p-6">
      <.bubble variant="muted">
        <.bubble_content>
          {dgettext("examples", "The visit is booked for Tuesday morning.")}
          <.collapsible id="bubble-more">
            <.collapsible_trigger class="mt-1 text-sm font-medium underline underline-offset-4">
              {dgettext("examples", "Show more or less")}
            </.collapsible_trigger>
            <.collapsible_content>
              <p class="mt-2">
                {dgettext(
                  "examples",
                  "Please have someone at home between 9 and 11, and keep the meter box unlocked so that the technician can reach it."
                )}
              </p>
            </.collapsible_content>
          </.collapsible>
        </.bubble_content>
      </.bubble>
    </div>
    """
  end
end
