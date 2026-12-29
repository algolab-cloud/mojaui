defmodule MojaUI.Examples.EventCalendar.Rooms do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.EventCalendar

  def title, do: dgettext("examples", "A day for four rooms")

  def description,
    do:
      dgettext(
        "examples",
        "The four states have a colour each, and the legend is in the row below. A time that is taken is refused while you drag."
      )

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:events, fn -> events() end)
     |> assign_new(:date, fn -> ~D[2026-12-29] end)}
  end

  @impl true
  def handle_event("show", %{"date" => date}, socket), do: {:noreply, assign(socket, date: date)}

  # The browser only knows what is on screen, so the server looks too.
  def handle_event("move", params, socket) do
    if free?(socket.assigns.events, params),
      do: {:noreply, update(socket, :events, &move(&1, params))},
      else: {:noreply, socket}
  end

  def handle_event("add", params, socket) do
    params =
      Map.merge(
        %{"lane" => "104", "start" => "2026-12-29T09:00:00", "end" => "2026-12-29T10:00:00"},
        params
      )

    new = %{
      value: "new-#{length(socket.assigns.events)}",
      label: dgettext("examples", "New booking"),
      category: "in",
      lane: params["lane"],
      all_day: params["all_day"] == "true",
      start: params["start"],
      end: params["end"]
    }

    if free?(socket.assigns.events, params),
      do: {:noreply, update(socket, :events, &(&1 ++ [new]))},
      else: {:noreply, socket}
  end

  # ISO 8601 times of one form are in order as text.
  defp free?(events, params) do
    not Enum.any?(events, fn event ->
      event.value != params["item"] and event.lane == params["lane"] and
        text(event.start) < params["end"] and params["start"] < text(event.end)
    end)
  end

  defp text(%NaiveDateTime{} = at), do: NaiveDateTime.to_iso8601(at)
  defp text(at), do: to_string(at)

  defp events do
    [
      %{
        value: "a",
        label: dgettext("examples", "Taken by a guest"),
        category: "taken",
        lane: "101",
        start: ~N[2026-12-29 08:00:00],
        end: ~N[2026-12-29 10:00:00]
      },
      %{
        value: "b",
        label: dgettext("examples", "Guest leaves"),
        category: "out",
        lane: "101",
        start: ~N[2026-12-29 10:00:00],
        end: ~N[2026-12-29 10:30:00]
      },
      %{
        value: "c",
        label: dgettext("examples", "Cleaning"),
        category: "clean",
        lane: "101",
        start: ~N[2026-12-29 10:30:00],
        end: ~N[2026-12-29 12:00:00]
      },
      %{
        value: "d",
        label: dgettext("examples", "Guest arrives"),
        category: "in",
        lane: "101",
        start: ~N[2026-12-29 14:00:00],
        end: ~N[2026-12-29 15:00:00]
      },
      %{
        value: "e",
        label: dgettext("examples", "Taken by a group"),
        category: "taken",
        lane: "102",
        start: ~N[2026-12-29 08:00:00],
        end: ~N[2026-12-29 16:00:00]
      },
      %{
        value: "f",
        label: dgettext("examples", "Guest leaves"),
        category: "out",
        lane: "103",
        start: ~N[2026-12-29 11:00:00],
        end: ~N[2026-12-29 11:30:00]
      },
      %{
        value: "g",
        label: dgettext("examples", "Deep clean"),
        category: "clean",
        lane: "103",
        start: ~N[2026-12-29 11:30:00],
        end: ~N[2026-12-29 13:00:00]
      },
      %{
        value: "h",
        label: dgettext("examples", "Guest arrives"),
        category: "in",
        lane: "103",
        start: ~N[2026-12-29 15:00:00],
        end: ~N[2026-12-29 16:00:00]
      },
      %{
        value: "i",
        label: dgettext("examples", "Cleaning"),
        category: "clean",
        lane: "104",
        start: ~N[2026-12-29 08:00:00],
        end: ~N[2026-12-29 09:30:00]
      },
      %{
        value: "j",
        label: dgettext("examples", "Guest arrives"),
        category: "in",
        lane: "104",
        start: ~N[2026-12-29 10:00:00],
        end: ~N[2026-12-29 11:00:00]
      },
      %{
        value: "k",
        label: dgettext("examples", "Taken by a guest"),
        category: "taken",
        lane: "104",
        start: ~N[2026-12-29 11:00:00],
        end: ~N[2026-12-29 20:00:00]
      }
    ]
  end

  defp rooms do
    for number <- 101..104,
        do: %{
          value: to_string(number),
          label: dgettext("examples", "Room %{number}", number: number)
        }
  end

  defp states do
    [
      %{value: "taken", label: dgettext("examples", "Taken"), tone: "success"},
      %{value: "out", label: dgettext("examples", "Guest leaves"), tone: "chart-4"},
      %{value: "clean", label: dgettext("examples", "Cleaning"), tone: "chart-3"},
      %{value: "in", label: dgettext("examples", "Guest arrives"), tone: "chart-1"}
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.event_calendar
        id="diary-rooms"
        label={dgettext("examples", "Rooms")}
        events={@events}
        lanes={rooms()}
        categories={states()}
        date={@date}
        view="lanes"
        views={["lanes"]}
        now={~N[2026-12-29 07:42:00]}
        first_hour={8}
        last_hour={20}
        time_format="12"
        overlap={false}
        on_navigate="show"
        on_move="move"
        on_slot_select="add"
        target={@myself}
      >
        <:actions>
          <.button size="sm" phx-click="add" phx-target={@myself}>
            <.icon name="plus" /> {dgettext("examples", "New booking")}
          </.button>
        </:actions>
      </.event_calendar>
    </div>
    """
  end
end
