defmodule MojaUIDocs.Components.EventCalendarTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.EventCalendar

  @events [
    %{value: "fair", label: "Fair", start: ~D[2027-03-09], end: ~D[2027-03-11], tone: "info"},
    %{value: "a", label: "A", start: ~N[2027-03-10 09:00:00], end: ~N[2027-03-10 12:00:00]},
    %{value: "b", label: "B", start: "2027-03-10T10:00:00", end: "2027-03-10T11:00:00"},
    %{"value" => "c", "label" => "C", "start" => ~N[2027-03-10 13:00:00], "category" => "x"}
  ]

  defp calendar(assigns) do
    assigns =
      Map.merge(
        %{
          view: "month",
          events: @events,
          on_navigate: "show",
          on_select: nil,
          on_slot_select: nil,
          on_move: nil,
          opts: []
        },
        assigns
      )

    rendered_to_string(~H"""
    <EventCalendar.event_calendar
      id="c"
      label="Diary"
      date="2027-03-10"
      now={~N[2027-03-10 12:00:00]}
      view={@view}
      events={@events}
      categories={[%{value: "x", label: "Other", tone: "chart-2"}]}
      on_navigate={@on_navigate}
      on_select={@on_select}
      on_slot_select={@on_slot_select}
      on_move={@on_move}
      target="#box"
      class="p-8"
      {@opts}
    />
    """)
  end

  defp calendar_on(date, events, opts) do
    assigns = %{date: date, events: events, opts: Keyword.merge([view: "week"], opts)}

    rendered_to_string(~H"""
    <EventCalendar.event_calendar id="c" label="Diary" date={@date} events={@events} {@opts} />
    """)
  end

  defp en(assigns \\ %{}), do: with_locale("en", fn -> calendar(assigns) end)
  defp sw(assigns), do: with_locale("sw", fn -> calendar(assigns) end)

  defp all(html, selector, name),
    do: html |> LazyHTML.from_fragment() |> LazyHTML.query(selector) |> LazyHTML.attribute(name)

  defp days(html) do
    html
    |> LazyHTML.from_fragment()
    |> LazyHTML.query("[data-slot=event-calendar-month] [data-day]")
    |> LazyHTML.attribute("data-day")
  end

  test "the month has whole weeks, from Sunday in English and Monday in Kiswahili" do
    assert [first | _] = days = days(en())
    assert first == "2027-02-28"
    assert List.last(days) == "2027-04-10"
    assert hd(days(sw(%{}))) == "2027-03-01"
    assert length(days) == 42
    assert List.last(days(en(%{opts: [fixed_weeks: false]}))) == "2027-04-03"
    assert length(days(en(%{opts: [weekends: false]}))) == 30
    assert hd(days(en(%{opts: [week_starts_on: 6]}))) == "2027-02-27"
  end

  test "texts in both languages, and the caller's class" do
    html = en()
    assert html =~ "March 2027"
    assert html =~ "Wednesday 10 March, 4 events"
    assert "p-8" in classes(html, "#c")
    html = sw(%{})
    assert html =~ "Machi 2027"
    assert html =~ "Jumatano 10 Machi, Matukio 4"
    assert en(%{view: "agenda", events: []}) =~ "Nothing planned."
    assert sw(%{view: "agenda", events: []}) =~ "Hakuna kilichopangwa."
  end

  test "an event over days is one bar, in one line, and ends at the end of the week" do
    html = en()
    assert html =~ ~r/id="c-event-fair-0"/
    refute html =~ "c-event-fair-1"
    # Three of seven columns and the two lines between them.
    assert html =~ "grid-row: 1; width: calc(300% + 2 * var(--border-width))"

    long = [%{value: "l", label: "L", start: ~D[2027-03-12], end: ~D[2027-03-16]}]
    html = en(%{events: long})
    assert html =~ "c-event-l-0"
    assert html =~ "c-event-l-1"
  end

  test "what has no room is behind a button that opens the rest" do
    html = en(%{opts: [max_events: 2]})
    more = "#c-more-2027-03-10"
    assert attr_of(html, more, "aria-label") == "2 more on Wednesday 10 March"
    assert attr_of(html, more, "popovertarget") == "c-more"
    assert attr_of(html, more, "hidden") == nil
    assert attr_of(html, "#c-more-2027-03-11", "hidden") == ""
    assert attr_of(html, "#c-weeks", "data-lines") == "2"
    # The events are in the page, so that the browser can show those it has room for.
    assert attr_of(html, "li[hidden] > #c-event-b-0", "data-event") == "b"
    assert attr_of(html, "li:not([hidden]) > #c-event-a-0", "data-event") == "a"
    # Without a number the browser counts.
    assert attr_of(en(), "#c-weeks", "data-lines") == nil
    refute en(%{on_navigate: nil}) =~ "phx-click"
  end

  test "the arrows, today and the views send a date and a view" do
    html = en(%{view: "week"})
    assert attr_of(html, "#c-next", "phx-click") == "show"
    assert attr_of(html, "#c-next", "phx-target") == "#box"
    assert attr_of(html, "#c-next", "phx-value-date") == "2027-03-17"
    assert attr_of(html, "#c-previous", "phx-value-date") == "2027-03-03"
    assert attr_of(html, "#c-previous", "aria-label") == "Previous week"
    assert attr_of(en(), "#c-next", "phx-value-date") == "2027-04-01"
    assert attr_of(html, "#c-today", "phx-value-view") == "week"

    day = "[role=menu] [data-key=d]"
    assert attr_of(html, day, "phx-click") == "show"
    assert attr_of(html, day, "phx-target") == "#box"
    assert attr_of(html, day, "phx-value-view") == "day"
    assert attr_of(html, day, "phx-value-date") == "2027-03-10"
    assert attr_of(html, day, "aria-checked") == "false"
    assert attr_of(html, "[role=menu] [data-key=w]", "aria-checked") == "true"
  end

  test "the menu has the views in order, each with its key" do
    keys = fn html -> all(html, "[role=menu] [role=menuitemradio]", "data-key") end
    assert keys.(en()) == ~w(m w d 5 a)
    assert keys.(en(%{opts: [lanes: [%{value: 1, label: "One"}]]})) == ~w(m w d 5 a g)
    assert en() =~ "5 days"
    assert sw(%{}) =~ "Siku 5"
    assert keys.(en(%{opts: [day_count: 3, views: ["days", "week"]]})) == ~w(3 w)

    html = en(%{opts: [shortcuts: false]})
    assert keys.(html) == []
    refute html =~ "<kbd"
    assert attr_of(html, "#c", "data-shortcuts") == nil
    # One view leaves nothing to choose.
    refute en(%{opts: [views: ["month"]]}) =~ "role=\"menu\""
  end

  test "some days, from the date, over the weekend when it is not shown" do
    html = en(%{view: "days"})

    assert all(html, "[data-from][role=group]", "data-day") ==
             ~w(2027-03-10 2027-03-11 2027-03-12 2027-03-13 2027-03-14)

    assert attr_of(html, "#c-next", "phx-value-date") == "2027-03-15"
    assert attr_of(html, "#c-previous", "phx-value-date") == "2027-03-05"

    html = en(%{view: "days", opts: [weekends: false, day_count: 4]})
    assert List.last(all(html, "[data-from][role=group]", "data-day")) == "2027-03-15"
    assert attr_of(html, "#c-next", "phx-value-date") == "2027-03-16"

    assert EventCalendar.period("days", ~D[2027-03-10], day_count: 4, weekends: false) ==
             {~D[2027-03-10], ~D[2027-03-15]}

    assert EventCalendar.period("lanes", ~D[2027-03-10]) == {~D[2027-03-10], ~D[2027-03-10]}
  end

  test "week numbers, days off, the add button and the line of the present time" do
    refute en() =~ "event-calendar-week-number"
    html = en(%{on_slot_select: "new", opts: [week_numbers: true, add_button: true]})
    # The week from Sunday 7 to Saturday 13 March is week 10, that of its Thursday.
    assert html =~ "Week 10"
    assert html =~ "W10"
    assert sw(%{opts: [week_numbers: true]}) =~ "Wiki ya 10"

    assert attr_of(html, "#c-add-2027-03-10", "aria-label") ==
             "Add an event on Wednesday 10 March"

    assert attr_of(html, "#c-add-2027-03-10", "phx-value-start") == "2027-03-10"
    refute en(%{opts: [add_button: true]}) =~ "c-add-"
    assert en(%{view: "week", opts: [week_numbers: true]}) =~ "Week 10"

    assert all(html, "[data-off]", "data-day") == []
    html = en(%{opts: [mark_days_off: true, days_off: [7, ~D[2027-03-10]]]})

    assert all(html, "[data-off]", "data-day") ==
             ~w(2027-02-28 2027-03-07 2027-03-10 2027-03-14 2027-03-21 2027-03-28 2027-04-04)

    assert length(all(en(%{view: "week"}), "[data-slot=event-calendar-now]", "id")) == 7

    assert all(
             en(%{view: "week", opts: [now_line: false]}),
             "[data-slot=event-calendar-now]",
             "id"
           ) == []
  end

  test "an event has a dot, an icon or people before it, and a badge" do
    base = %{value: "e", label: "E", start: ~N[2027-03-10 09:00:00]}
    html = en(%{events: [base]})
    assert html =~ "size-1.5"
    assert html =~ ~r/>\s*09:00\s*</
    assert attr_of(html, "#c-event-e-0", "style") == "--tone: var(--primary)"

    html = en(%{events: [Map.merge(base, %{icon: "star", badge: "30m"})]})
    assert html =~ "30m"
    refute html =~ ~r/>\s*09:00\s*</

    people = [%{name: "Amina Juma", tone: "chart-2"}, %{"name" => "Neema"}]
    html = en(%{events: [Map.put(base, :avatars, people)]})
    assert html =~ "AJ"
    assert html =~ "--tone: var(--chart-2)"
    assert html =~ "With Amina Juma, Neema</span>"
    assert sw(%{events: [Map.put(base, :avatars, people)]}) =~ "Pamoja na Amina Juma, Neema"
  end

  test "the ends can be stretched, each on its own, where the event ends" do
    html = en(%{on_move: "move"})
    assert attr_of(html, "#c-event-fair-0", "data-stretch") == "side"
    assert all(html, "#c-event-fair-0 [data-resize]", "data-resize") == ["start", "end"]
    # In a month one with hours is moved, not stretched.
    assert attr_of(html, "#c-event-a-0", "data-stretch") == nil

    html = en(%{view: "day", on_move: "move"})
    assert attr_of(html, "#c-event-a-0", "data-stretch") == "height"
    # The fair began on the day before and goes on.
    assert all(html, "#c-event-fair-0 [data-resize]", "data-resize") == []

    html = en(%{view: "day", on_move: "move", opts: [movable: false]})
    assert attr_of(html, "#c-event-a-0", "data-movable") == nil
    assert attr_of(html, "#c-event-a-0", "data-stretch") == "height"
    refute html =~ "Hold Shift"
    refute en(%{view: "day", on_move: "move", opts: [resizable: false]}) =~ "data-resize"
    refute en(%{view: "day"}) =~ "data-resize"
  end

  test "the agenda says when an event over days begins and ends" do
    events = [
      %{value: "n", label: "N", start: ~N[2027-03-10 20:00:00], end: ~N[2027-03-12 09:00:00]}
    ]

    html = en(%{view: "agenda", events: events})
    assert html =~ "From 20:00"
    assert html =~ "Until 09:00"
    assert html =~ "All day"
    assert html =~ "11 March 2027"
    assert sw(%{view: "agenda", events: events}) =~ "Hadi 09:00"
  end

  describe "settings" do
    test "a button only with the event, and every choice sends one setting" do
      refute en() =~ "Settings"
      html = en(%{on_move: "move", on_slot_select: "new", opts: [on_settings: "set"]})

      assert all(html, "[role=tab]", "id") ==
               ~w(c-settings-tab-view c-settings-tab-hours c-settings-tab-behaviour c-settings-tab-region)

      assert attr_of(html, "#c-set-weekends", "phx-click") == "set"
      assert attr_of(html, "#c-set-weekends", "phx-target") == "#box"
      assert attr_of(html, "#c-set-weekends", "phx-value-setting") == "weekends"
      assert attr_of(html, "#c-set-weekends", "phx-value-to") == "false"
      assert attr_of(html, "#c-set-week_numbers", "phx-value-to") == "true"
      assert attr_of(html, "#c-set-week_starts_on-form", "phx-change") == "set"
      assert attr_of(html, "#c-settings-reset", "phx-value-reset") == "true"
      assert length(all(html, "[role=switch]", "id")) == 8
      refute html =~ "c-set-time_zone"

      html = sw(%{opts: [on_settings: "set", time_zones: ["Etc/UTC"]]})
      assert html =~ "Mipangilio"
      assert html =~ "c-set-time_zone"
      # Nothing can be moved, so there is nothing to say about it.
      assert length(all(html, "[role=tab]", "id")) == 3
      refute html =~ "c-set-step"
      refute html =~ "c-set-slot_minutes"
    end

    test "settings/2 keeps what it knows" do
      set = &EventCalendar.settings(&1, %{"setting" => &2, "to" => &3})
      assert set.(%{}, "weekends", "false") == %{weekends: false}

      assert set.(%{weekends: false}, "week_starts_on", "6") == %{
               weekends: false,
               week_starts_on: 6
             }

      assert set.(%{}, "time_format", "12") == %{time_format: "12"}
      assert set.(%{}, "time_zone", "Etc/UTC") == %{time_zone: "Etc/UTC"}

      for {name, to} <- [
            {"weekends", "x"},
            {"events", "true"},
            {"week_starts_on", "9"},
            {"first_hour", "24"},
            {"last_hour", "0"},
            {"last_hour", "25"},
            {"interval", "7"},
            {"slot_minutes", "0"},
            {"step", "-5"},
            {"time_zone", "Mars"}
          ],
          do: assert(set.(%{movable: false}, name, to) == %{movable: false})

      for {name, to} <- [first_hour: 8, last_hour: 17, interval: 30, slot_minutes: 60, step: 5],
          do: assert(set.(%{}, to_string(name), to_string(to)) == %{name => to})

      assert EventCalendar.settings(%{weekends: false}, %{"reset" => "true"}) == %{}
      assert EventCalendar.settings(%{weekends: false}, %{}) == %{weekends: false}
    end
  end

  test "the hours of a day follow the settings, whatever comes first" do
    day = &all(en(%{view: "day", opts: &1}), "[data-from][role=group]", &2)
    assert day.([first_hour: 8, last_hour: 17], "data-from") == ["480"]
    assert day.([first_hour: 8, last_hour: 17], "data-to") == ["1020"]
    # An end that is not after the beginning leaves an hour.
    assert day.([first_hour: 18, last_hour: 17], "data-to") == ["1140"]
    assert day.([first_hour: 23, last_hour: 24], "data-to") == ["1440"]

    html = en(%{view: "day", on_move: "move", opts: [on_settings: "set", step: 20]})
    values = &all(html, "#c-set-#{&1} option", "value")
    assert List.last(values.("first_hour")) == "23"
    assert hd(values.("last_hour")) == "1"
    # A step of the caller's own can be chosen too.
    assert values.("step") == ~w(5 10 15 20 30 60)
    assert html =~ "1 hour"
    # The last hour ends at midnight, not at noon.
    html = en(%{view: "day", opts: [on_settings: "set", time_format: "12"]})
    assert html =~ ~r{value="24"[^>]*>\s*12:00 AM}
    assert html =~ ~r{value="12"[^>]*>\s*12:00 PM}
    html = en(%{view: "day", on_move: "move", opts: [on_settings: "set", step: 20]})
    assert html =~ "20 minutes"
  end

  test "a date to go to is under the title" do
    html = en()
    assert attr_of(html, "#c-go", "popovertarget") == "c-dates"
    assert attr_of(html, "#c-go", "aria-haspopup") == "dialog"
    assert attr_of(html, "#c-dates", "aria-label") == "Go to a date"
    assert attr_of(html, "#c", "data-on-go") =~ "show"
    assert sw(%{}) =~ "Nenda kwenye tarehe"
    # Nothing to go to without the event, and the title is there all the same.
    html = en(%{on_navigate: nil})
    refute html =~ "c-dates"
    assert html =~ "March 2027"
  end

  test "while the events are loading their place is held" do
    for view <- ~w(month week day agenda) do
      html = en(%{view: view, events: [], opts: [loading: true]})
      assert attr_of(html, "#c", "aria-busy") == "true"
      assert html =~ "data-slot=\"skeleton\""
      refute html =~ "Nothing planned"
      refute en(%{view: view, events: []}) =~ "skeleton"
      # The old events stay, fainter.
      html = en(%{view: view, opts: [loading: true]})
      refute html =~ "data-slot=\"skeleton\""
      faint = "[data-slot^=event-calendar].opacity-60, .opacity-60[data-weeks]"
      assert [_one] = all(html, faint, "id")
      assert all(en(%{view: view}), faint, "id") == []
    end

    assert sw(%{opts: [loading: true]}) =~ "Inapakia"

    # The line that is read out is there from the start, and empty until then.
    status = fn html ->
      html |> LazyHTML.from_fragment() |> LazyHTML.query("#c-loading") |> LazyHTML.text()
    end

    assert String.trim(status.(en(%{opts: [loading: true]}))) == "Loading"
    assert String.trim(status.(en())) == ""
    assert attr_of(en(), "#c", "aria-busy") == nil
  end

  test "events that overlap lie partly over each other, and others have all the width" do
    html = en(%{view: "day"})

    style = fn id ->
      html
      |> LazyHTML.from_fragment()
      |> LazyHTML.query("div:has(> div > ##{id})")
      |> LazyHTML.attribute("style")
      |> hd()
    end

    assert style.("c-event-a-0") =~ "inset-inline-start: 0.0%; width: 100.0%"
    assert style.("c-event-b-0") =~ "inset-inline-start: 33.3333%; width: 66.6667%"
    assert style.("c-event-c-0") =~ "inset-inline-start: 0.0%; width: 100.0%"
    assert style.("c-event-a-0") =~ "top: 37.5%; height: 12.5%"
    # The line of the present time is at noon.
    assert attr_of(html, "#c-now", "style") == "top: 50.0%"
    # Two lines of the first one can be seen before the other one lies over it.
    assert attr_of(html, "#c-event-a-0 [data-body]", "style") == "--lines: 3; --title: 2"
  end

  test "events that begin together share the width" do
    events = [
      %{value: "a", label: "A", start: ~N[2027-03-10 09:00:00], end: ~N[2027-03-10 12:00:00]},
      %{value: "b", label: "B", start: ~N[2027-03-10 09:15:00], end: ~N[2027-03-10 11:00:00]}
    ]

    html = en(%{view: "day", events: events})
    assert html =~ "inset-inline-start: 0.0%; width: 50.0%"
    assert html =~ "inset-inline-start: 50.0%; width: 50.0%"
  end

  test "the clock has 24 or 12 hours" do
    assert en(%{view: "day"}) =~ "09:00 – 12:00"
    html = en(%{view: "day", opts: [time_format: "12"]})
    assert html =~ "9:00 AM – 12:00 PM"
  end

  test "an event is a button only when it does something, and says its category" do
    assert en(%{opts: [max_events: 4]}) =~ ~r/<div[^>]*id="c-event-c-0"/
    html = en(%{on_select: "pick", opts: [max_events: 4]})
    assert attr_of(html, "button#c-event-c-0", "phx-value-item") == "c"
    assert attr_of(html, "#c-event-c-0", "aria-label") == nil
    assert html =~ "Wednesday 10 March, 13:00 – 14:00, Other</span>"
    assert attr_of(html, "#c-event-c-0", "data-movable") == nil

    html = en(%{on_move: "move", opts: [max_events: 4]})
    assert attr_of(html, "#c-event-c-0", "data-start") == "2027-03-10T13:00:00"
    assert attr_of(html, "#c-event-c-0", "data-end") == "2027-03-10T14:00:00"
    assert attr_of(html, "#c-event-fair-0", "data-end") == "2027-03-11"
    assert attr_of(html, "#c-event-c-0", "aria-describedby") == "c-help"

    assert html |> attr_of("#c", "data-on-move") |> JSON.decode!() ==
             [["push", %{"event" => "move", "target" => "#box"}]]
  end

  test "free times are one tab stop" do
    html = en(%{view: "week", on_slot_select: "new"})
    assert attr_of(html, "[data-cell][tabindex='0']", "id") == "c-slot-2027-03-10-420"
    assert attr_of(html, "#c-slot-2027-03-10-420", "phx-value-end") == "2027-03-10T07:30:00"
    # Not at a time that an event is on, when there is a free one.
    later = en(%{view: "week", on_slot_select: "new", opts: [scroll_to: 9]})
    assert attr_of(later, "[data-cell][tabindex='0']", "id") == "c-slot-2027-03-10-720"
    stops = html |> LazyHTML.from_fragment() |> LazyHTML.query("[data-cell][tabindex='0']")
    assert Enum.count(stops) == 1
  end

  test "an unknown tone raises" do
    assert_raise ArgumentError, ~r/pink/, fn ->
      calendar(%{events: [%{value: 1, label: "x", start: ~D[2027-03-10], tone: "pink"}]})
    end
  end

  test "period/3 is what the views show" do
    with_locale("en", fn ->
      assert EventCalendar.period("month", "2027-03-10") == {~D[2027-02-28], ~D[2027-04-10]}

      assert EventCalendar.period("week", ~D[2027-03-10], week_starts_on: 1) ==
               {~D[2027-03-08], ~D[2027-03-14]}

      assert EventCalendar.period("agenda", ~D[2027-03-10], agenda_days: 7) ==
               {~D[2027-03-10], ~D[2027-03-16]}
    end)
  end

  test "move/2 writes the new time, and leaves the list alone when it cannot read it" do
    params = %{"item" => "a", "start" => "2027-03-11T09:15:00", "end" => "2027-03-11T12:15:00"}
    moved = Enum.at(EventCalendar.move(@events, params), 1)
    assert %{start: ~N[2027-03-11 09:15:00], end: ~N[2027-03-11 12:15:00], all_day: false} = moved

    whole = %{"item" => "a", "start" => "2027-03-11", "end" => "2027-03-11", "all_day" => true}

    assert %{start: ~D[2027-03-11], all_day: true} =
             Enum.at(EventCalendar.move(@events, whole), 1)

    assert EventCalendar.move(@events, %{params | "start" => "soon"}) == @events
  end

  # Three hours ahead of UTC, which is all that is needed here.
  defmodule Zones do
    @behaviour Calendar.TimeZoneDatabase

    # London, in 2027: summer time from 28 March to 31 October, at one o'clock in UTC.
    @impl true
    def time_zone_period_from_utc_iso_days(at, "Europe/London") do
      {year, month, day, hour, _, _, _} = Calendar.ISO.naive_datetime_from_iso_days(at)

      summer =
        {year, month, day, hour} >= {2027, 3, 28, 1} and
          {year, month, day, hour} < {2027, 10, 31, 1}

      {:ok, london(summer)}
    end

    def time_zone_period_from_utc_iso_days(_at, zone), do: period(zone)

    @impl true
    def time_zone_periods_from_wall_datetime(at, "Europe/London") do
      case {at.year, at.month, at.day, at.hour} do
        {2027, 3, 28, 1} ->
          {:gap, {london(false), ~N[2027-03-28 01:00:00]},
           {london(true), ~N[2027-03-28 02:00:00]}}

        {2027, 10, 31, 1} ->
          {:ambiguous, london(true), london(false)}

        wall ->
          {:ok, london(wall > {2027, 3, 28, 1} and wall < {2027, 10, 31, 1})}
      end
    end

    def time_zone_periods_from_wall_datetime(_at, zone), do: period(zone)

    defp london(true), do: %{utc_offset: 0, std_offset: 3600, zone_abbr: "BST"}
    defp london(false), do: %{utc_offset: 0, std_offset: 0, zone_abbr: "GMT"}

    defp period("Africa/Nairobi"),
      do: {:ok, %{utc_offset: 10_800, std_offset: 0, zone_abbr: "EAT"}}

    defp period(_zone), do: {:error, :time_zone_not_found}
  end

  describe "events that repeat" do
    @series %{
      value: "s",
      label: "S",
      start: ~N[2020-01-06 08:00:00],
      end: ~N[2020-01-06 09:00:00],
      repeat: %{every: "week", weekdays: [1, 3], except: [~D[2027-03-15]]}
    }

    test "is on each of its days, with the day it is in the series" do
      html = en(%{events: [@series], on_move: "move", on_select: "pick"})

      assert all(html, "[data-event=s]", "data-repeat-day") ==
               ~w(2027-03-01 2027-03-03 2027-03-08 2027-03-10 2027-03-17 2027-03-22 2027-03-24 2027-03-29 2027-03-31 2027-04-05 2027-04-07)

      assert attr_of(html, "#c-event-s-2027-03-10-0", "phx-value-repeat_day") == "2027-03-10"
      assert attr_of(html, "#c-event-s-2027-03-10-0", "data-start") == "2027-03-10T08:00:00"
    end

    test "month ends and leap days, in the month they fall in" do
      days = fn rule, start, date ->
        event = %{value: "s", label: "S", start: start, repeat: rule}
        html = with_locale("en", fn -> calendar_on(date, [event], view: "month") end)
        html |> all("[data-event=s]", "data-start") |> Enum.map(&String.slice(&1, 5, 5))
      end

      # April has no 31st: left out, or its last day. The weeks around it show the others.
      month = %{every: "month"}
      assert days.(month, ~D[2027-01-31], ~D[2027-04-10]) == ["03-31"]
      last = Map.put(month, :short, "last")
      assert days.(last, ~D[2027-01-31], ~D[2027-04-10]) == ["03-31", "04-30"]
      assert days.(last, ~D[2027-01-31], ~D[2028-02-10]) == ["01-31", "02-29"]

      year = %{every: "year"}
      assert days.(year, ~D[2024-02-29], ~D[2027-02-10]) == []
      assert days.(year, ~D[2024-02-29], ~D[2028-02-10]) == ["02-29"]
      assert days.(Map.put(year, :short, "last"), ~D[2024-02-29], ~D[2027-02-10]) == ["02-28"]
    end

    test "has a sign, and it is read out in both languages" do
      for view <- ~w(month week agenda) do
        html = en(%{events: [@series], view: view})
        assert html =~ "data-slot=\"event-calendar-repeat\""
        assert html =~ "08:00 – 09:00, Repeats</span>"
      end

      assert sw(%{events: [@series]}) =~ "Linajirudia"
      refute en() =~ "event-calendar-repeat"
      refute en() =~ "Repeats"
      refute en(%{on_select: "pick"}) =~ "repeat_day"
    end

    test "move/3 changes the one day, or all of them" do
      params = %{
        "item" => "s",
        "repeat_day" => "2027-03-10",
        "start" => "2027-03-11T10:00:00",
        "end" => "2027-03-11T11:00:00",
        "all_day" => false
      }

      starts = fn events ->
        html = en(%{view: "week", events: events})
        all(html, "[data-event=s]", "data-start")
      end

      assert starts.(EventCalendar.move([@series], params)) ==
               ["2027-03-08T08:00:00", "2027-03-11T10:00:00"]

      assert starts.(EventCalendar.move([@series], params, repeat: "all")) ==
               ["2027-03-09T10:00:00", "2027-03-11T10:00:00"]

      assert EventCalendar.move([@series], %{params | "repeat_day" => "soon"}) == [@series]

      # A list with the days that were worked out before.
      days = MojaUI.Repeat.expand([@series], ~D[2027-03-08], ~D[2027-03-10])

      assert [%{start: ~N[2027-03-08 08:00:00]}, %{start: ~N[2027-03-11 10:00:00]}] =
               EventCalendar.move(days, params)
    end
  end

  describe "lanes" do
    @lanes [%{value: "one", label: "Van one", note: "Blue"}, %{value: 2, label: "Van two"}]
    @loads [
      %{value: "x", label: "X", lane: "one", start: ~N[2027-03-10 09:00:00]},
      %{value: "y", label: "Y", lane: 2, start: ~N[2027-03-10 09:00:00]},
      %{value: "w", label: "W", lane: "2", start: ~D[2027-03-09], end: ~D[2027-03-10]}
    ]

    defp lanes(assigns \\ %{}) do
      Map.merge(
        %{
          view: "lanes",
          events: @loads,
          on_move: "move",
          opts: [lanes: @lanes, lanes_in: ["lanes", "week"]]
        },
        assigns
      )
    end

    test "the day has a named column for each, with its own events over all the width" do
      html = en(lanes())
      assert all(html, "[data-from][role=group]", "data-lane") == ["one", "2"]
      one = "#c-time-2027-03-10-one"
      assert attr_of(html, one, "aria-label") == "Van one, Wednesday 10 March"
      assert all(html, "#{one} [data-event]", "data-event") == ["x"]
      assert all(html, "#c-whole-2027-03-10-2 [data-event]", "data-event") == ["w"]
      assert html =~ "min-width: calc(4.5rem + 288px)"
      assert html =~ "inset-inline-start: 0.0%; width: 100.0%"
      assert html =~ "Blue"
      assert attr_of(html, "#c-event-y-0", "data-when") =~ "Van two, Wednesday 10 March, 09:00"
    end

    test "the week divides every day" do
      html = en(lanes(%{view: "week"}))
      assert length(all(html, "[data-from][role=group]", "data-lane")) == 14
      assert html |> all("[data-head] [style*='span 2']", "class") |> Enum.at(1) =~ "border-s"
      # Of an event over two days there is a part on each, with a name of its own.
      assert all(html, "[data-event=w]", "id") == ["c-event-w-0", "c-event-w-1"]
    end

    test "an event without a lane, or with one that is gone, has a last column" do
      lost = [%{value: "n", label: "N", lane: "gone", start: ~N[2027-03-10 09:00:00]}]
      html = en(lanes(%{events: @loads ++ lost}))
      assert all(html, "[data-from][role=group]", "data-lane") == ["one", "2", ""]
      assert html =~ "Not assigned"
      assert sw(lanes(%{events: lost})) =~ "Halijapangiwa"
      refute en(lanes()) =~ "Not assigned"
    end

    test "free times name their lane and are one tab stop, and a move writes the lane" do
      html = en(lanes(%{on_slot_select: "new"}))
      assert all(html, "[data-cell][tabindex='0']", "id") == ["c-slot-2027-03-10-one-420"]
      slot = "#c-slot-2027-03-10-2-420"
      assert attr_of(html, slot, "phx-value-lane") == "2"
      assert attr_of(html, slot, "aria-label") == "Van two, Wednesday 10 March, 07:00"

      params = %{
        "item" => "x",
        "start" => "2027-03-10T09:00:00",
        "end" => "2027-03-10T10:00:00",
        "lane" => "2"
      }

      assert [%{lane: "2"} | _] = EventCalendar.move(@loads, params)
      assert [%{lane: "one"} | _] = EventCalendar.move(@loads, Map.delete(params, "lane"))
    end

    test "without lanes there is nothing of them" do
      refute en(%{view: "week", on_slot_select: "new", on_move: "move"}) =~ "lane"
    end
  end

  describe "time_zone" do
    @zone [time_zone: "Africa/Nairobi", time_zone_database: Zones]
    @call %{
      value: "z",
      label: "Z",
      start: ~U[2027-03-10 22:30:00Z],
      end: ~U[2027-03-10 23:30:00Z]
    }

    test "shows a moment by the clock of the zone, and leaves the others" do
      events = [@call, %{value: "t", label: "T", start: "2027-03-10T08:00:00Z"} | @events]
      html = en(%{view: "week", events: events, on_move: "move", opts: @zone})
      assert attr_of(html, "#c-event-z-0", "data-start") == "2027-03-11T01:30:00"
      assert attr_of(html, "#c-event-t-0", "data-start") == "2027-03-10T11:00:00"
      assert attr_of(html, "#c-event-a-0", "data-start") == "2027-03-10T09:00:00"
      assert attr_of(html, "#c-event-fair-0", "data-start") == "2027-03-09"
      assert attr_of(html, "#c", "data-time-zone") == "Africa/Nairobi"
      assert html =~ "EAT"
      assert html =~ "Time zone: Africa/Nairobi"
      # Without it, the clock of the event.
      assert attr_of(en(%{view: "week", events: [@call]}), "#c-event-z-0", "data-start") ==
               "2027-03-10T22:30:00"
    end

    test "a series that is on the day before in its own zone is there" do
      series = Map.put(@call, :repeat, %{every: "week"})
      html = en(%{view: "day", events: [series], opts: @zone})
      assert all(html, "[data-event]", "id") == []

      html =
        en(%{
          view: "week",
          events: [%{series | start: ~U[2027-03-06 22:30:00Z], end: nil}],
          opts: @zone
        })

      assert all(html, "[data-event]", "data-start") == ["2027-03-07T01:30:00"]
    end

    test "over the change to summer time a meeting keeps its hour, and a moment does not" do
      london = [time_zone: "Europe/London", time_zone_database: Zones, week_starts_on: 1]

      meeting = %{
        value: "m",
        label: "M",
        start: ~U[2027-03-22 09:00:00Z],
        end: ~U[2027-03-22 10:00:00Z],
        repeat: %{every: "week", weekdays: [1, 5], time_zone: "Europe/London"}
      }

      show = fn events, date, opts ->
        html = with_locale("en", fn -> calendar_on(date, events, opts) end)
        {all(html, "[data-event]", "data-start"), html}
      end

      # Friday the 26th is still in winter, Monday the 29th in summer: nine on the wall.
      assert {["2027-03-22T09:00:00", "2027-03-26T09:00:00"], html} =
               show.([meeting], ~D[2027-03-24], london)

      assert html =~ "GMT"

      assert {["2027-03-29T09:00:00", "2027-04-02T09:00:00"], html} =
               show.([meeting], ~D[2027-03-31], london)

      assert html =~ "BST"

      # The same series by a clock that never changes: an hour earlier after it.
      nairobi = Keyword.put(london, :time_zone, "Africa/Nairobi")
      assert {["2027-03-22T12:00:00" | _], _} = show.([meeting], ~D[2027-03-24], nairobi)
      assert {["2027-03-29T11:00:00" | _], _} = show.([meeting], ~D[2027-03-31], nairobi)

      # Moved in summer, it is kept in UTC, by the clock of London.
      params = %{
        "item" => "m",
        "repeat_day" => "2027-03-29",
        "start" => "2027-03-29T14:00:00",
        "end" => "2027-03-29T15:00:00",
        "time_zone" => "Europe/London"
      }

      opts = [time_zone_database: Zones]
      [one] = EventCalendar.move([meeting], params, opts)
      assert %{~D[2027-03-29] => %{start: ~U[2027-03-29 13:00:00Z]}} = one.repeat.changed

      [all] = EventCalendar.move([meeting], params, [repeat: "all"] ++ opts)

      assert {["2027-03-22T14:00:00", "2027-03-26T14:00:00"], _} =
               show.([all], ~D[2027-03-24], london)

      assert {["2027-03-29T14:00:00", "2027-04-02T14:00:00"], _} =
               show.([all], ~D[2027-03-31], london)

      # A time without a zone counts by the clock of the rule, wherever it is looked at.
      naive = %{meeting | start: ~N[2027-03-22 09:00:00], end: ~N[2027-03-22 10:00:00]}
      assert {["2027-03-29T11:00:00" | _], _} = show.([naive], ~D[2027-03-31], nairobi)
      from_nairobi = %{params | "time_zone" => "Africa/Nairobi"}
      [one] = EventCalendar.move([naive], from_nairobi, opts)
      assert %{start: ~N[2027-03-29 12:00:00]} = one.repeat.changed[~D[2027-03-29]]
      [all] = EventCalendar.move([naive], from_nairobi, [repeat: "all"] ++ opts)
      assert %{start: ~N[2027-03-22 12:00:00]} = all

      # Dropped on the hour that is not there: an hour later, as clocks do.
      gone = %{params | "start" => "2027-03-28T01:30:00", "end" => "2027-03-28T02:30:00"}
      [one] = EventCalendar.move([meeting], gone, opts)
      assert %{start: ~U[2027-03-28 01:30:00Z]} = one.repeat.changed[~D[2027-03-29]]
    end

    test "move/3 turns the time back into the zone of the event" do
      params = %{
        "item" => "z",
        "start" => "2027-03-11T09:00:00",
        "end" => "2027-03-11T10:00:00",
        "time_zone" => "Africa/Nairobi"
      }

      opts = [time_zone_database: Zones]

      assert [%{start: ~U[2027-03-11 06:00:00Z], end: ~U[2027-03-11 07:00:00Z]}] =
               EventCalendar.move([@call], params, opts)

      # What the browser sends may be anything.
      assert EventCalendar.move([@call], %{params | "time_zone" => "Mars"}, opts) == [@call]
      naive = [%{@call | start: ~N[2027-03-11 06:00:00], end: nil}]

      assert [%{start: ~N[2027-03-11 09:00:00]}] = EventCalendar.move(naive, params, opts)

      series = [Map.put(@call, :repeat, %{every: "day"})]
      params = Map.put(params, "repeat_day", "2027-03-10")
      [moved] = EventCalendar.move(series, params, opts)
      assert %{~D[2027-03-10] => %{start: ~U[2027-03-11 06:00:00Z]}} = moved.repeat.changed
      [moved] = EventCalendar.move(series, params, [repeat: "all"] ++ opts)
      assert moved.start == ~U[2027-03-11 06:00:00Z]
    end

    test "no database, or an unknown zone, says what to do" do
      zone = [time_zone: "Africa/Nairobi", time_zone_database: Calendar.UTCOnlyTimeZoneDatabase]

      assert_raise ArgumentError, ~r/config :elixir, :time_zone_database/, fn ->
        en(%{opts: zone})
      end

      assert_raise ArgumentError, ~r/"Mars"/, fn ->
        en(%{opts: [time_zone: "Mars", time_zone_database: Zones]})
      end

      assert en(%{opts: [time_zone: "Etc/UTC"]}) =~ "March 2027"
    end
  end
end
