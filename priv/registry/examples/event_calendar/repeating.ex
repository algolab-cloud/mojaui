defmodule MojaUI.Examples.EventCalendar.Repeating do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.EventCalendar

  def title, do: dgettext("examples", "Events that repeat")

  def description,
    do:
      dgettext(
        "examples",
        "Every week, on the second Wednesday or on the last day of the month, with one day left out. Move one, and choose whether the others go along."
      )

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:events, fn -> events() end)
     |> assign_new(:date, fn -> ~D[2027-03-10] end)
     |> assign_new(:view, fn -> "month" end)
     |> assign_new(:asked, fn -> nil end)}
  end

  @impl true
  def handle_event("show", %{"date" => date, "view" => view}, socket),
    do: {:noreply, assign(socket, date: date, view: view)}

  # `repeat_day` says that there are others: ask first. Until then the event is where it was.
  def handle_event("move", %{"repeat_day" => _day} = params, socket),
    do: {:noreply, assign(socket, asked: params)}

  def handle_event("move", params, socket),
    do: {:noreply, update(socket, :events, &move(&1, params))}

  def handle_event("answer", %{"which" => which}, %{assigns: %{asked: %{} = asked}} = socket) do
    socket = assign(socket, asked: nil)

    if which in ["one", "all"],
      do: {:noreply, update(socket, :events, &move(&1, asked, repeat: which))},
      else: {:noreply, socket}
  end

  def handle_event("answer", _params, socket), do: {:noreply, socket}

  defp events do
    [
      %{
        value: "standup",
        label: dgettext("examples", "Morning meeting"),
        tone: "chart-1",
        start: ~N[2027-01-04 08:30:00],
        end: ~N[2027-01-04 09:00:00],
        # Every Monday and Thursday, but not on this one.
        repeat: %{every: "week", weekdays: [1, 4], except: [~D[2027-03-18]]}
      },
      %{
        value: "training",
        label: dgettext("examples", "Training"),
        tone: "chart-3",
        start: ~N[2027-01-13 14:00:00],
        end: ~N[2027-01-13 16:00:00],
        repeat: %{
          every: "month",
          nth: 2,
          weekday: 3,
          # Later than the others, this once.
          changed: %{
            ~D[2027-03-10] => %{start: ~N[2027-03-10 15:00:00], end: ~N[2027-03-10 17:00:00]}
          }
        }
      },
      %{
        value: "pay",
        label: dgettext("examples", "Pay day"),
        tone: "success",
        start: ~D[2027-01-31],
        repeat: %{every: "month", day: 31, short: "last"}
      },
      %{
        value: "delivery",
        label: dgettext("examples", "Seed delivery"),
        tone: "chart-2",
        start: ~N[2027-03-23 07:00:00],
        end: ~N[2027-03-23 08:00:00]
      }
    ]
  end

  defp name(events, asked), do: Enum.find(events, &(&1.value == asked["item"])).label

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full flex-col gap-3">
      <.event_calendar
        id="diary-repeating"
        label={dgettext("examples", "Diary")}
        events={@events}
        date={@date}
        view={@view}
        now={~N[2027-03-10 10:20:00]}
        week_starts_on={1}
        on_navigate="show"
        on_move="move"
        target={@myself}
      />
      <div
        :if={@asked}
        id="diary-ask"
        role="group"
        aria-labelledby="diary-ask-title"
        class="flex flex-wrap items-center gap-2 rounded-lg border bg-card p-3 text-sm"
      >
        <p id="diary-ask-title" class="me-auto">
          {dgettext("examples", "%{name} repeats. What do you want to move?",
            name: name(@events, @asked)
          )}
        </p>
        <.button
          id="diary-ask-one"
          phx-click="answer"
          phx-value-which="one"
          phx-target={@myself}
          phx-mounted={Phoenix.LiveView.JS.focus()}
        >
          {dgettext("examples", "Only this one")}
        </.button>
        <.button
          id="diary-ask-all"
          variant="outline"
          phx-click="answer"
          phx-value-which="all"
          phx-target={@myself}
        >
          {dgettext("examples", "All of them")}
        </.button>
        <.button
          id="diary-ask-none"
          variant="ghost"
          phx-click="answer"
          phx-value-which="none"
          phx-target={@myself}
        >
          {dgettext("examples", "Cancel")}
        </.button>
      </div>
    </div>
    """
  end
end
