defmodule MojaUI.Examples.EventCalendar.Live do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.EventCalendar

  def title, do: dgettext("examples", "Changes while you hold it")

  def description,
    do:
      dgettext(
        "examples",
        "The server changes a name every second. The event stays in your hand."
      )

  def tick?, do: true

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:events, fn -> events() end)
     |> assign_new(:date, fn -> ~D[2027-03-10] end)
     |> assign_new(:view, fn -> "week" end)
     |> assign_new(:tick, fn -> 0 end)}
  end

  @impl true
  def handle_event("show", %{"date" => date, "view" => view}, socket),
    do: {:noreply, assign(socket, date: date, view: view)}

  def handle_event("move", params, socket),
    do: {:noreply, update(socket, :events, &move(&1, params))}

  defp events do
    [
      %{
        value: "a",
        label: "a",
        tone: "chart-1",
        start: ~N[2027-03-09 09:00:00],
        end: ~N[2027-03-09 10:00:00]
      },
      %{
        value: "b",
        label: "b",
        tone: "chart-3",
        start: ~N[2027-03-10 09:00:00],
        end: ~N[2027-03-10 11:00:00]
      }
    ]
  end

  defp named(events, tick),
    do:
      Enum.map(
        events,
        &%{&1 | label: dgettext("examples", "Meeting %{name}", name: "#{&1.value} #{tick}")}
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.event_calendar
        id="diary-live"
        label={dgettext("examples", "Diary")}
        events={named(@events, @tick)}
        date={@date}
        view={@view}
        now={~N[2027-03-10 10:20:00]}
        on_navigate="show"
        target={@myself}
        on_move="move"
      />
    </div>
    """
  end
end
