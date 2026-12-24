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
      <.collapsible id="bubble-more">
        <.bubble variant="muted">
          <.bubble_content>
            {dgettext("examples", "The visit is booked for Tuesday morning.")}
            <.collapsible_content>
              <p class="mt-2">
                {dgettext(
                  "examples",
                  "Please have someone at home between 9 and 11, and keep the meter box unlocked so that the technician can reach it."
                )}
              </p>
            </.collapsible_content>
            <.collapsible_trigger
              for="bubble-more"
              class="mt-1 block text-sm font-medium underline underline-offset-4"
            >
              {dgettext("examples", "Show more or less")}
            </.collapsible_trigger>
          </.bubble_content>
        </.bubble>
      </.collapsible>
    </div>
    """
  end
end
