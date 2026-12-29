## Matumizi

```heex
<.event_calendar
  id="diary"
  label="Shajara"
  date={@date}
  view={@view}
  events={@events}
  on_navigate="show"
/>
```

Mishale na mionekano inatuma `on_navigate` tu. Hakuna kinachobadilika mpaka ujibu:

```elixir
def handle_event("show", %{"date" => date, "view" => view}, socket),
  do: {:noreply, assign(socket, date: date, view: view)}
```

Tukio lenye saa lina `NaiveDateTime`; la siku nzima lina `Date`, na `end` ni siku yake ya mwisho.

```elixir
[
  %{value: "1", label: "Mkutano wa asubuhi", start: ~N[2027-03-10 09:00:00], end: ~N[2027-03-10 10:30:00]},
  %{value: "2", label: "Mafunzo", start: ~D[2027-03-12], end: ~D[2027-03-13]}
]
```

Pakia matukio yanayoonekana tu: `period/3` inatoa siku ya kwanza na ya mwisho ya mwonekano.

## Muundo

```text
event_calendar
├── :actions (mwisho wa upau)
├── :event, :let={event} (mionekano ya saa na ajenda)
├── :lane, :let={lane} (kichwa cha safu)
└── :footer (safu ya chini)
```

## Hamisha matukio

Kwa `on_move` tukio linaweza kuburutwa, au kuhamishwa kwa `Shift` na vitufe vya mishale:

```heex
<.event_calendar
  id="diary"
  label="Shajara"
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

Ncha mbili zinaburutwa pia, au zinahamishwa kwa `Alt + Shift` na `Ctrl + Shift` pamoja na vitufe vya mishale; tukio lilelile linatumwa. `resizable={false}` inazima hilo.

Kukataa uhamisho, acha `events` zilivyokuwa: tukio linarudi. Eleza sababu kando ya kalenda au kwa taarifa.

## Pakia kinachoonekana

Leta matukio ya siku zilizo kwenye skrini, na ushikilie nafasi yake kwa sasa:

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
<.event_calendar id="diary" label="Shajara" events={@events} loading={@loading} on_navigate="show" />
```

## Mwonekano wa tukio

Rangi inatoka kwa `tone`, au kwa `category` ya tukio, ambayo pia inatengeneza ufunguo wa rangi. Nukta iko kabla ya maandishi; `icon` au `avatars` zinachukua nafasi yake, na `badge` iko mwishoni:

```elixir
[
  %{value: "1", label: "Michoro", tone: "chart-5", icon: "palette", start: ~D[2027-03-10], end: ~D[2027-03-12]},
  %{value: "2", label: "Mapitio", avatars: [%{name: "Amina Juma"}], start: ~N[2027-03-10 11:00:00]},
  %{value: "3", label: "Simu", badge: "30m", start: ~N[2027-03-10 14:00:00]}
]
```

## Mipangilio

`on_settings` inaongeza kitufe "Mipangilio". Unatunza ramani na kuipa kalenda:

```heex
<.event_calendar id="diary" label="Shajara" events={@events} on_settings="settings" {@settings} />
```

```elixir
def handle_event("settings", params, socket),
  do: {:noreply, update(socket, :settings, &MojaUI.Components.EventCalendar.settings(&1, params))}
```

Anza na `%{}`, au na chaguo za mtu za mara ya mwisho. Kila mpangilio ni sifa pia, kwa hiyo `week_numbers` au `weekends={false}` zinafanya kazi bila kitufe.

## Saa ya sasa

Toa `now` kwa saa za mahali alipo mtu. Bila hiyo mstari unaonyesha saa ya seva.

## Matukio yanayojirudia

Lipe tukio kanuni. `weekdays` zinaanza na 1, Jumatatu, hadi 7:

```elixir
%{
  value: "standup",
  label: "Mkutano wa asubuhi",
  start: ~N[2027-03-01 08:30:00],
  end: ~N[2027-03-01 09:00:00],
  repeat: %{every: "week", weekdays: [1, 3], until: ~D[2027-06-30]}
}
```

Uhamisho wake una `repeat_day`. Hifadhi ujumbe na uulize, au amua mwenyewe:

```elixir
def handle_event("move", %{"repeat_day" => _day} = params, socket),
  do: {:noreply, assign(socket, asked: params)}

def handle_event("answer", %{"which" => which}, socket) when which in ["one", "all"] do
  events = EventCalendar.move(socket.assigns.events, socket.assigns.asked, repeat: which)
  {:noreply, assign(socket, events: events, asked: nil)}
end
```

Kwa kikumbusho au ripoti, `MojaUI.Repeat.expand(events, from, to)` inatoa siku zilezile.

## Safu

```heex
<.event_calendar
  id="rooms"
  label="Vyumba"
  view="lanes"
  events={@events}
  lanes={[%{value: "hall", label: "Ukumbi", note: "Viti 60"}, %{value: "store", label: "Stoo"}]}
  on_move="move"
/>
```

Tukio linasema liko wapi kwa `lane: "hall"`, na uhamisho unatuma `lane` mpya.

## Kanda za saa

Elixir inajua UTC pekee. Kwa ukanda mwingine, ongeza hifadhidata ya kanda za saa kwenye programu yako, kama kifurushi `tz`, na uitaje kwenye `config/config.exs`:

```elixir
config :elixir, :time_zone_database, Tz.TimeZoneDatabase
```

Kisha `time_zone="Africa/Nairobi"` inaonyesha kila `DateTime` kwa saa ya huko. Bila hifadhidata inatoa kosa linalosema kinachokosekana.
