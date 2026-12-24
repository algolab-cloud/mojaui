defmodule MojaUI.Examples.Bubble.Popover do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble
  import MojaUI.Components.Popover

  def title, do: dgettext("examples", "With details")

  def description,
    do: dgettext("examples", "A button in the bubble opens the details beside it.")

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md p-6">
      <.bubble variant="muted">
        <.bubble_content>
          {dgettext("examples", "Your payment did not go through.")}
        </.bubble_content>
      </.bubble>
      <.popover id="bubble-why">
        <.popover_trigger for="bubble-why" variant="link" class="h-auto px-3 py-1">
          {dgettext("examples", "Why?")}
        </.popover_trigger>
        <.popover_content for="bubble-why" align="start" class="w-64 text-sm">
          {dgettext("examples", "The balance on the phone number was too low. Top up and try again.")}
        </.popover_content>
      </.popover>
    </div>
    """
  end
end
