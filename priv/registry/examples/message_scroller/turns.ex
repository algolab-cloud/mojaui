defmodule MojaUI.Examples.MessageScroller.Turns do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble
  import MojaUI.Components.Button
  import MojaUI.Components.Empty
  import MojaUI.Components.Message
  import MojaUI.Components.MessageScroller

  def title, do: dgettext("examples", "A new question at the top")

  def description,
    do:
      dgettext(
        "examples",
        "Each question moves to the top, and its answer grows below it. Ask two or three times to see it."
      )

  @impl true
  def mount(socket), do: {:ok, assign(socket, turns: [])}

  @impl true
  def handle_event("ask", _params, socket) do
    n = length(socket.assigns.turns) + 1
    {:noreply, update(socket, :turns, &(&1 ++ [%{n: n, lines: 1}]))}
  end

  def handle_event("more", _params, socket),
    do: {:noreply, update(socket, :turns, &List.update_at(&1, -1, fn t -> grow(t) end))}

  defp grow(turn), do: %{turn | lines: min(turn.lines + 1, 12)}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex h-112 w-full max-w-md flex-col gap-3">
      <.message_scroller id={"#{@id}-scroller"} anchor_turns class="min-h-0 flex-1 rounded-md border">
        <.message_scroller_viewport>
          <.empty :if={@turns == []} class="h-full">
            <.empty_header>
              <.empty_title>{dgettext("examples", "No questions yet")}</.empty_title>
            </.empty_header>
          </.empty>
          <.message_scroller_content :if={@turns != []} class="gap-6 p-4">
            <%= for turn <- @turns do %>
              <.message_scroller_item id={"#{@id}-question-#{turn.n}"} scroll_anchor>
                <.message align="end">
                  <.message_content>
                    <.bubble variant="muted">
                      <.bubble_content>
                        {dgettext("examples", "Question %{n}", n: turn.n)}
                      </.bubble_content>
                    </.bubble>
                  </.message_content>
                </.message>
              </.message_scroller_item>
              <.message_scroller_item id={"#{@id}-answer-#{turn.n}"}>
                <.message>
                  <.message_content>
                    <.bubble variant="ghost">
                      <.bubble_content class="space-y-3">
                        <p :for={_line <- 1..turn.lines}>
                          {dgettext(
                            "examples",
                            "The answer starts right under the question, so it is read from its first line."
                          )}
                        </p>
                      </.bubble_content>
                    </.bubble>
                  </.message_content>
                </.message>
              </.message_scroller_item>
            <% end %>
          </.message_scroller_content>
        </.message_scroller_viewport>
        <.message_scroller_button />
      </.message_scroller>
      <div class="flex justify-center gap-2">
        <.button size="sm" phx-click="ask" phx-target={@myself}>
          {dgettext("examples", "Ask a question")}
        </.button>
        <.button
          variant="outline"
          size="sm"
          phx-click="more"
          phx-target={@myself}
          disabled={@turns == []}
        >
          {dgettext("examples", "More of the answer")}
        </.button>
      </div>
    </div>
    """
  end
end
