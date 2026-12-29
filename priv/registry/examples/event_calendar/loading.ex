defmodule MojaUI.Examples.EventCalendar.Loading do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.EventCalendar

  def title, do: dgettext("examples", "Events on their way")

  def description,
    do:
      dgettext(
        "examples",
        "The calendar is there at once and the events follow. Go to another month: the place of the events is held until they arrive."
      )

  @impl true
  def update(assigns, socket) do
    socket = assign(socket, assigns)

    {:ok, if(socket.assigns[:date], do: socket, else: load(socket, ~D[2027-03-10], "month"))}
  end

  @impl true
  def handle_event("show", %{"date" => date, "view" => view}, socket),
    do: {:noreply, load(socket, Date.from_iso8601!(date), view)}

  # In your app this asks the database for the days of `period/3`. The texts are made before
  # the task starts: it is a process of its own, and does not know the reader's language.
  defp load(socket, date, view) do
    {from, to} = period(view, date)
    series = series()

    socket
    |> assign(date: date, view: view, events: [], loading: true)
    |> start_async(:events, fn ->
      Process.sleep(1200)
      MojaUI.Repeat.expand(series, from, to)
    end)
  end

  @impl true
  def handle_async(:events, {:ok, events}, socket),
    do: {:noreply, assign(socket, events: events, loading: false)}

  defp series do
    [
      %{
        value: "standup",
        label: dgettext("examples", "Morning meeting"),
        start: ~N[2027-01-04 08:30:00],
        end: ~N[2027-01-04 09:00:00],
        repeat: %{every: "week", weekdays: [1, 3]}
      },
      %{
        value: "pay",
        label: dgettext("examples", "Pay day"),
        tone: "chart-3",
        start: ~D[2027-01-31],
        repeat: %{every: "month", short: "last"}
      }
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.event_calendar
        id="diary-loading"
        label={dgettext("examples", "Diary")}
        events={@events}
        date={@date}
        view={@view}
        loading={@loading}
        now={~N[2027-03-10 10:20:00]}
        on_navigate="show"
        target={@myself}
      />
    </div>
    """
  end
end
