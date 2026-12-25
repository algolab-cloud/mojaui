defmodule MojaUI.Examples.MessageScroller.Chat do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.MessageScroller
  import MojaUI.Components.Message
  import MojaUI.Components.Bubble
  import MojaUI.Components.Marker
  import MojaUI.Components.Avatar
  import MojaUI.Components.Button
  import MojaUI.Components.Card

  def title, do: dgettext("examples", "A chat")

  def description,
    do:
      dgettext(
        "examples",
        "A chat that opens at the latest message and keeps your place while you read back."
      )

  @impl true
  def mount(socket) do
    {:ok,
     socket
     |> assign(next_id: 13, older: 0)
     |> stream(:messages, seed_messages())}
  end

  @impl true
  def update(assigns, socket), do: {:ok, assign(socket, assigns)}

  @impl true
  def handle_event("send", _params, socket) do
    id = socket.assigns.next_id

    {:noreply,
     socket
     |> assign(next_id: id + 1)
     |> stream_insert(:messages, %{
       id: "m#{id}",
       role: "user",
       text: "What time works for the review?"
     })
     |> stream_insert(:messages, %{id: "thinking", role: "status", text: "Thinking…"})}
  end

  def handle_event("reply", _params, socket) do
    id = socket.assigns.next_id

    {:noreply,
     socket
     |> assign(next_id: id + 1)
     |> stream_delete(:messages, %{id: "thinking"})
     |> stream_insert(:messages, %{
       id: "m#{id}",
       role: "assistant",
       text: "How about Thursday at ten?"
     })}
  end

  def handle_event("older", _params, socket) do
    n = socket.assigns.older + 1

    older = [
      %{id: "old-#{n}-1", role: "assistant", text: "An older answer %{n}", args: %{n: n}},
      %{id: "old-#{n}-2", role: "user", text: "An older question %{n}", args: %{n: n}},
      %{id: "old-#{n}-3", role: "assistant", text: "An older follow-up %{n}", args: %{n: n}}
    ]

    socket =
      older
      |> Enum.with_index()
      |> Enum.reduce(socket, fn {message, i}, acc ->
        stream_insert(acc, :messages, message, at: i)
      end)

    {:noreply, assign(socket, older: n)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-lg flex-col p-6">
      <.card class="h-140">
        <.card_header>
          <.card_title>{dgettext("examples", "How can I help you today?")}</.card_title>
        </.card_header>
        <.card_content class="min-h-0 flex-1 overflow-hidden p-0">
          <.message_scroller id="chat-scroller">
            <.message_scroller_viewport>
              <.message_scroller_content id="chat-messages" phx-update="stream" class="p-4">
                <.message_scroller_item
                  :for={{dom_id, message} <- @streams.messages}
                  id={dom_id}
                  scroll_anchor={message.role == "user"}
                >
                  <.marker :if={message.role == "status"} role="status">
                    <.marker_content>
                      {text(message)}
                    </.marker_content>
                  </.marker>
                  <.message
                    :if={message.role != "status"}
                    align={if(message.role == "user", do: "end", else: "start")}
                  >
                    <.message_avatar :if={message.role != "user"}>
                      <.avatar>
                        <.avatar_fallback>{"AJ"}</.avatar_fallback>
                      </.avatar>
                    </.message_avatar>
                    <.message_content>
                      <.bubble variant={if(message.role == "user", do: "default", else: "muted")}>
                        <.bubble_content>
                          {text(message)}
                        </.bubble_content>
                      </.bubble>
                    </.message_content>
                  </.message>
                </.message_scroller_item>
              </.message_scroller_content>
            </.message_scroller_viewport>
            <.message_scroller_button />
          </.message_scroller>
        </.card_content>
        <.card_footer class="flex-wrap gap-2">
          <.button id="chat-send" variant="outline" phx-click="send" phx-target={@myself}>
            {dgettext("examples", "Send a message")}
          </.button>
          <.button id="chat-reply" variant="outline" phx-click="reply" phx-target={@myself}>
            {dgettext("examples", "Answer")}
          </.button>
          <.button id="chat-older" variant="ghost" phx-click="older" phx-target={@myself}>
            {dgettext("examples", "Load older")}
          </.button>
        </.card_footer>
      </.card>
    </div>
    """
  end

  # Stream items carry a msgid (and bindings); the lookup runs at render so it
  # follows the page's locale.
  defp text(message) do
    Gettext.dgettext(
      MojaUI.Host.Gettext,
      "examples",
      message.text,
      Map.get(message, :args, %{})
    )
  end

  defp seed_messages do
    [
      {"assistant", "Morning! How can I help?"},
      {"user", "Can you look at the rollout notes?"},
      {"assistant", "Of course — sharing them now."},
      {"user", "Thanks. The import section is the part I'm unsure about."},
      {"assistant", "It got a rewrite yesterday — the checks land before the freeze."},
      {"user", "Great, that's the last open item."},
      {"assistant", "I'll flag anything else I find while reading."},
      {"user", "Perfect. Do the times still hold?"},
      {"assistant", "Yes — Friday, with a quiet Monday to watch it."},
      {"user", "And the fallback if the import slips?"},
      {"assistant", "We hold the freeze and ship Tuesday instead."},
      {"user", "Works for me."},
      {"assistant", "One more thing — the notes mention a dry run on Wednesday."},
      {"user", "Right, that stays. Same room?"},
      {"assistant", "Same room, and the same checklist as last time."},
      {"user", "Then I will send the invite once the notes are in."},
      {"assistant", "Sounds good. I will confirm the imports on my side."},
      {"user", "Anything else to line up before then?"},
      {"assistant", "Just the rollback note — I will draft it this afternoon."},
      {"user", "Great. Talk soon."}
    ]
    |> Enum.with_index(1)
    |> Enum.map(fn {{role, text}, i} -> %{id: "m#{i}", role: role, text: text} end)
  end
end
