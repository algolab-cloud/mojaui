## Usage

```heex
<.event_calendar
  id="diary"
  label="Diary"
  date={@date}
  view={@view}
  events={@events}
  on_navigate="show"
/>
```

The arrows and the views only send `on_navigate`. Nothing changes until you answer:

```elixir
def handle_event("show", %{"date" => date, "view" => view}, socket),
  do: {:noreply, assign(socket, date: date, view: view)}
```

An event with times has a `NaiveDateTime`; one of whole days has a `Date`, and its `end` is its last day.

```elixir
[
  %{value: "1", label: "Morning meeting", start: ~N[2027-03-10 09:00:00], end: ~N[2027-03-10 10:30:00]},
  %{value: "2", label: "Training", start: ~D[2027-03-12], end: ~D[2027-03-13]}
]
```

Load only the events on screen: `period/3` gives the first and the last day of a view.

## Composition

```text
event_calendar
├── :actions (at the end of the bar)
├── :event, :let={event} (by the hour, and agenda)
├── :lane, :let={lane} (the heading of a lane)
└── :footer (in a row below)
```

## Move events

With `on_move` an event can be dragged, or moved with `Shift` and the arrow keys:

```heex
<.event_calendar
  id="diary"
  label="Diary"
  date={@date}
  view="week"
  events={@events}
  on_navigate="show"
  on_move="move"
/>
```

```elixir
def handle_event("move", params, socket),
  do: {:noreply, update(socket, :events, &MojaUI.Components.EventCalendar.move(&1, params))}
```

The two ends are dragged too, or moved with `Alt + Shift` and `Ctrl + Shift` and the arrow keys; the same event is sent. `resizable={false}` turns that off.

To refuse a move, leave `events` as they were: the event goes back. Say why beside the calendar or in a toast.

## Load what is shown

Fetch the events of the days on screen, and hold their place meanwhile:

```elixir
def handle_event("show", %{"date" => date, "view" => view}, socket) do
  {from, to} = MojaUI.Components.EventCalendar.period(view, date)

  {:noreply,
   socket
   |> assign(date: date, view: view, events: [], loading: true)
   |> start_async(:events, fn -> Diary.events(from, to) end)}
end

def handle_async(:events, {:ok, events}, socket),
  do: {:noreply, assign(socket, events: events, loading: false)}
```

```heex
<.event_calendar id="diary" label="Diary" events={@events} loading={@loading} on_navigate="show" />
```

## Look of an event

A colour comes from `tone`, or from the event's `category`, which also makes the legend. A dot stands before the text; `icon` or `avatars` take its place, and `badge` is at the end:

```elixir
[
  %{value: "1", label: "Drawings", tone: "chart-5", icon: "palette", start: ~D[2027-03-10], end: ~D[2027-03-12]},
  %{value: "2", label: "Review", avatars: [%{name: "Amina Juma"}], start: ~N[2027-03-10 11:00:00]},
  %{value: "3", label: "Call", badge: "30m", start: ~N[2027-03-10 14:00:00]}
]
```

## Settings

`on_settings` adds the button "Settings". You keep a map and spread it on the component:

```heex
<.event_calendar id="diary" label="Diary" events={@events} on_settings="settings" {@settings} />
```

```elixir
def handle_event("settings", params, socket),
  do: {:noreply, update(socket, :settings, &MojaUI.Components.EventCalendar.settings(&1, params))}
```

Start with `%{}`, or with what the person chose the last time. Each setting is an attribute too, so `week_numbers` or `weekends={false}` work without the button.

## The present time

Give `now` in the person's own time zone. Without it the line shows the time of the server.

## Events that repeat

Give the event a rule. `weekdays` go from 1, Monday, to 7:

```elixir
%{
  value: "standup",
  label: "Morning meeting",
  start: ~N[2027-03-01 08:30:00],
  end: ~N[2027-03-01 09:00:00],
  repeat: %{every: "week", weekdays: [1, 3], until: ~D[2027-06-30]}
}
```

A move then has `repeat_day`. Keep the message and ask, or decide yourself:

```elixir
def handle_event("move", %{"repeat_day" => _day} = params, socket),
  do: {:noreply, assign(socket, asked: params)}

def handle_event("answer", %{"which" => which}, socket) when which in ["one", "all"] do
  events = EventCalendar.move(socket.assigns.events, socket.assigns.asked, repeat: which)
  {:noreply, assign(socket, events: events, asked: nil)}
end
```

For a reminder or a report, `MojaUI.Repeat.expand(events, from, to)` gives the same days.

## Lanes

```heex
<.event_calendar
  id="rooms"
  label="Rooms"
  view="lanes"
  events={@events}
  lanes={[%{value: "hall", label: "Hall", note: "60 seats"}, %{value: "store", label: "Store room"}]}
  on_move="move"
/>
```

An event says where it is with `lane: "hall"`, and a move sends the new `lane`.

## Time zones

Elixir knows only UTC. For any other zone, add a time zone database to your app, such as the package `tz`, and name it in `config/config.exs`:

```elixir
config :elixir, :time_zone_database, Tz.TimeZoneDatabase
```

Then `time_zone="Africa/Nairobi"` shows every `DateTime` by the clock there. Without a database this raises an error that says what is missing.
