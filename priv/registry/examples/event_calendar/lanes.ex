defmodule MojaUI.Examples.EventCalendar.Lanes do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.EventCalendar

  def title, do: dgettext("examples", "A lane for each room")

  def description,
    do:
      dgettext(
        "examples",
        "Drag an event to another room, or hold Shift and press the arrow keys. The kitchen is closed and takes none."
      )

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:events, fn -> events() end)
     |> assign_new(:date, fn -> ~D[2027-03-10] end)
     |> assign_new(:view, fn -> "lanes" end)
     |> assign_new(:said, fn -> nil end)}
  end

  @impl true
  def handle_event("show", %{"date" => date, "view" => view}, socket),
    do: {:noreply, assign(socket, date: date, view: view)}

  def handle_event(event, %{"lane" => "kitchen"}, socket) when event in ["move", "begin"],
    do: {:noreply, assign(socket, said: dgettext("examples", "The kitchen is closed today."))}

  def handle_event("move", params, socket),
    do: {:noreply, socket |> assign(said: nil) |> update(:events, &move(&1, params))}

  def handle_event("begin", %{"start" => start, "end" => finish, "lane" => lane}, socket) do
    new = %{
      value: "new-#{length(socket.assigns.events)}",
      label: dgettext("examples", "New event"),
      start: start,
      end: finish,
      lane: lane
    }

    {:noreply, socket |> assign(said: nil) |> update(:events, &(&1 ++ [new]))}
  end

  defp events do
    [
      %{
        value: "standup",
        label: dgettext("examples", "Morning meeting"),
        tone: "chart-1",
        lane: "meeting",
        start: ~N[2027-03-10 08:30:00],
        end: ~N[2027-03-10 09:00:00]
      },
      %{
        value: "training",
        label: dgettext("examples", "Training"),
        tone: "chart-3",
        lane: "hall",
        start: ~N[2027-03-10 09:00:00],
        end: ~N[2027-03-10 12:00:00],
        note: dgettext("examples", "Bring a pen")
      },
      %{
        value: "stock",
        label: dgettext("examples", "Count the stock"),
        tone: "chart-1",
        lane: "store",
        start: ~N[2027-03-10 10:00:00],
        end: ~N[2027-03-10 11:30:00]
      },
      %{
        value: "clean",
        label: dgettext("examples", "Deep clean"),
        tone: "muted",
        lane: "kitchen",
        disabled: true,
        start: ~D[2027-03-10]
      },
      %{
        value: "interview",
        label: dgettext("examples", "Interview"),
        tone: "chart-2",
        start: ~N[2027-03-10 13:00:00],
        end: ~N[2027-03-10 14:00:00]
      }
    ]
  end

  defp rooms do
    [
      %{
        value: "hall",
        label: dgettext("examples", "Hall"),
        note: dgettext("examples", "60 seats")
      },
      %{
        value: "meeting",
        label: dgettext("examples", "Meeting room"),
        note: dgettext("examples", "8 seats")
      },
      %{
        value: "store",
        label: dgettext("examples", "Store room"),
        note: dgettext("examples", "Ground floor")
      },
      %{
        value: "kitchen",
        label: dgettext("examples", "Kitchen"),
        note: dgettext("examples", "Closed")
      }
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.event_calendar
        id="diary-lanes"
        label={dgettext("examples", "Rooms")}
        events={@events}
        lanes={rooms()}
        date={@date}
        view={@view}
        views={["lanes", "month"]}
        now={~N[2027-03-10 10:20:00]}
        on_navigate="show"
        on_move="move"
        on_slot_select="begin"
        target={@myself}
      />
      <p role="status" class="mt-3 min-h-5 text-sm text-destructive">{@said}</p>
    </div>
    """
  end
end
