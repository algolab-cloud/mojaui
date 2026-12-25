defmodule MojaUI.Examples.MessageScroller.Streaming do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.MessageScroller
  import MojaUI.Components.Message
  import MojaUI.Components.Bubble
  import MojaUI.Components.Avatar
  import MojaUI.Components.Card

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "A reply that grows")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The view follows a reply as the server streams more of it.")

  # A new part of the answer arrives with each server tick, once a second.
  @impl MojaUIDocs.Example
  def tick?, do: true

  # The parts of the streamed reply, each a literal so `dgettext` can extract
  # it. The reply's `raw` flag keeps it out of the msgid lookup at render.
  defp chunks do
    [
      dgettext("examples", "Sure — the rollout has three parts. "),
      dgettext("examples", "First, the notes go out to everyone who was on the call, "),
      dgettext("examples", "then the import check runs against a copy of last week's data. "),
      dgettext("examples", "If the check is clean, we freeze on Thursday "),
      dgettext("examples", "and ship Friday morning while traffic is quiet. "),
      dgettext("examples", "If anything slips, we hold the freeze and ship Tuesday instead. "),
      dgettext("examples", "Either way, I'll post the result in this thread.")
    ]
  end

  @impl true
  def mount(socket) do
    {:ok,
     socket
     |> stream(:messages, seed_messages())}
  end

  @impl true
  def update(%{tick: tick} = assigns, socket) do
    text = chunks() |> Enum.take(tick) |> Enum.join()

    {:ok,
     socket
     |> assign(assigns)
     |> stream_insert(:messages, %{id: "a1", role: "assistant", text: text, raw: true})}
  end

  def update(assigns, socket), do: {:ok, assign(socket, assigns)}

  # A short history ahead of the streaming answer, so the view has something
  # to scroll.
  defp seed_messages do
    [
      {"assistant", "Morning! How can I help?"},
      {"user", "Can you recap where the rollout stands?"},
      {"assistant", "The notes went out Monday and the import check is queued."},
      {"user", "Did the dry run on Wednesday clear?"},
      {"assistant", "It did — the same checklist as last time, all green."},
      {"user", "And the freeze date?"},
      {"assistant", "Still Thursday, with shipping Friday morning."},
      {"user", "What happens if the import slips again?"},
      {"assistant", "We hold the freeze and ship Tuesday instead."},
      {"user", "Walk me through the rollout plan."}
    ]
    |> Enum.with_index(1)
    |> Enum.map(fn {{role, text}, i} -> %{id: "q#{i}", role: role, text: text} end)
    |> Kernel.++([%{id: "a1", role: "assistant", text: "", raw: true}])
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-lg flex-col p-6">
      <.card class="h-140">
        <.card_header>
          <.card_title>{dgettext("examples", "A reply that streams")}</.card_title>
          <.card_description>
            {dgettext("examples", "The answer grows once a second; the view follows it.")}
          </.card_description>
        </.card_header>
        <.card_content class="min-h-0 flex-1 overflow-hidden p-0">
          <.message_scroller id="stream-scroller">
            <.message_scroller_viewport>
              <.message_scroller_content id="stream-messages" phx-update="stream" class="p-4">
                <.message_scroller_item
                  :for={{dom_id, message} <- @streams.messages}
                  id={dom_id}
                  scroll_anchor={message.role == "user"}
                >
                  <.message align={if(message.role == "user", do: "end", else: "start")}>
                    <.message_avatar :if={message.role != "user"}>
                      <.avatar>
                        <.avatar_fallback>{"AJ"}</.avatar_fallback>
                      </.avatar>
                    </.message_avatar>
                    <.message_content>
                      <.bubble variant={if(message.role == "user", do: "default", else: "muted")}>
                        <.bubble_content>
                          <%= if Map.get(message, :raw) do %>
                            {message.text}
                          <% else %>
                            {Gettext.dgettext(MojaUI.Host.Gettext, "examples", message.text)}
                          <% end %>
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
      </.card>
    </div>
    """
  end
end
