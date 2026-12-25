defmodule MojaUI.Examples.Chat.Demo do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble
  import MojaUI.Components.Message
  import MojaUI.Components.MessageScroller
  import MojaUI.Components.PromptInput

  def title, do: dgettext("examples", "A conversation")

  def description,
    do:
      dgettext(
        "examples",
        "Send something and the answer streams in, word by word. The assistant only pretends."
      )

  def full?, do: true

  @impl true
  def mount(socket) do
    turns = [
      %{id: 1, role: "user", text: dgettext("examples", "When is the shop quietest?")},
      %{
        id: 2,
        role: "assistant",
        text: dgettext("examples", "On Tuesdays, between 14:00 and 16:00.")
      }
    ]

    {:ok, assign(socket, turns: turns, answering: nil, said: nil)}
  end

  # The next words of the answer. A word for an answer that was stopped is late,
  # and is dropped.
  @impl true
  def update(%{words: {id, words}}, %{assigns: %{answering: id}} = socket) do
    {:ok, write(socket, words)}
  end

  def update(%{words: _late}, socket), do: {:ok, socket}
  def update(assigns, socket), do: {:ok, assign(socket, assigns)}

  @impl true
  def handle_event("ask", %{"prompt" => text}, %{assigns: %{answering: nil}} = socket) do
    id = length(socket.assigns.turns) + 1

    turns =
      socket.assigns.turns ++
        [%{id: id, role: "user", text: text}, %{id: id + 1, role: "assistant", text: ""}]

    said = dgettext("examples", "The assistant is answering.")

    {:noreply,
     socket
     |> assign(turns: turns, answering: id + 1, said: said)
     |> write(String.split(answer(), " "))}
  end

  def handle_event("ask", _params, socket), do: {:noreply, socket}

  def handle_event("stop", _params, socket) do
    {:noreply,
     assign(socket, answering: nil, said: dgettext("examples", "The answer was stopped."))}
  end

  defp write(socket, []),
    do: assign(socket, answering: nil, said: dgettext("examples", "The answer is ready."))

  defp write(%{assigns: %{answering: id}} = socket, [word | rest]) do
    send_update_after(socket.assigns.myself, [words: {id, rest}], 60)

    turns =
      Enum.map(socket.assigns.turns, fn turn ->
        if turn.id == id, do: %{turn | text: turn.text <> word <> " "}, else: turn
      end)

    assign(socket, :turns, turns)
  end

  defp answer do
    dgettext(
      "examples",
      "This answer was written in advance: the example has no assistant behind it.\n\nYours sends its words here as they come. Only the paragraph that grows goes to the page, so a long answer stays quick."
    )
  end

  defp paragraphs(text), do: text |> String.split("\n\n") |> Enum.with_index()

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex h-128 w-full flex-col">
      <.message_scroller id={"#{@id}-scroller"} anchor_turns class="min-h-0 flex-1">
        <.message_scroller_viewport aria-label={dgettext("examples", "Conversation")}>
          <.message_scroller_content announce={false} class="mx-auto w-full max-w-xl gap-6 p-4">
            <.message_scroller_item
              :for={turn <- @turns}
              :key={turn.id}
              id={"#{@id}-turn-#{turn.id}"}
              scroll_anchor={turn.role == "user"}
            >
              <.message align={if turn.role == "user", do: "end", else: "start"}>
                <.message_content>
                  <.bubble variant={if turn.role == "user", do: "muted", else: "ghost"}>
                    <.bubble_content class="space-y-3">
                      <p :for={{text, i} <- paragraphs(turn.text)} :key={i}>{text}</p>
                    </.bubble_content>
                  </.bubble>
                </.message_content>
              </.message>
            </.message_scroller_item>
          </.message_scroller_content>
        </.message_scroller_viewport>
        <.message_scroller_button />
      </.message_scroller>
      <p role="status" class="sr-only">{@said}</p>
      <div class="mx-auto w-full max-w-xl p-4 pt-0">
        <.prompt_input
          id={"#{@id}-ask"}
          on_submit="ask"
          on_stop="stop"
          target={@myself}
          busy={@answering != nil}
          placeholder={dgettext("examples", "Ask about the shop…")}
        />
      </div>
    </div>
    """
  end
end
