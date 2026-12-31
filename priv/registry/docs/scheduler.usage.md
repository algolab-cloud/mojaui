## Usage

```heex
<.scheduler
  id="crew"
  label="Crew"
  resources={@people}
  events={@jobs}
  date={@date}
  view={@view}
  on_navigate="show"
  on_move="move"
/>
```

The rows and the bookings are two lists of maps. A booking without a `start` waits in the list beside the board:

```elixir
people = [
  %{value: "amina", label: "Amina Said", note: "Electrician", group: "Electricity", hours: {8, 17}, days: 1..5},
  %{value: "baraka", label: "Baraka John", off: [%{start: ~D[2027-03-04], end: ~D[2027-03-05], label: "Leave"}]}
]

jobs = [
  %{value: "1", label: "Wire the shop", resource: "amina", start: ~N[2027-03-03 08:00:00], end: ~N[2027-03-03 15:00:00]},
  %{value: "2", label: "Meter check", minutes: 180}
]
```

The board only sends events. Nothing changes until you answer:

```elixir
def handle_event("show", %{"date" => date, "view" => view}, socket),
  do: {:noreply, assign(socket, date: date, view: view)}

def handle_event("move", params, socket) do
  %{jobs: jobs, people: people} = socket.assigns

  if MojaUI.Components.Scheduler.free?(jobs, people, params),
    do: {:noreply, assign(socket, jobs: MojaUI.Components.Scheduler.move(jobs, params))},
    else: {:noreply, socket}
end
```

Load only the bookings on screen: `period/3` gives the first and the last day of a view.

## Composition

```text
scheduler
├── :actions (at the end of the bar)
├── :resource, :let={resource} (the name of a row)
├── :event, :let={event} (what is in a booking)
└── :empty (when there are no rows)
```

## New bookings

With `on_slot_select` a free time can be pressed, or drawn by dragging. `refuse` says at once when a row is taken or away:

```heex
<.scheduler
  id="rooms"
  label="Rooms"
  resources={@rooms}
  events={@bookings}
  view="day"
  first_hour={8}
  last_hour={18}
  refuse={~w(overlap off)}
  on_slot_select="book"
/>
```

```elixir
def handle_event("book", %{"resource" => room, "start" => from, "end" => to}, socket) do
  # Open a form, or write the booking.
end
```
