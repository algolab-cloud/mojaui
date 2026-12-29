defmodule MojaUI.Examples.EventCalendar.Appointments do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Avatar
  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.EventCalendar

  def title, do: dgettext("examples", "Book by dragging")

  def description,
    do:
      dgettext(
        "examples",
        "Drag over free time, or hold Shift and press the arrow keys, then Enter. What an event shows is your own."
      )

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:events, fn -> events() end)
     |> assign_new(:date, fn -> ~D[2026-12-29] end)
     |> assign_new(:view, fn -> "day" end)}
  end

  @impl true
  def handle_event("show", %{"date" => date, "view" => view}, socket),
    do: {:noreply, assign(socket, date: date, view: view)}

  def handle_event("book", params, socket) do
    params =
      Map.merge(%{"start" => "2026-12-29T13:00:00", "end" => "2026-12-29T13:45:00"}, params)

    with {:ok, start} <- NaiveDateTime.from_iso8601(params["start"]),
         {:ok, finish} <- NaiveDateTime.from_iso8601(params["end"]),
         true <- free?(socket.assigns.events, start, finish) do
      new = %{
        value: "new-#{length(socket.assigns.events)}",
        label: dgettext("examples", "New appointment"),
        what: dgettext("examples", "First visit"),
        tone: "chart-3",
        start: start,
        end: finish
      }

      {:noreply, update(socket, :events, &(&1 ++ [new]))}
    else
      _taken_or_a_whole_day -> {:noreply, socket}
    end
  end

  defp free?(events, start, finish) do
    not Enum.any?(events, fn event ->
      NaiveDateTime.compare(event.start, finish) == :lt and
        NaiveDateTime.compare(start, event.end) == :lt
    end)
  end

  defp events do
    [
      %{
        value: "one",
        label: "Amina Juma",
        what: dgettext("examples", "First visit"),
        tone: "chart-5",
        start: ~N[2026-12-29 09:00:00],
        end: ~N[2026-12-29 09:45:00]
      },
      %{
        value: "two",
        label: "Baraka Mushi",
        what: dgettext("examples", "Follow-up"),
        tone: "chart-1",
        start: ~N[2026-12-29 11:00:00],
        end: ~N[2026-12-29 11:45:00]
      },
      %{
        value: "three",
        label: "Neema Kileo",
        what: dgettext("examples", "Eye test"),
        tone: "chart-2",
        start: ~N[2026-12-29 14:00:00],
        end: ~N[2026-12-29 15:00:00]
      },
      %{
        value: "four",
        label: "Juma Ally",
        what: dgettext("examples", "Exercise"),
        tone: "chart-4",
        start: ~N[2026-12-29 16:00:00],
        end: ~N[2026-12-29 17:00:00]
      }
    ]
  end

  defp initials(name), do: name |> String.split() |> Enum.map_join(&String.first/1)

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.event_calendar
        id="diary-appointments"
        label={dgettext("examples", "Appointments")}
        events={@events}
        date={@date}
        view={@view}
        views={["day", "week", "month", "agenda"]}
        now={~N[2026-12-29 07:42:00]}
        time_format="12"
        first_hour={9}
        last_hour={18}
        interval={30}
        slot_minutes={15}
        overlap={false}
        on_navigate="show"
        on_slot_select="book"
        target={@myself}
      >
        <:actions>
          <.button
            size="sm"
            variant="outline"
            phx-click="show"
            phx-value-date={@date}
            phx-value-view="agenda"
            phx-target={@myself}
          >
            <.icon name="list-checks" /> {dgettext("examples", "Agenda")}
          </.button>
          <.button size="sm" phx-click="book" phx-target={@myself}>
            <.icon name="plus" /> {dgettext("examples", "New appointment")}
          </.button>
        </:actions>
        <:event :let={event}>
          <span class="flex min-w-0 items-start gap-1.5">
            <.avatar size="sm" class="size-5!" aria-hidden="true">
              <.avatar_fallback class="bg-[color-mix(in_oklab,var(--tone)_65%,var(--foreground))] text-[0.5rem]! font-semibold text-background">
                {initials(event.label)}
              </.avatar_fallback>
            </.avatar>
            <span class="min-w-0">
              <span class="block truncate font-medium">{event.label}</span>
              <span class="block truncate text-[0.6875rem] text-foreground/70">{event.what}</span>
            </span>
          </span>
        </:event>
        <:footer>
          {dgettext(
            "examples",
            "Drag over free time to book an appointment. A time that is taken is refused."
          )}
        </:footer>
      </.event_calendar>
    </div>
    """
  end
end
