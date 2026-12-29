defmodule MojaUI.RepeatTest do
  use ExUnit.Case, async: true

  alias MojaUI.Repeat

  # One city with summer time and one without, in 2027: enough to see the clocks change.
  defmodule Zones do
    @behaviour Calendar.TimeZoneDatabase
    @spring ~N[2027-03-28 01:00:00]
    @autumn ~N[2027-10-31 01:00:00]

    @impl true
    def time_zone_period_from_utc_iso_days(iso_days, zone) do
      at = Calendar.ISO.naive_datetime_from_iso_days(iso_days)
      {year, month, day, hour, minute, second, _} = at
      at = NaiveDateTime.new!(year, month, day, hour, minute, second)

      summer =
        NaiveDateTime.compare(at, @spring) != :lt and NaiveDateTime.compare(at, @autumn) == :lt

      period(zone, summer)
    end

    @impl true
    def time_zone_periods_from_wall_datetime(at, "Europe/London" = zone) do
      at =
        at
        |> Map.take(~w(year month day hour minute second)a)
        |> then(&struct!(NaiveDateTime, Map.put(&1, :microsecond, {0, 0})))

      {:ok, winter} = period(zone, false)
      {:ok, summer} = period(zone, true)
      before? = &(NaiveDateTime.compare(at, &1) == :lt)

      cond do
        before?.(~N[2027-03-28 01:00:00]) ->
          {:ok, winter}

        before?.(~N[2027-03-28 02:00:00]) ->
          {:gap, {winter, ~N[2027-03-28 01:00:00]}, {summer, ~N[2027-03-28 02:00:00]}}

        before?.(~N[2027-10-31 01:00:00]) ->
          {:ok, summer}

        before?.(~N[2027-10-31 02:00:00]) ->
          {:ambiguous, summer, winter}

        true ->
          {:ok, winter}
      end
    end

    def time_zone_periods_from_wall_datetime(_at, zone), do: period(zone, false)

    defp period("Europe/London", true),
      do: {:ok, %{utc_offset: 0, std_offset: 3600, zone_abbr: "BST"}}

    defp period("Europe/London", false),
      do: {:ok, %{utc_offset: 0, std_offset: 0, zone_abbr: "GMT"}}

    defp period("Africa/Nairobi", _),
      do: {:ok, %{utc_offset: 10_800, std_offset: 0, zone_abbr: "EAT"}}

    defp period(_zone, _summer), do: {:error, :time_zone_not_found}
  end

  @zones [time_zone_database: Zones]
  @london "Europe/London"

  defp event(start, rule, more \\ %{}),
    do: Map.merge(%{value: "e", label: "E", start: start, repeat: rule}, more)

  defp days(event, from, to, opts \\ []),
    do: [event] |> Repeat.expand(from, to, opts) |> Enum.map(& &1.repeat_day)

  defp starts(event, from, to, opts \\ []),
    do: [event] |> Repeat.expand(from, to, opts) |> Enum.map(& &1.start)

  test "every day, and every third day, also when the range begins in between" do
    assert days(event(~D[2027-03-01], %{every: "day"}), ~D[2027-03-30], ~D[2027-04-02]) ==
             [~D[2027-03-30], ~D[2027-03-31], ~D[2027-04-01], ~D[2027-04-02]]

    assert days(
             event(~D[2027-03-01], %{every: "day", interval: 3}),
             ~D[2027-03-05],
             ~D[2027-03-11]
           ) ==
             [~D[2027-03-07], ~D[2027-03-10]]

    assert days(event(~D[2027-03-10], %{every: "day"}), ~D[2027-03-01], ~D[2027-03-09]) == []
  end

  test "a rule without an end is safe, centuries on" do
    for every <- ~w(day week month year) do
      event = event(~D[2000-01-01], %{every: every, interval: 1})
      assert length(days(event, ~D[2900-01-01], ~D[2900-12-31])) in [365, 52, 53, 12, 1]
    end

    # A rule that never comes true ends too.
    never = event(~D[2027-02-01], %{every: "month", interval: 12, day: 31})
    assert days(never, ~D[2027-01-01], ~D[2900-01-01]) == []
  end

  test "weeks on given days, from strings too, with the start in the middle of the week" do
    event = %{"start" => "2027-03-03", "repeat" => %{"every" => "week", "weekdays" => [5, 1, 3]}}
    [first | _] = all = Repeat.expand([event], "2027-03-01", "2027-03-10")

    assert Enum.map(all, & &1.repeat_day) == [
             ~D[2027-03-03],
             ~D[2027-03-05],
             ~D[2027-03-08],
             ~D[2027-03-10]
           ]

    # The new start is not beside the old one.
    refute is_map_key(first, "start")

    assert days(event(~D[2027-03-03], %{every: "week"}), ~D[2027-03-01], ~D[2027-03-17]) ==
             [~D[2027-03-03], ~D[2027-03-10], ~D[2027-03-17]]
  end

  test "every second week depends on where a week begins" do
    rule = %{every: "week", interval: 2, weekdays: [0, 2]}
    # From a Tuesday. A week from Monday ends with this Sunday; one from Sunday began before it.
    assert days(event(~D[2027-03-02], rule), ~D[2027-03-01], ~D[2027-03-21]) ==
             [~D[2027-03-02], ~D[2027-03-07], ~D[2027-03-16], ~D[2027-03-21]]

    assert days(
             event(~D[2027-03-02], Map.put(rule, :week_starts_on, 0)),
             ~D[2027-03-01],
             ~D[2027-03-21]
           ) ==
             [~D[2027-03-02], ~D[2027-03-14], ~D[2027-03-16]]
  end

  test "the 31st: a short month is left out, or has it on its last day" do
    event = event(~D[2027-01-31], %{every: "month"})

    assert days(event, ~D[2027-01-01], ~D[2027-05-31]) == [
             ~D[2027-01-31],
             ~D[2027-03-31],
             ~D[2027-05-31]
           ]

    event = event(~D[2027-01-31], %{every: "month", short: "last"})

    assert days(event, ~D[2027-01-01], ~D[2027-05-31]) ==
             [~D[2027-01-31], ~D[2027-02-28], ~D[2027-03-31], ~D[2027-04-30], ~D[2027-05-31]]
  end

  test "the second Wednesday, the last Friday, and a fifth Monday that not every month has" do
    range = [~D[2027-03-01], ~D[2027-06-30]]

    monthly = fn rule ->
      apply(&days/3, [event(~D[2027-03-01], Map.put(rule, :every, "month")) | range])
    end

    assert monthly.(%{nth: 2, weekday: 3}) == [
             ~D[2027-03-10],
             ~D[2027-04-14],
             ~D[2027-05-12],
             ~D[2027-06-09]
           ]

    assert monthly.(%{nth: -1, weekday: 5}) == [
             ~D[2027-03-26],
             ~D[2027-04-30],
             ~D[2027-05-28],
             ~D[2027-06-25]
           ]

    assert monthly.(%{nth: 5, weekday: 1}) == [~D[2027-03-29], ~D[2027-05-31]]
    # Without a weekday, the one of the start.
    assert monthly.(%{nth: 1}) == [~D[2027-03-01], ~D[2027-04-05], ~D[2027-05-03], ~D[2027-06-07]]
  end

  test "29 February comes in leap years only, or on the last day of February" do
    event = event(~D[2024-02-29], %{every: "year"})

    assert days(event, ~D[2024-01-01], ~D[2032-12-31]) == [
             ~D[2024-02-29],
             ~D[2028-02-29],
             ~D[2032-02-29]
           ]

    # 2100 has no leap day.
    assert days(event, ~D[2097-01-01], ~D[2104-12-31]) == [~D[2104-02-29]]

    event = event(~D[2024-02-29], %{every: "year", short: "last"})

    assert days(event, ~D[2025-01-01], ~D[2028-12-31]) ==
             [~D[2025-02-28], ~D[2026-02-28], ~D[2027-02-28], ~D[2028-02-29]]
  end

  test "a year can name its month and a weekday" do
    event = event(~D[2027-12-05], %{every: "year", month: 11, nth: 4, weekday: 4})
    assert days(event, ~D[2027-01-01], ~D[2029-12-31]) == [~D[2028-11-23], ~D[2029-11-22]]
  end

  test "until is included, and a time counts by the clock" do
    event = event(~N[2027-03-01 09:00:00], %{every: "day", until: ~D[2027-03-03]})
    assert length(days(event, ~D[2027-03-01], ~D[2027-04-01])) == 3
    until = &event(~N[2027-03-01 09:00:00], %{every: "day", until: &1})

    assert List.last(days(until.("2027-03-03T09:00:00"), ~D[2027-03-01], ~D[2027-04-01])) ==
             ~D[2027-03-03]

    assert List.last(days(until.(~N[2027-03-03 08:59:00]), ~D[2027-03-01], ~D[2027-04-01])) ==
             ~D[2027-03-02]
  end

  test "a day left out is counted too, wherever the range begins" do
    for {rule, all} <- [
          {%{every: "day"}, [~D[2027-03-01], ~D[2027-03-02], ~D[2027-03-03], ~D[2027-03-04]]},
          {%{every: "week"}, [~D[2027-03-01], ~D[2027-03-08], ~D[2027-03-15], ~D[2027-03-22]]},
          {%{every: "month"}, [~D[2027-03-01], ~D[2027-04-01], ~D[2027-05-01], ~D[2027-06-01]]},
          {%{every: "year"}, [~D[2027-03-01], ~D[2028-03-01], ~D[2029-03-01], ~D[2030-03-01]]}
        ] do
      [first, second, third, fourth] = all
      event = event(~D[2027-03-01], Map.merge(rule, %{count: 4, except: [second]}))
      assert days(event, ~D[2027-01-01], ~D[2040-01-01]) == [first, third, fourth]
      assert days(event, third, ~D[2040-01-01]) == [third, fourth]
    end

    # The months without a 31st are not counted: they have none.
    event = event(~D[2027-01-31], %{every: "month", count: 3})

    assert days(event, ~D[2027-01-01], ~D[2028-01-01]) == [
             ~D[2027-01-31],
             ~D[2027-03-31],
             ~D[2027-05-31]
           ]

    assert days(event(~D[2027-01-31], %{every: "day", count: 0}), ~D[2027-01-01], ~D[2028-01-01]) ==
             []
  end

  test "a weekday before the start is not one of the series, and is not counted" do
    event = event(~D[2027-03-03], %{every: "week", weekdays: [1, 3], count: 3})

    assert days(event, ~D[2027-03-01], ~D[2027-04-01]) ==
             [~D[2027-03-03], ~D[2027-03-08], ~D[2027-03-10]]
  end

  test "one changed day goes into the range and out of it, and keeps its name" do
    event =
      event(~N[2027-03-01 09:00:00], %{
        every: "week",
        changed: %{
          "2027-03-08" => %{"start" => "2027-03-20T14:00:00", "label" => "Late"},
          ~D[2027-03-15] => %{start: ~N[2027-03-02 07:00:00], end: ~N[2027-03-02 08:00:00]},
          # Not a day of the series.
          ~D[2027-03-16] => %{start: ~N[2027-03-16 07:00:00]}
        }
      })

    assert [%{label: "Late", repeat_day: ~D[2027-03-08], start: "2027-03-20T14:00:00"}] =
             Repeat.expand([event], ~D[2027-03-19], ~D[2027-03-21])

    assert days(event, ~D[2027-03-08], ~D[2027-03-16]) == []

    assert starts(event, ~D[2027-03-01], ~D[2027-03-07]) == [
             ~N[2027-03-01 09:00:00],
             ~N[2027-03-02 07:00:00]
           ]
  end

  test "one that began before the range and lasts into it" do
    event = event(~D[2027-03-01], %{every: "week"}, %{end: ~D[2027-03-03]})

    assert [%{start: ~D[2027-03-08], end: ~D[2027-03-10]}] =
             Repeat.expand([event], ~D[2027-03-10], ~D[2027-03-11])

    night = event(~N[2027-03-01 22:00:00], %{every: "day"}, %{end: ~N[2027-03-02 06:00:00]})
    assert length(days(night, ~D[2027-03-10], ~D[2027-03-10])) == 2
  end

  test "events without a rule, and days that were made already, stay as they are" do
    plain = %{value: "p", start: ~D[2020-01-01]}
    made = event(~D[2027-03-01], %{every: "day"}, %{repeat_day: ~D[2027-03-01]})
    assert Repeat.expand([plain, made], ~D[2027-03-01], ~D[2027-03-31]) == [plain, made]
  end

  test "nine o'clock stays nine o'clock when the clocks change" do
    start = Repeat.in_zone(~N[2027-03-27 09:00:00], @london, @zones)
    event = event(start, %{every: "day"}, %{end: DateTime.add(start, 3600, :second, Zones)})
    [before, later] = Repeat.expand([event], ~D[2027-03-27], ~D[2027-03-28], @zones)
    assert DateTime.to_iso8601(before.start) == "2027-03-27T09:00:00+00:00"
    assert DateTime.to_iso8601(later.start) == "2027-03-28T09:00:00+01:00"
    assert DateTime.to_iso8601(later.end) == "2027-03-28T10:00:00+01:00"

    # The same event as a database gives it, and as the rule names its zone.
    utc = event(~U[2027-03-27 09:00:00Z], %{every: "day", time_zone: @london})

    assert [~U[2027-03-28 08:00:00Z]] =
             utc
             |> starts(~D[2027-03-28], ~D[2027-03-28], @zones)
             |> Enum.map(&DateTime.shift_zone!(&1, "Etc/UTC"))

    # Without its name it stays in UTC, and needs no database.
    utc = event(~U[2027-03-27 09:00:00Z], %{every: "day"})
    assert starts(utc, ~D[2027-03-28], ~D[2027-03-28]) == [~U[2027-03-28 09:00:00Z]]
  end

  test "a time the clocks leave out is later, and one that comes twice is the first" do
    start = Repeat.in_zone(~N[2027-03-27 01:30:00], @london, @zones)

    event =
      event(start, %{every: "day"}, %{
        end: Repeat.in_zone(~N[2027-03-27 02:00:00], @london, @zones)
      })

    [spring] = Repeat.expand([event], ~D[2027-03-28], ~D[2027-03-28], @zones)
    assert DateTime.to_iso8601(spring.start) == "2027-03-28T02:30:00+01:00"
    # Not before its start.
    assert DateTime.to_iso8601(spring.end) == "2027-03-28T03:00:00+01:00"

    [autumn] = starts(event, ~D[2027-10-31], ~D[2027-10-31], @zones)
    assert DateTime.to_iso8601(autumn) == "2027-10-31T01:30:00+01:00"
  end

  test "a zone needs a database, and the error says what to do" do
    assert_raise ArgumentError, ~r/knows only UTC.*config :elixir, :time_zone_database/s, fn ->
      Repeat.in_zone(~U[2027-03-10 08:00:00Z], "Africa/Nairobi",
        time_zone_database: Calendar.UTCOnlyTimeZoneDatabase
      )
    end

    assert_raise ArgumentError, ~r/"Mars\/Base" is not in the time zone database/, fn ->
      Repeat.in_zone(~N[2027-03-10 08:00:00], "Mars/Base", @zones)
    end

    assert Repeat.in_zone(~U[2027-03-10 08:00:00Z], "Africa/Nairobi", @zones).hour == 11
  end

  test "change/4 and skip/2 touch one day" do
    event = event(~N[2027-03-01 09:00:00], %{"every" => "week", "except" => ["2027-03-22"]})

    event =
      event
      |> Repeat.change("2027-03-08", %{start: ~N[2027-03-09 10:00:00]})
      |> Repeat.change(~D[2027-03-08], %{label: "Other"})
      |> Repeat.skip(~D[2027-03-15])

    assert [_, %{start: ~N[2027-03-09 10:00:00], label: "Other"}, %{repeat_day: ~D[2027-03-29]}] =
             Repeat.expand([event], ~D[2027-03-01], ~D[2027-03-31])
  end

  test "a changed day is kept as the event is, and shown by the clock of the rule" do
    at = DateTime.new!(~D[2027-03-29], ~T[14:00:00], @london, @zones[:time_zone_database])

    for {start, kept} <- [
          {~U[2027-03-26 09:00:00Z], ~U[2027-03-29 13:00:00Z]},
          {~N[2027-03-26 09:00:00], ~N[2027-03-29 14:00:00]}
        ] do
      event = event(start, %{every: "day", time_zone: @london})
      event = Repeat.change(event, ~D[2027-03-29], %{start: at}, @zones)
      assert event.repeat.changed[~D[2027-03-29]] == %{start: kept}

      assert [%{start: %DateTime{hour: 14, time_zone: @london}}] =
               Repeat.expand([event], ~D[2027-03-29], ~D[2027-03-29], @zones)
    end
  end

  describe "shift/5" do
    test "moves every week by as much, with what was left out and changed" do
      event =
        event(
          ~N[2027-03-01 09:00:00],
          %{
            every: "week",
            interval: 2,
            weekdays: [1, 7],
            until: ~D[2027-03-28],
            except: [~D[2027-03-15]],
            changed: %{~D[2027-03-07] => %{label: "Gone"}, ~D[2027-03-21] => %{label: "Kept"}}
          },
          %{end: ~N[2027-03-01 10:00:00]}
        )

      before = days(event, ~D[2027-03-01], ~D[2027-05-01])
      assert before == [~D[2027-03-01], ~D[2027-03-07], ~D[2027-03-21]]

      moved =
        Repeat.shift(event, ~D[2027-03-07], ~N[2027-03-08 11:00:00], ~N[2027-03-08 13:00:00])

      all = Repeat.expand([moved], ~D[2027-03-01], ~D[2027-05-01])
      # Sunday goes into the next week, and it is still every second one.
      assert Enum.map(all, & &1.repeat_day) == Enum.map(before, &Date.add(&1, 1))
      assert Enum.map(all, & &1.label) == ["E", "E", "Kept"]
      assert %{start: ~N[2027-03-02 11:00:00], end: ~N[2027-03-02 13:00:00]} = hd(all)
    end

    test "gives a month its new day, or its new weekday" do
      event = event(~N[2027-03-10 09:00:00], %{every: "month", except: [~D[2027-05-10]]})

      moved =
        Repeat.shift(event, ~D[2027-04-10], ~N[2027-04-12 09:00:00], ~N[2027-04-12 10:00:00])

      assert days(moved, ~D[2027-03-01], ~D[2027-06-30]) == [
               ~D[2027-03-12],
               ~D[2027-04-12],
               ~D[2027-06-12]
             ]

      event = event(~D[2027-03-10], %{every: "month", nth: 2, weekday: 3})
      moved = Repeat.shift(event, ~D[2027-04-14], ~D[2027-04-15], ~D[2027-04-15])

      assert days(moved, ~D[2027-03-01], ~D[2027-05-31]) == [
               ~D[2027-03-18],
               ~D[2027-04-15],
               ~D[2027-05-20]
             ]
    end

    test "over the end of a year" do
      event = event(~D[2027-12-31], %{every: "year", count: 3})
      moved = Repeat.shift(event, ~D[2028-12-31], ~D[2029-01-02], ~D[2029-01-02])

      assert days(moved, ~D[2027-01-01], ~D[2035-01-01]) == [
               ~D[2028-01-02],
               ~D[2029-01-02],
               ~D[2030-01-02]
             ]
    end

    test "an event kept in UTC stays in UTC" do
      event = event(~U[2027-03-26 09:00:00Z], %{every: "day", time_zone: @london})

      moved =
        Repeat.shift(
          event,
          ~D[2027-03-29],
          ~N[2027-03-29 10:00:00],
          ~N[2027-03-29 11:00:00],
          @zones
        )

      assert moved.start == ~U[2027-03-26 10:00:00Z]
      assert moved.end == ~U[2027-03-26 11:00:00Z]
    end
  end

  test "a rule that makes no sense raises" do
    for {rule, word} <- [
          {%{every: "hour"}, ~r/day, week, month, year.*hour/},
          {%{every: "day", interval: 0}, ~r/interval: 0/},
          {%{every: "week", weekdays: [8]}, ~r/weekdays: 8/},
          {%{every: "month", nth: 0}, ~r/nth: 0/},
          {%{every: "month", day: 32}, ~r/day: 32/},
          {%{every: "month", short: "next"}, ~r/short: "next"/},
          {%{every: "day", count: "3"}, ~r/count: "3"/}
        ] do
      assert_raise ArgumentError, word, fn ->
        days(event(~D[2027-03-01], rule), ~D[2027-03-01], ~D[2027-03-02])
      end
    end
  end
end
