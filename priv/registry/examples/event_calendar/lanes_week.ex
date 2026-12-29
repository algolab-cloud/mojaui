defmodule MojaUI.Examples.EventCalendar.LanesWeek do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.EventCalendar

  def title, do: dgettext("examples", "A week with two lanes a day")

  def description,
    do:
      dgettext(
        "examples",
        "Every day is divided into the lanes, and the hours stay while you scroll sideways. The heading of a lane is your own."
      )

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:events, fn -> events() end)
     |> assign_new(:date, fn -> ~D[2027-03-10] end)
     |> assign_new(:view, fn -> "week" end)}
  end

  @impl true
  def handle_event("show", %{"date" => date, "view" => view}, socket),
    do: {:noreply, assign(socket, date: date, view: view)}

  def handle_event("move", params, socket),
    do: {:noreply, update(socket, :events, &move(&1, params))}

  defp events do
    [
      %{
        value: "visit",
        label: dgettext("examples", "Visit the north farm"),
        lane: "van",
        tone: "chart-3",
        start: ~N[2027-03-08 09:00:00],
        end: ~N[2027-03-08 12:00:00]
      },
      %{
        value: "delivery",
        label: dgettext("examples", "Seed delivery"),
        lane: "lorry",
        tone: "chart-1",
        start: ~N[2027-03-08 08:00:00],
        end: ~N[2027-03-08 10:00:00],
        repeat: %{every: "week", weekdays: [1, 3]}
      },
      %{
        value: "service",
        label: dgettext("examples", "In for repair"),
        lane: "van",
        tone: "muted",
        start: ~D[2027-03-10],
        end: ~D[2027-03-11]
      }
    ]
  end

  defp cars do
    [
      %{value: "van", label: dgettext("examples", "Van"), dot: "bg-chart-3"},
      %{value: "lorry", label: dgettext("examples", "Lorry"), dot: "bg-chart-1"}
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.event_calendar
        id="diary-lanes-week"
        label={dgettext("examples", "Vehicles")}
        events={@events}
        lanes={cars()}
        lane_width={112}
        date={@date}
        view={@view}
        views={["day", "week"]}
        lanes_in={["day", "week"]}
        weekends={false}
        first_hour={6}
        last_hour={18}
        scroll_to={7}
        now={~N[2027-03-10 10:20:00]}
        on_navigate="show"
        on_move="move"
        target={@myself}
      >
        <:lane :let={car}>
          <span class="flex min-w-0 items-center gap-1.5 text-xs">
            <span aria-hidden="true" class={["size-2 shrink-0 rounded-full", car.dot]}></span>
            <span class="truncate">{car.label}</span>
          </span>
        </:lane>
      </.event_calendar>
    </div>
    """
  end
end
