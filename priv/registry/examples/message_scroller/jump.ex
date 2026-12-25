defmodule MojaUI.Examples.MessageScroller.Jump do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble
  import MojaUI.Components.MessageScroller

  def title, do: dgettext("examples", "Jump to the latest")

  def description,
    do: dgettext("examples", "Scroll up and a button appears that takes you back to the end.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="h-80 w-full max-w-md rounded-md border">
      <.message_scroller id={"#{@id}-scroller"}>
        <.message_scroller_viewport>
          <.message_scroller_content id={"#{@id}-list"} class="p-4">
            <.message_scroller_item :for={n <- 1..16} id={"#{@id}-#{n}"}>
              <.bubble variant="muted">
                <.bubble_content>
                  {dgettext("examples", "Update %{n}: the round is on time.", n: n)}
                </.bubble_content>
              </.bubble>
            </.message_scroller_item>
          </.message_scroller_content>
        </.message_scroller_viewport>
        <.message_scroller_button label={dgettext("examples", "Go to the latest message")} />
      </.message_scroller>
    </div>
    """
  end
end
