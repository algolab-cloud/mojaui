defmodule Parity.Cases.EventCalendar do
  use Parity.Cases
  import MojaUI.Components.EventCalendar

  def cases do
    events = [
      %{
        value: "all",
        label: "Offsite",
        category: "team",
        start: ~D[2027-03-09],
        end: ~D[2027-03-11]
      },
      %{
        value: "meet",
        label: "Standup",
        category: "team",
        icon: "bell",
        badge: "30m",
        note: "Main room",
        start: ~N[2027-03-10 09:00:00],
        end: ~N[2027-03-10 09:30:00]
      },
      %{
        value: "long",
        label: "Workshop",
        tone: "chart-2",
        avatars: [%{name: "Amina Juma", tone: "chart-3"}],
        disabled: true,
        start: ~N[2027-03-10 10:00:00],
        end: ~N[2027-03-10 12:00:00]
      }
    ]

    cats = [%{value: "team", label: "Team", tone: "chart-1"}]

    assigns = %{events: events, cats: cats}

    [
      {"static month", ~H|<.event_calendar
  id="ec"
  label="Diary"
  date={~D[2027-03-10]}
  now={~N[2027-03-10 10:00:00]}
  events={@events}
  categories={@cats}
/>|},
      {"variable weeks and week numbers",
       ~H"""
       <.event_calendar
         id="ec"
         label="Diary"
         date={~D[2027-03-10]}
         now={~N[2027-03-10 10:00:00]}
         events={@events}
         fixed_weeks={false}
         week_numbers
         mark_days_off
         days_off={[6, 7, ~D[2027-03-10]]}
       />
       """},
      {"days view no shortcuts no now line",
       ~H"""
       <.event_calendar
         id="ec"
         label="Diary"
         date={~D[2027-03-10]}
         view="days"
         day_count={3}
         now={~N[2027-03-10 10:00:00]}
         now_line={false}
         shortcuts={false}
         week_numbers
         events={@events}
         on_navigate="go"
       />
       """},
      {"agenda empty", ~H|<.event_calendar
  id="ec"
  label="Diary"
  date={~D[2027-03-10]}
  view="agenda"
  now={~N[2027-03-10 10:00:00]}
  events={[]}
/>|},
      {"agenda loading", ~H|<.event_calendar
  id="ec"
  label="Diary"
  date={~D[2027-03-10]}
  view="agenda"
  now={~N[2027-03-10 10:00:00]}
  events={[]}
  loading
/>|},
      {"week loading with events", ~H|<.event_calendar
  id="ec"
  label="Diary"
  date={~D[2027-03-10]}
  view="week"
  now={~N[2027-03-10 10:00:00]}
  events={@events}
  loading
/>|},
      {"settings with time zones",
       ~H"""
       <.event_calendar
         id="ec"
         label="Diary"
         date={~D[2027-03-10]}
         now={~N[2027-03-10 10:00:00]}
         events={@events}
         on_settings="set"
         on_move="move"
         on_slot_select="slot"
         movable={false}
         resizable={false}
         drawable={false}
         time_zones={[{"UTC", "Etc/UTC"}]}
       />
       """}
    ]
  end
end
