defmodule MojaUI.Examples.MessageScroller.Earlier do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Bubble
  import MojaUI.Components.Button
  import MojaUI.Components.Message
  import MojaUI.Components.MessageScroller

  def title, do: dgettext("examples", "Loading earlier messages")

  def description,
    do:
      dgettext(
        "examples",
        "Older messages are streamed in at the top and the line you were reading stays where it was."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex h-96 w-full max-w-md flex-col gap-3">
      <.button
        variant="outline"
        size="sm"
        class="self-center"
        phx-click="older"
        phx-target={@myself}
        disabled={@first <= 1}
      >
        {dgettext("examples", "Load earlier messages")}
      </.button>
      <div class="min-h-0 flex-1 rounded-md border">
        <.message_scroller id={"#{@id}-scroller"}>
          <.message_scroller_viewport>
            <.message_scroller_content id={"#{@id}-list"} phx-update="stream" class="p-4">
              <.message_scroller_item :for={{dom_id, m} <- @streams.messages} id={dom_id}>
                <.message align={if rem(m.n, 2) == 0, do: "end", else: "start"}>
                  <.message_content>
                    <.bubble variant={if rem(m.n, 2) == 0, do: "default", else: "muted"}>
                      <.bubble_content>
                        {dgettext("examples", "Message %{n}", n: m.n)}
                      </.bubble_content>
                    </.bubble>
                  </.message_content>
                </.message>
              </.message_scroller_item>
            </.message_scroller_content>
          </.message_scroller_viewport>
          <.message_scroller_button />
        </.message_scroller>
      </div>
    </div>
    """
  end

  @impl true
  def mount(socket) do
    {:ok,
     socket
     |> assign(tick: 0, first: 21)
     |> stream_configure(:messages, dom_id: &"earlier-#{&1.n}")
     |> stream(:messages, Enum.map(21..30, &%{n: &1}))}
  end

  @impl true
  def handle_event("older", _params, socket) do
    first = max(socket.assigns.first - 10, 1)

    older =
      first..(socket.assigns.first - 1) |> Enum.map(&%{n: &1}) |> Enum.reverse()

    {:noreply,
     socket
     |> assign(:first, first)
     |> then(fn s -> Enum.reduce(older, s, &stream_insert(&2, :messages, &1, at: 0)) end)}
  end
end
