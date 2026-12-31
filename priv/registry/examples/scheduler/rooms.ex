defmodule MojaUI.Examples.Scheduler.Rooms do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Scheduler

  def title, do: dgettext("examples", "Rooms for a day")

  def description,
    do:
      dgettext(
        "examples",
        "Press a free time, or drag over it, for a new booking. The hall takes two at a time; the others refuse a time that is taken."
      )

  def full?, do: true

  def mount(socket),
    do: {:ok, assign(socket, date: ~D[2026-12-29], view: "day", bookings: bookings(), count: 0)}

  def handle_event("show", %{"date" => date, "view" => view}, socket),
    do: {:noreply, assign(socket, date: date, view: view)}

  # The browser only knows what is on screen, so the server looks too.
  def handle_event("move", params, socket) do
    if free?(socket.assigns.bookings, rooms(), params),
      do: {:noreply, update(socket, :bookings, &move(&1, params))},
      else: {:noreply, socket}
  end

  def handle_event("book", params, socket) do
    %{bookings: bookings, count: count} = socket.assigns

    if free?(bookings, rooms(), params) do
      new = %{
        value: "new-#{count + 1}",
        label: dgettext("examples", "New booking"),
        tone: "primary",
        resource: params["resource"],
        start: params["start"],
        end: params["end"]
      }

      {:noreply, assign(socket, bookings: bookings ++ [new], count: count + 1)}
    else
      {:noreply, socket}
    end
  end

  defp rooms do
    [
      %{
        value: "hall",
        label: dgettext("examples", "Hall"),
        note: dgettext("examples", "Two groups"),
        capacity: 2
      },
      %{
        value: "blue",
        label: dgettext("examples", "Blue room"),
        note: dgettext("examples", "12 seats")
      },
      %{
        value: "green",
        label: dgettext("examples", "Green room"),
        note: dgettext("examples", "8 seats"),
        off: [
          %{
            start: ~N[2026-12-29 12:00:00],
            end: ~N[2026-12-29 14:00:00],
            label: dgettext("examples", "Cleaning")
          }
        ]
      },
      %{
        value: "studio",
        label: dgettext("examples", "Studio"),
        note: dgettext("examples", "4 seats"),
        hours: {9, 16}
      }
    ]
  end

  defp bookings do
    [
      booking("a", dgettext("examples", "Choir"), "chart-1", "hall", {9, 0}, {11, 30}),
      booking("b", dgettext("examples", "Dance class"), "chart-3", "hall", {10, 0}, {12, 0}),
      booking("c", dgettext("examples", "Team meeting"), "chart-2", "blue", {8, 30}, {10, 0}),
      booking("d", dgettext("examples", "Interview"), "chart-4", "blue", {13, 0}, {14, 30}),
      booking("e", dgettext("examples", "Sewing group"), "chart-3", "green", {9, 0}, {11, 0}),
      booking("f", dgettext("examples", "Recording"), "chart-5", "studio", {11, 0}, {15, 0})
    ]
  end

  defp booking(value, label, tone, room, {h1, m1}, {h2, m2}) do
    %{
      value: value,
      label: label,
      tone: tone,
      resource: room,
      start: NaiveDateTime.new!(~D[2026-12-29], Time.new!(h1, m1, 0)),
      end: NaiveDateTime.new!(~D[2026-12-29], Time.new!(h2, m2, 0))
    }
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-4">
      <.scheduler
        id={"#{@id}-board"}
        label={dgettext("examples", "Bookings of the rooms")}
        name_label={dgettext("examples", "Room")}
        resources={rooms()}
        events={@bookings}
        date={@date}
        view={@view}
        views={~w(day week)}
        now={~N[2026-12-29 10:40:00]}
        first_hour={8}
        last_hour={18}
        refuse={~w(overlap off)}
        on_navigate="show"
        on_move="move"
        on_slot_select="book"
        target={@myself}
      />
    </div>
    """
  end
end
