## Matumizi

```heex
<.scheduler
  id="crew"
  label="Timu"
  resources={@people}
  events={@jobs}
  date={@date}
  view={@view}
  on_navigate="show"
  on_move="move"
/>
```

Safu na nafasi ni orodha mbili za ramani. Nafasi isiyo na `start` inasubiri kwenye orodha kando ya ubao:

```elixir
people = [
  %{value: "amina", label: "Amina Said", note: "Fundi", group: "Umeme", hours: {8, 17}, days: 1..5},
  %{value: "baraka", label: "Baraka John", off: [%{start: ~D[2027-03-04], end: ~D[2027-03-05], label: "Likizo"}]}
]

jobs = [
  %{value: "1", label: "Nyaya za duka", resource: "amina", start: ~N[2027-03-03 08:00:00], end: ~N[2027-03-03 15:00:00]},
  %{value: "2", label: "Kukagua mita", minutes: 180}
]
```

Ubao unatuma matukio tu. Hakuna kinachobadilika mpaka ujibu:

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

Pakia nafasi zinazoonekana tu: `period/3` inatoa siku ya kwanza na ya mwisho ya mwonekano.

## Muundo

```text
scheduler
├── :actions (mwishoni mwa upau)
├── :resource, :let={resource} (jina la safu)
├── :event, :let={event} (kilichomo kwenye nafasi)
└── :empty (kukiwa hakuna safu)
```

## Nafasi mpya

Kwa `on_slot_select` muda ulio wazi unabonyezwa, au unachorwa kwa kuburuta. `refuse` inasema mara moja safu ikiwa imechukuliwa au haipo:

```heex
<.scheduler
  id="rooms"
  label="Vyumba"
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
  # Fungua fomu, au andika nafasi.
end
```
