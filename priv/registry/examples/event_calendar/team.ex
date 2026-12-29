defmodule MojaUI.Examples.EventCalendar.Team do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.EventCalendar

  def title, do: dgettext("examples", "Everything in one box")

  def description,
    do:
      dgettext(
        "examples",
        "The menu beside \"Today\" has all the views and their keys. \"Settings\" changes what is shown and what can be moved; the server keeps it."
      )

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:events, fn -> events() end)
     |> assign_new(:date, fn -> ~D[2026-12-29] end)
     |> assign_new(:view, fn -> "month" end)
     |> assign_new(:settings, fn -> %{time_format: "12"} end)}
  end

  @impl true
  def handle_event("show", %{"date" => date, "view" => view}, socket),
    do: {:noreply, assign(socket, date: date, view: view)}

  def handle_event("move", params, socket),
    do: {:noreply, update(socket, :events, &move(&1, params))}

  def handle_event("settings", params, socket),
    do: {:noreply, update(socket, :settings, &settings(&1, params))}

  def handle_event("add", params, socket) do
    new = %{
      value: "new-#{length(socket.assigns.events)}",
      label: dgettext("examples", "New event"),
      tone: "chart-1",
      lane: params["lane"] || "north",
      all_day: params["all_day"] == "true",
      start: params["start"] || ~N[2026-12-29 13:00:00],
      end: params["end"] || ~N[2026-12-29 14:00:00]
    }

    {:noreply, update(socket, :events, &(&1 ++ [new]))}
  end

  defp events do
    [
      %{
        value: "meeting",
        label: dgettext("examples", "Morning meeting"),
        lane: "north",
        start: ~N[2026-12-28 09:00:00],
        end: ~N[2026-12-28 09:30:00]
      },
      %{
        value: "plans",
        label: dgettext("examples", "Review the plans"),
        tone: "chart-5",
        lane: "south",
        avatars: [
          %{name: "Amina Juma", tone: "chart-5"},
          %{name: "Baraka Mushi", tone: "chart-3"}
        ],
        start: ~N[2026-12-29 11:00:00],
        end: ~N[2026-12-29 12:00:00]
      },
      %{
        value: "visit",
        label: dgettext("examples", "Visit the farm"),
        tone: "chart-3",
        lane: "office",
        start: ~N[2026-12-30 15:00:00],
        end: ~N[2026-12-30 16:00:00]
      },
      %{
        value: "order",
        label: dgettext("examples", "Order the seed"),
        tone: "chart-1",
        lane: "north",
        start: ~N[2026-12-31 10:00:00],
        end: ~N[2026-12-31 11:30:00]
      },
      %{
        value: "call",
        label: dgettext("examples", "Call the bank"),
        tone: "chart-2",
        lane: "south",
        badge: "30m",
        start: ~N[2027-01-01 14:00:00],
        end: ~N[2027-01-01 15:00:00]
      },
      %{
        value: "fair",
        label: dgettext("examples", "Farm fair"),
        tone: "chart-4",
        start: ~D[2026-12-31],
        end: ~D[2027-01-01]
      },
      %{
        value: "training",
        label: dgettext("examples", "Training"),
        tone: "info",
        lane: "office",
        start: ~N[2027-01-05 09:30:00],
        end: ~N[2027-01-05 10:30:00]
      },
      %{
        value: "stock",
        label: dgettext("examples", "Count the stock"),
        tone: "success",
        lane: "north",
        start: ~N[2027-01-13 13:00:00],
        end: ~N[2027-01-13 14:30:00]
      }
    ]
  end

  defp lanes do
    [
      %{value: "north", label: dgettext("examples", "North farm")},
      %{value: "south", label: dgettext("examples", "South farm")},
      %{value: "office", label: dgettext("examples", "Office")}
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.event_calendar
        id="diary-team"
        label={dgettext("examples", "Diary")}
        events={@events}
        lanes={lanes()}
        date={@date}
        view={@view}
        now={~N[2026-12-29 07:42:00]}
        on_navigate="show"
        on_move="move"
        on_slot_select="add"
        on_settings="settings"
        target={@myself}
        {@settings}
      >
        <:actions>
          <.button size="sm" phx-click="add" phx-target={@myself}>
            <.icon name="plus" /> {dgettext("examples", "New event")}
          </.button>
        </:actions>
      </.event_calendar>
    </div>
    """
  end
end
