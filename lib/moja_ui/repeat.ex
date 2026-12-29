defmodule MojaUI.Repeat do
  @moduledoc """
  The days of an event that repeats.

  An event is a map with `start` and, if you like, `end`, as `event_calendar` takes it (atom or
  string keys). With a rule under `repeat` it stands for a whole series. `event_calendar` works
  the days out by itself; call `expand/4` for a range of your own, such as a reminder or a report:

      meeting = %{
        value: "standup",
        label: "Morning meeting",
        start: ~N[2027-03-01 08:30:00],
        end: ~N[2027-03-01 09:00:00],
        repeat: %{every: "week", weekdays: [1, 3], until: ~D[2027-06-30]}
      }

      MojaUI.Repeat.expand([meeting], ~D[2027-03-08], ~D[2027-03-14])

  Only the days that touch the range are made, so a rule without an end is safe.

  ## The rule

  A map with atom or string keys, so it can come from a JSON column.

    * `every`: `"day"`, `"week"`, `"month"` or `"year"`;
    * `interval`: every how many of them, 1 when left out;
    * `weekdays`: for a week, a list of 1 (Monday) to 7 or 0 (Sunday). Else the weekday of `start`;
    * `week_starts_on`: where a week begins for "every second week", as in the calendar.
      Defaults to 1, Monday;
    * `day`: for a month or a year, the day of the month. Else the day of `start`;
    * `nth` and `weekday`: in place of `day`, such as `nth: 2, weekday: 3` for the second
      Wednesday; `nth: -1` is the last one. Without `weekday`, the weekday of `start`;
    * `month`: for a year, 1 to 12. Else the month of `start`;
    * `short`: what happens in a month without that day, such as 31 April or 29 February.
      `"skip"` leaves the month out, as most calendars do; `"last"` takes its last day;
    * `until`: the last day, a `Date`, or a time after which none begins;
    * `count`: how many there are. A day in `except` is counted too, so ten with one left out are
      nine;
    * `except`: a list of days left out;
    * `changed`: what is different on a single day, `%{~D[2027-03-10] => %{start: …, end: …}}`.
      Any key of the event may be in it;
    * `time_zone`: where the clock on the wall counts, see below. A `NaiveDateTime` is then a time there.

  A day is always named by the date the rule gives it, also after it was changed. The series
  begins on the first day that fits the rule, on `start` or after it.

  ## Summer time

  A meeting at 9:00 stays at 9:00 when the clocks change. For a `DateTime` that is the clock of its
  own zone. A database often gives back UTC, where nothing ever changes; name the zone of
  the event in the rule then:

      %{start: ~U[2027-03-01 08:30:00Z], repeat: %{every: "week", time_zone: "Europe/London"}}

  A time that the clocks leave out in spring is moved on by as much as they are, so 2:30 is 3:30 on
  that day. A time that comes twice in autumn is the first of the two.

  Elixir itself knows only UTC. Any other zone needs a time zone database in your app, see
  `in_zone/3`.
  """

  @type event :: map()
  @type day :: Date.t() | String.t()
  @type option :: {:time_zone_database, Calendar.time_zone_database() | nil}

  @units ~w(day week month year)

  @doc """
  The events of the days `from` to `to`, both included, in the order of their start.

  Every day of a series is the event itself with its own `start` and `end`, and with `repeat_day`, the
  day it is in the series. An event without a rule is given back as it is, whenever it is.
  `time_zone_database` is the only option; it defaults to the one of your app.
  """
  @spec expand([event()], day(), day(), [option()]) :: [event()]
  def expand(events, from, to, opts \\ []) do
    from = date!(from)
    to = date!(to)
    Enum.flat_map(events, &if(series?(&1), do: days(&1, from, to, opts), else: [&1]))
  end

  @doc "Whether an event stands for a series; a single day of one does not."
  @spec series?(event()) :: boolean()
  def series?(event), do: get(event, :repeat) != nil and get(event, :repeat_day) == nil

  @doc """
  Changes a single day of a series, such as its `start` and `end`, and leaves the others.

      MojaUI.Repeat.change(meeting, ~D[2027-03-10], %{start: ~N[2027-03-10 10:00:00], end: ~N[2027-03-10 10:30:00]})
  """
  @spec change(event(), day(), map(), [option()]) :: event()
  def change(event, day, changes, opts \\ []) do
    series = series(event, opts)
    day = date!(day)

    # Kept as the event itself, so that both go into the same column of a database.
    changes =
      for {key, value} <- changes, into: %{} do
        {key,
         if(to_string(key) in ~w(start end), do: value |> fit(series) |> back(event), else: value)}
      end

    changed = Map.update(series.changed, day, changes, &merge(&1, changes))
    put_rule(event, %{changed: changed})
  end

  @doc "Leaves a single day out of a series."
  @spec skip(event(), day()) :: event()
  def skip(event, day) do
    except = Enum.map(get(get(event, :repeat), :except) || [], &date!/1)
    put_rule(event, %{except: Enum.uniq(except ++ [date!(day)])})
  end

  @doc """
  Moves a whole series, given where one `day` of it goes.

  By days and by weeks every day moves by as much. By months and years the rule takes the new
  place in the month: the 10th becomes the 12th, and the second Wednesday becomes the third Thursday
  when it is dropped there. The days left out and those changed go along, and the end of the series too.
  """
  @spec shift(event(), day(), Calendar.date() | Calendar.naive_datetime(), any(), [option()]) ::
          event()
  def shift(event, day, start, finish, opts \\ []) do
    series = series(event, opts)
    day = date!(day)
    start = fit(start, series)
    finish = fit(finish, series)
    to = NaiveDateTime.to_date(wall(start))
    by = Date.diff(to, day)
    {first, rule, go} = shifted(series, day, to, by)

    move = fn at -> Date.add(at, Date.diff(first, to)) end

    changed =
      for {key, value} <- Map.delete(series.changed, day),
          key = go.(key),
          into: %{},
          do: {key, value}

    rule =
      Map.merge(rule, %{
        except: series.except |> Enum.map(go) |> Enum.reject(&is_nil/1),
        changed: changed
      })

    rule = if series.until, do: Map.put(rule, :until, Date.add(series.until, by)), else: rule

    event
    |> merge(%{
      start: back(on(start, move, series), event),
      end: back(on(finish, move, series), event)
    })
    |> put_rule(rule)
  end

  @doc """
  A time in a zone: a `DateTime` is shown there, and a `NaiveDateTime` is the time on the clock there.

      MojaUI.Repeat.in_zone(~U[2027-03-10 08:00:00Z], "Africa/Nairobi")
      MojaUI.Repeat.in_zone(~N[2027-03-10 11:00:00], "Africa/Nairobi")

  Elixir knows only UTC. Add a time zone database to your app, such as the package `tz`, and
  name it in `config/config.exs`:

      config :elixir, :time_zone_database, Tz.TimeZoneDatabase

  Without one, and for a zone that it does not know, this raises an `ArgumentError`.
  """
  @spec in_zone(DateTime.t() | NaiveDateTime.t(), String.t(), [option()]) :: DateTime.t()
  def in_zone(at, zone, opts \\ [])

  def in_zone(%DateTime{} = at, zone, opts) do
    case DateTime.shift_zone(at, zone, database(zone, opts)) do
      {:ok, at} -> at
      {:error, reason} -> no_zone(zone, reason)
    end
  end

  def in_zone(%NaiveDateTime{} = at, zone, opts) do
    case DateTime.from_naive(at, zone, database(zone, opts)) do
      {:ok, at} ->
        at

      {:ambiguous, first, _second} ->
        first

      # The clock goes on from the last moment before it is put forward.
      {:gap, before, _after} ->
        past = NaiveDateTime.diff(at, DateTime.to_naive(before), :microsecond)
        moved = DateTime.add(before, past, :microsecond, database(zone, opts))
        %{moved | microsecond: at.microsecond}

      {:error, reason} ->
        no_zone(zone, reason)
    end
  end

  defp no_zone(zone, :utc_only_time_zone_database) do
    raise ArgumentError,
          "the time zone #{inspect(zone)} needs a time zone database, because Elixir knows only UTC. " <>
            "Add one to your app, such as the package tz, and put " <>
            "`config :elixir, :time_zone_database, Tz.TimeZoneDatabase` in config/config.exs"
  end

  defp no_zone(zone, reason) do
    raise ArgumentError,
          "the time zone #{inspect(zone)} is not in the time zone database (#{inspect(reason)}); " <>
            "use a name such as \"Africa/Nairobi\""
  end

  # UTC needs no database, and a small one may not have it.
  defp database("Etc/UTC", _opts), do: Calendar.UTCOnlyTimeZoneDatabase

  defp database(_zone, opts),
    do: opts[:time_zone_database] || Calendar.get_time_zone_database()

  # -- The days ------------------------------------------------------------------------

  defp days(event, from, to, opts) do
    series = series(event, opts)
    # One that began before the range may last into it.
    regular =
      for day <- dates(series, Date.add(from, -series.span), to),
          day not in series.except and not is_map_key(series.changed, day),
          do: occurrence(event, series, day)

    changed =
      for {day, changes} <- series.changed,
          day not in series.except,
          dates(series, day, day) == [day],
          one = event |> occurrence(series, day) |> merge(fitted(changes, series)),
          touches?(one, from, to),
          do: one

    Enum.sort_by(regular ++ changed, &(&1 |> get(:start) |> parse() |> wall()), NaiveDateTime)
  end

  # The times of a changed day by the clock of the rule, as those of the other days.
  defp fitted(changes, %{zone: nil}), do: changes

  defp fitted(changes, series) do
    for {key, value} <- changes, into: %{} do
      {key, if(to_string(key) in ~w(start end), do: fit(value, series), else: value)}
    end
  end

  defp touches?(event, from, to) do
    first = event |> get(:start) |> parse() |> wall() |> NaiveDateTime.to_date()

    last =
      case parse(get(event, :end)) do
        nil -> first
        at -> at |> wall() |> NaiveDateTime.to_date()
      end

    Date.compare(first, to) != :gt and Date.compare(Enum.max([first, last], Date), from) != :lt
  end

  defp occurrence(event, series, day) do
    by = Date.diff(day, series.first)
    move = &Date.add(&1, by)
    start = on(series.start, move, series)

    finish =
      if series.finish do
        finish = on(series.finish, move, series)
        # Where the clocks are put forward over the end.
        if order(finish, start) == :lt, do: later(start, series), else: finish
      end

    times = if finish, do: %{start: start, end: finish}, else: %{start: start}
    merge(event, Map.put(times, :repeat_day, day))
  end

  defp order(a, b), do: NaiveDateTime.compare(wall(a), wall(b))

  defp later(start, series) do
    seconds = max(NaiveDateTime.diff(wall(series.finish), wall(series.start)), 0)
    fit(NaiveDateTime.add(wall(start), seconds), series)
  end

  # The same time of the day on another date, by the clock on the wall.
  defp on(at, move, series) do
    wall = wall(at)
    day = NaiveDateTime.to_date(wall)

    case {move.(day), at} do
      {^day, at} -> at
      {to, %Date{}} -> to
      {to, _time} -> fit(NaiveDateTime.new!(to, NaiveDateTime.to_time(wall)), series)
    end
  end

  # The dates of the rule from `lo` to `hi`, those left out and changed too.
  defp dates(series, lo, hi) do
    hi = if series.until, do: Enum.min([hi, series.until], Date), else: hi
    lo = Enum.max([lo, series.first], Date)
    if Date.compare(lo, hi) == :gt, do: [], else: dates(series.rule, series, lo, hi)
  end

  defp dates({:day, step}, series, lo, hi) do
    first = div(Date.diff(lo, series.first) + step - 1, step)
    last = div(Date.diff(hi, series.first), step)
    last = if series.count, do: min(last, series.count - 1), else: last
    for index <- first..last//1, do: Date.add(series.first, index * step)
  end

  defp dates({:week, step, weekdays, starts}, series, lo, hi) do
    week = Date.add(series.first, -offset(Date.day_of_week(series.first), starts))
    offsets = weekdays |> Enum.map(&offset(&1, starts)) |> Enum.uniq() |> Enum.sort()

    gather(series, lo, div(Date.diff(lo, week), 7 * step), div(Date.diff(hi, week), 7 * step), fn
      index -> Enum.map(offsets, &Date.add(week, index * 7 * step + &1))
    end)
    |> Enum.take_while(&(Date.compare(&1, hi) != :gt))
  end

  defp dates({:month, step, begin, pick}, series, lo, hi) do
    gather(series, lo, div(months(begin, lo), step), div(months(begin, hi), step), fn index ->
      begin |> Date.shift(month: index * step) |> pick(pick) |> List.wrap()
    end)
    |> Enum.take_while(&(Date.compare(&1, hi) != :gt))
  end

  # The dates of each week or month from `lo` on. To count them they are gone through from the first.
  defp gather(series, lo, first, last, fun) do
    first = if series.count, do: 0, else: max(first, 0)

    first..last//1
    |> Stream.flat_map(fun)
    |> Stream.filter(&(Date.compare(&1, series.first) != :lt))
    |> then(&if(series.count, do: Stream.take(&1, series.count), else: &1))
    |> Enum.filter(&(Date.compare(&1, lo) != :lt))
  end

  defp months(from, to), do: (to.year - from.year) * 12 + to.month - from.month

  defp offset(weekday, starts), do: Integer.mod(weekday - starts, 7)

  # The day of a month, given its first one. None when the month has no such day.
  defp pick(month, {:day, day, short}) do
    cond do
      day <= Date.days_in_month(month) -> %{month | day: day}
      short == "last" -> Date.end_of_month(month)
      true -> nil
    end
  end

  defp pick(month, {:nth, -1, weekday}) do
    last = Date.end_of_month(month)
    Date.add(last, -Integer.mod(Date.day_of_week(last) - weekday, 7))
  end

  defp pick(month, {:nth, nth, weekday}) do
    day = 1 + Integer.mod(weekday - Date.day_of_week(month), 7) + (nth - 1) * 7
    if day <= Date.days_in_month(month), do: %{month | day: day}
  end

  # -- A series that moves -------------------------------------------------------------

  # Its new first day, what is new in the rule, and where another day of it goes.
  defp shifted(%{rule: {:day, _step}} = series, _day, _to, by),
    do: {Date.add(series.first, by), %{}, &Date.add(&1, by)}

  defp shifted(%{rule: {:week, _step, weekdays, starts}} = series, _day, _to, by) do
    turn = &(Integer.mod(&1 + by - 1, 7) + 1)

    # The weeks move too, so that "every second week" stays the same weeks.
    rule =
      if rem(by, 7) == 0,
        do: %{},
        else: %{
          weekdays: weekdays |> Enum.map(turn) |> Enum.sort(),
          week_starts_on: turn.(starts)
        }

    {Date.add(series.first, by), rule, &Date.add(&1, by)}
  end

  defp shifted(%{rule: {:month, step, begin, pick}} = series, day, to, _by) do
    pick =
      case pick do
        {:day, _day, short} ->
          {:day, to.day, short}

        {:nth, nth, _weekday} ->
          last? = to.day + 7 > Date.days_in_month(to)
          nth = if last? and (nth == -1 or to.day > 28), do: -1, else: div(to.day - 1, 7) + 1
          {:nth, nth, Date.day_of_week(to)}
      end

    by = months(day, to)
    go = &(&1 |> Date.beginning_of_month() |> Date.shift(month: by) |> pick(pick))

    old =
      Enum.find_value(0..1200, begin, fn index ->
        date = begin |> Date.shift(month: index * step) |> pick(elem(series.rule, 3))
        if date && Date.compare(date, series.first) != :lt, do: date
      end)

    first = go.(old) || old |> Date.beginning_of_month() |> Date.shift(month: by)

    rule =
      case pick do
        {:day, day, _short} -> %{day: day}
        {:nth, nth, weekday} -> %{nth: nth, weekday: weekday}
      end

    {first, if(series.yearly, do: Map.put(rule, :month, first.month), else: rule), go}
  end

  # -- Reading an event ----------------------------------------------------------------

  defp series(event, opts) do
    rule = get(event, :repeat) || raise ArgumentError, "the event has no `repeat`"
    zone = get(rule, :time_zone)
    start = parse(get(event, :start)) || raise ArgumentError, "a repeating event has no `start`"

    series = %{zone: zone || (is_struct(start, DateTime) && start.time_zone) || nil, opts: opts}
    start = fit(start, series)
    finish = fit(parse(get(event, :end)), series)
    first = NaiveDateTime.to_date(wall(start))

    Map.merge(series, %{
      start: start,
      finish: finish,
      first: first,
      span:
        if(finish, do: max(Date.diff(NaiveDateTime.to_date(wall(finish)), first), 0), else: 0),
      rule: rule(rule, first),
      yearly: unit(rule) == "year",
      until: until(parse(get(rule, :until)), start, series),
      count: number(rule, :count, nil, 0..1_000_000_000),
      except: Enum.map(get(rule, :except) || [], &date!/1),
      changed: Map.new(get(rule, :changed) || %{}, fn {day, value} -> {date!(day), value} end)
    })
  end

  defp unit(rule), do: to_string(get(rule, :every))

  defp rule(rule, first) do
    step = number(rule, :interval, 1, 1..1_000_000)

    case unit(rule) do
      "day" ->
        {:day, step}

      "week" ->
        weekdays = get(rule, :weekdays) || []
        weekdays = if weekdays == [], do: [Date.day_of_week(first)], else: weekdays
        starts = number(rule, :week_starts_on, 1, 0..7)
        {:week, step, Enum.map(weekdays, &weekday/1), weekday(starts)}

      "month" ->
        {:month, step, Date.beginning_of_month(first), place(rule, first)}

      "year" ->
        begin = %{first | month: number(rule, :month, first.month, 1..12), day: 1}
        {:month, step * 12, begin, place(rule, first)}

      other ->
        raise ArgumentError,
              "a rule repeats `every` #{Enum.join(@units, ", ")}, not #{inspect(other)}"
    end
  end

  defp place(rule, first) do
    if get(rule, :nth) do
      nth = number(rule, :nth, nil, -1..5)
      if nth == 0, do: wrong(:nth, 0)
      {:nth, nth, weekday(get(rule, :weekday) || Date.day_of_week(first))}
    else
      short = to_string(get(rule, :short) || "skip")
      if short not in ~w(skip last), do: wrong(:short, short)
      {:day, number(rule, :day, first.day, 1..31), short}
    end
  end

  defp weekday(0), do: 7
  defp weekday(day) when day in 1..7, do: day
  defp weekday(other), do: wrong(:weekdays, other)

  defp number(rule, key, default, range) do
    case get(rule, key) do
      nil -> default
      number when is_integer(number) -> if number in range, do: number, else: wrong(key, number)
      other -> wrong(key, other)
    end
  end

  defp wrong(key, value),
    do: raise(ArgumentError, "a repeating event cannot have #{key}: #{inspect(value)}")

  # The last day on which one may begin.
  defp until(nil, _start, _series), do: nil
  defp until(%Date{} = day, _start, _series), do: day

  defp until(at, start, series) do
    at = wall(fit(at, series))
    day = NaiveDateTime.to_date(at)
    late = Time.compare(NaiveDateTime.to_time(wall(start)), NaiveDateTime.to_time(at)) == :gt
    if late, do: Date.add(day, -1), else: day
  end

  # A time by the clock of the series.
  defp fit(at, %{zone: zone, opts: opts})
       when is_struct(at, DateTime) or is_struct(at, NaiveDateTime) do
    cond do
      zone == nil -> at
      is_struct(at, DateTime) and at.time_zone == zone -> at
      true -> in_zone(at, zone, opts)
    end
  end

  defp fit(at, series) when is_binary(at), do: fit(parse(at), series)
  defp fit(at, _series), do: at

  # A moved time goes back to how the event is kept: in UTC, or by the clock without a zone.
  defp back(%DateTime{} = at, event) do
    case parse(get(event, :start)) do
      %DateTime{time_zone: "Etc/UTC"} -> DateTime.shift_zone!(at, "Etc/UTC")
      %NaiveDateTime{} -> DateTime.to_naive(at)
      _other -> at
    end
  end

  defp back(at, _event), do: at

  defp wall(%Date{} = day), do: NaiveDateTime.new!(day, ~T[00:00:00])
  defp wall(%DateTime{} = at), do: DateTime.to_naive(at)
  defp wall(%NaiveDateTime{} = at), do: at

  defp parse(<<_::binary-size(10)>> = day), do: Date.from_iso8601!(day)

  defp parse(at) when is_binary(at) do
    case DateTime.from_iso8601(at) do
      {:ok, at, _offset} -> at
      {:error, _no_offset} -> NaiveDateTime.from_iso8601!(at)
    end
  end

  defp parse(at), do: at

  defp date!(%Date{} = day), do: day
  defp date!(day) when is_binary(day), do: Date.from_iso8601!(day)

  # -- Maps with atom or string keys ---------------------------------------------------

  defp get(map, key), do: Map.get(map, key, Map.get(map, Atom.to_string(key)))

  defp put_rule(event, changes), do: merge(event, %{repeat: merge(get(event, :repeat), changes)})

  # The new value takes the place of the same key in the other form. The times always have
  # atom keys, so that every day of a series is read in the same way.
  defp merge(map, changes) do
    Enum.reduce(changes, map, fn
      {key, value}, map when is_atom(key) ->
        map |> Map.delete(Atom.to_string(key)) |> Map.put(key, value)

      {"start", value}, map ->
        merge(map, %{start: value})

      {"end", value}, map ->
        merge(map, %{end: value})

      {key, value}, map ->
        own = Enum.find(Map.keys(map), key, &(is_atom(&1) and Atom.to_string(&1) == key))
        Map.put(map, own, value)
    end)
  end
end
