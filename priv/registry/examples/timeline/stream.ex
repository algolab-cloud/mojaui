defmodule MojaUI.Examples.Timeline.Stream do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Timeline

  @today ~D[2026-12-22]

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "With a stream")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "New entries arrive from a LiveView stream.")

  @impl true
  def mount(socket) do
    {:ok,
     socket
     |> assign(tick: 0, next: 3)
     |> stream(:events, [
       %{id: 2, at: ~N[2026-12-22 10:15:00]},
       %{id: 1, at: ~N[2026-12-21 17:40:00]}
     ])}
  end

  @impl true
  def handle_event("add", _params, socket) do
    n = socket.assigns.next
    event = %{id: n, at: NaiveDateTime.new!(@today, Time.new!(11, rem(n, 60), 0))}
    {:noreply, socket |> assign(next: n + 1) |> stream_insert(:events, event, at: 0)}
  end

  def handle_event("remove", %{"id" => id}, socket) do
    {:noreply, stream_delete_by_dom_id(socket, :events, id)}
  end

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :today, @today)

    ~H"""
    <div id={@id} class="grid w-full max-w-md gap-4">
      <div>
        <.button id="timeline-add" variant="outline" phx-click="add" phx-target={@myself}>
          {dgettext("examples", "Add a reading")}
        </.button>
      </div>
      <.timeline id="timeline-stream" label={dgettext("examples", "Readings")} phx-update="stream">
        <.timeline_item
          :for={{dom_id, event} <- @streams.events}
          id={dom_id}
          at={event.at}
          today={@today}
          icon="check"
          animate={event.id > 2}
          title={dgettext("examples", "Meter reading %{n}", n: event.id)}
        >
          <button
            type="button"
            class="min-h-6 rounded-md underline underline-offset-4"
            phx-click="remove"
            phx-value-id={dom_id}
            phx-target={@myself}
          >
            {dgettext("examples", "Remove")}
          </button>
        </.timeline_item>
      </.timeline>
    </div>
    """
  end
end
