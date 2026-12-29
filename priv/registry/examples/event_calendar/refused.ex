defmodule MojaUI.Examples.EventCalendar.Refused do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.EventCalendar

  def title, do: dgettext("examples", "A move the server refuses")

  def description,
    do: dgettext("examples", "Nothing may be planned on a Sunday; such an event goes back.")

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:events, fn -> events() end)
     |> assign_new(:date, fn -> ~D[2027-03-10] end)
     |> assign_new(:view, fn -> "month" end)
     |> assign_new(:said, fn -> nil end)}
  end

  @impl true
  def handle_event("show", %{"date" => date, "view" => view}, socket),
    do: {:noreply, assign(socket, date: date, view: view)}

  def handle_event("move", %{"start" => start} = params, socket) do
    day = start |> String.slice(0, 10) |> Date.from_iso8601!()

    if Date.day_of_week(day) == 7,
      do:
        {:noreply, assign(socket, said: dgettext("examples", "The office is closed on Sunday."))},
      else: {:noreply, socket |> assign(said: nil) |> update(:events, &move(&1, params))}
  end

  defp events do
    [
      %{
        value: "fair",
        label: dgettext("examples", "Farm fair"),
        category: "field",
        start: ~D[2027-03-09],
        end: ~D[2027-03-11],
        note: dgettext("examples", "Show ground")
      },
      %{
        value: "leave",
        label: dgettext("examples", "One of us on leave"),
        category: "away",
        start: ~D[2027-03-12],
        end: ~D[2027-03-16]
      },
      %{
        value: "standup",
        label: dgettext("examples", "Morning meeting"),
        category: "office",
        start: ~N[2027-03-10 08:30:00],
        end: ~N[2027-03-10 09:00:00]
      },
      %{
        value: "visit",
        label: dgettext("examples", "Visit the north farm"),
        category: "field",
        start: ~N[2027-03-10 09:30:00],
        end: ~N[2027-03-10 12:00:00],
        note: dgettext("examples", "Two hours by road")
      },
      %{
        value: "call",
        label: dgettext("examples", "Call the bank"),
        category: "office",
        start: ~N[2027-03-10 10:00:00],
        end: ~N[2027-03-10 11:00:00]
      },
      %{
        value: "stock",
        label: dgettext("examples", "Count the stock"),
        category: "office",
        start: ~N[2027-03-10 10:30:00],
        end: ~N[2027-03-10 13:00:00]
      },
      %{
        value: "pay",
        label: dgettext("examples", "Pay day"),
        category: "office",
        start: ~D[2027-03-08]
      },
      %{
        value: "order",
        label: dgettext("examples", "Order the seed"),
        category: "office",
        start: ~N[2027-03-08 10:00:00],
        end: ~N[2027-03-08 11:30:00]
      },
      %{
        value: "training",
        label: dgettext("examples", "Training"),
        category: "field",
        start: ~N[2027-03-12 09:00:00],
        end: ~N[2027-03-12 12:00:00]
      },
      %{
        value: "delivery",
        label: dgettext("examples", "Seed delivery"),
        category: "field",
        start: ~N[2027-03-23 07:00:00],
        end: ~N[2027-03-23 08:00:00]
      }
    ]
  end

  defp categories do
    [
      %{value: "office", label: dgettext("examples", "Office"), tone: "chart-1"},
      %{value: "field", label: dgettext("examples", "In the field"), tone: "chart-3"},
      %{value: "away", label: dgettext("examples", "Away"), tone: "chart-2"}
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.event_calendar
        id="diary-refused"
        label={dgettext("examples", "Diary")}
        events={@events}
        date={@date}
        view={@view}
        now={~N[2027-03-10 10:20:00]}
        on_navigate="show"
        target={@myself}
        categories={categories()}
        on_move="move"
        week_starts_on={1}
      />
      <p role="status" class="mt-3 min-h-5 text-sm text-destructive">{@said}</p>
    </div>
    """
  end
end
