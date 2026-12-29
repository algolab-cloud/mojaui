defmodule MojaUI.Examples.EventCalendar.Add do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Dialog
  import MojaUI.Components.EventCalendar
  import MojaUI.Components.Field
  import MojaUI.Components.Icon
  import MojaUI.Components.Input
  import MojaUI.Components.NativeSelect

  def title, do: dgettext("examples", "A form for a new event")

  def description,
    do:
      dgettext(
        "examples",
        "Press a day, the plus on it or \"Add event\". Press an event to change it or take it off."
      )

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:events, fn -> events() end)
     |> assign_new(:date, fn -> ~D[2026-12-29] end)
     |> assign_new(:view, fn -> "month" end)
     |> assign_new(:draft, fn -> nil end)}
  end

  @impl true
  def handle_event("show", %{"date" => date, "view" => view}, socket),
    do: {:noreply, assign(socket, date: date, view: view)}

  def handle_event("new", params, socket) do
    draft = %{
      value: nil,
      label: "",
      tone: "chart-1",
      day: String.slice(params["start"] || "2026-12-29", 0, 10),
      time:
        if(params["all_day"] == "false", do: String.slice(params["start"], 11, 5), else: "09:00")
    }

    {:noreply, assign(socket, draft: draft)}
  end

  def handle_event("open", %{"item" => item}, socket) do
    event = Enum.find(socket.assigns.events, &(&1.value == item))

    draft = %{
      value: item,
      label: event.label,
      tone: event.tone,
      day: event.start |> NaiveDateTime.to_date() |> to_string(),
      time: event.start |> NaiveDateTime.to_time() |> to_string() |> String.slice(0, 5)
    }

    {:noreply, assign(socket, draft: draft)}
  end

  def handle_event("save", %{"label" => label, "tone" => tone} = params, socket) do
    with {:ok, start} <- NaiveDateTime.from_iso8601("#{params["day"]}T#{params["time"]}:00"),
         true <- String.trim(label) != "" and tone in Enum.map(tones(), &elem(&1, 1)) do
      event = %{
        value: socket.assigns.draft.value || "new-#{length(socket.assigns.events)}",
        label: label,
        tone: tone,
        start: start,
        end: NaiveDateTime.add(start, 3600)
      }

      {:noreply,
       socket |> update(:events, &[event | without(&1, event.value)]) |> assign(draft: nil)}
    else
      _not_filled_in -> {:noreply, socket}
    end
  end

  def handle_event("delete", _params, socket) do
    value = socket.assigns.draft.value
    {:noreply, socket |> update(:events, &without(&1, value)) |> assign(draft: nil)}
  end

  def handle_event("dialog", %{"open" => open}, socket),
    do: {:noreply, if(open, do: socket, else: assign(socket, draft: nil))}

  defp without(events, value), do: Enum.reject(events, &(&1.value == value))

  defp events do
    [
      %{
        value: "kickoff",
        label: dgettext("examples", "Call the bank"),
        tone: "chart-1",
        start: ~N[2026-12-28 10:00:00],
        end: ~N[2026-12-28 11:00:00]
      },
      %{
        value: "talk",
        label: dgettext("examples", "Interview"),
        tone: "chart-5",
        start: ~N[2026-12-29 14:00:00],
        end: ~N[2026-12-29 15:00:00]
      },
      %{
        value: "meeting",
        label: dgettext("examples", "Morning meeting"),
        tone: "chart-2",
        start: ~N[2026-12-30 09:00:00],
        end: ~N[2026-12-30 09:30:00]
      },
      %{
        value: "plans",
        label: dgettext("examples", "Review the plans"),
        tone: "chart-3",
        start: ~N[2026-12-31 11:00:00],
        end: ~N[2026-12-31 12:00:00]
      },
      %{
        value: "visit",
        label: dgettext("examples", "Visit the farm"),
        tone: "chart-4",
        start: ~N[2027-01-01 13:00:00],
        end: ~N[2027-01-01 14:00:00]
      },
      %{
        value: "stock",
        label: dgettext("examples", "Count the stock"),
        tone: "chart-5",
        start: ~N[2027-01-01 16:00:00],
        end: ~N[2027-01-01 17:00:00]
      }
    ]
  end

  defp tones do
    [
      {dgettext("examples", "Blue"), "chart-1"},
      {dgettext("examples", "Orange"), "chart-2"},
      {dgettext("examples", "Green"), "chart-3"},
      {dgettext("examples", "Pink"), "chart-4"},
      {dgettext("examples", "Purple"), "chart-5"}
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full">
      <.event_calendar
        id="diary-add"
        label={dgettext("examples", "Diary")}
        events={@events}
        date={@date}
        view={@view}
        now={~N[2026-12-29 07:42:00]}
        time_format="12"
        add_button
        on_navigate="show"
        on_select="open"
        on_slot_select="new"
        target={@myself}
      >
        <:actions>
          <.button id="diary-add-new" size="sm" phx-click="new" phx-target={@myself}>
            <.icon name="plus" /> {dgettext("examples", "Add event")}
          </.button>
        </:actions>
      </.event_calendar>
      <.dialog id="diary-form" open={@draft != nil} on_open_change="dialog" target={@myself}>
        <.dialog_content for="diary-form">
          <.dialog_header>
            <.dialog_title for="diary-form">
              {if @draft && @draft.value,
                do: dgettext("examples", "Change the event"),
                else: dgettext("examples", "Add event")}
            </.dialog_title>
          </.dialog_header>
          <form
            :if={@draft}
            id={"diary-form-#{@draft.value || "new"}"}
            phx-submit="save"
            phx-target={@myself}
            class="grid gap-4"
          >
            <.field id="diary-form-label" label={dgettext("examples", "Name")}>
              <.input id="diary-form-label" name="label" value={@draft.label} required />
            </.field>
            <div class="grid gap-4 sm:grid-cols-2">
              <.field id="diary-form-day" label={dgettext("examples", "Day")}>
                <.input id="diary-form-day" type="date" name="day" value={@draft.day} required />
              </.field>
              <.field id="diary-form-time" label={dgettext("examples", "Time")}>
                <.input id="diary-form-time" type="time" name="time" value={@draft.time} required />
              </.field>
            </div>
            <.field id="diary-form-tone" label={dgettext("examples", "Colour")}>
              <.native_select
                id="diary-form-tone"
                name="tone"
                value={@draft.tone}
                options={tones()}
              />
            </.field>
            <.dialog_footer>
              <.button
                :if={@draft.value}
                variant="outline"
                class="sm:me-auto"
                phx-click="delete"
                phx-target={@myself}
              >
                {dgettext("examples", "Delete")}
              </.button>
              <.button type="submit">{dgettext("examples", "Save")}</.button>
            </.dialog_footer>
          </form>
        </.dialog_content>
      </.dialog>
    </div>
    """
  end
end
