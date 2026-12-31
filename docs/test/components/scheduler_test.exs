defmodule MojaUIDocs.Components.SchedulerTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.Scheduler

  @rows [
    %{value: "a", label: "Amina Said", group: "One", avatar: true, hours: {8, 17}, days: 1..5},
    %{value: "b", label: "Baraka", group: "Two", capacity: 2}
  ]

  defp job(value, row, from, to, more \\ %{}),
    do:
      Map.merge(%{value: value, label: "Job #{value}", resource: row, start: from, end: to}, more)

  defp board(extra) do
    assigns = %{
      extra:
        Keyword.merge(
          [
            id: "s",
            label: "Crew",
            resources: @rows,
            date: ~D[2027-03-03],
            now: ~N[2027-03-03 10:00:00],
            week_starts_on: 1
          ],
          extra
        )
    }

    rendered_to_string(~H"""
    <.scheduler {@extra} />
    """)
  end

  defp style(html, id), do: attr_of(html, "#s-event-#{id}", "style")

  test "a booking stands where its time is, in the row it names" do
    html =
      board(
        view: "day",
        first_hour: 8,
        last_hour: 18,
        events: [job("1", "a", ~N[2027-03-03 09:00:00], ~N[2027-03-03 11:00:00])]
      )

    assert style(html, "1") =~ "--at:10.0%;--wide:20.0%"

    assert html
           |> LazyHTML.from_fragment()
           |> LazyHTML.query("[data-row=a] #s-event-1")
           |> Enum.count() == 1
  end

  test "in a week only the hours that are shown count" do
    # Tuesday is the second of seven days; an hour before the first one is cut off.
    html =
      board(
        first_hour: 8,
        last_hour: 18,
        events: [
          job("1", "a", ~N[2027-03-02 07:00:00], ~N[2027-03-02 13:00:00]),
          job("2", "b", ~D[2027-03-01], ~D[2027-03-02]),
          job("3", "a", ~N[2027-03-02 06:00:00], ~N[2027-03-02 07:30:00])
        ]
      )

    assert style(html, "1") =~ "--at:14.2857%;--wide:7.1429%"
    assert style(html, "2") =~ "--at:0.0%;--wide:28.5714%"
    refute html =~ "s-event-3"
  end

  test "bookings that overlap lie under each other, and only too many are marked" do
    pair = fn row ->
      [
        job("1", row, ~N[2027-03-03 09:00:00], ~N[2027-03-03 11:00:00]),
        job("2", row, ~N[2027-03-03 10:00:00], ~N[2027-03-03 12:00:00]),
        job("3", row, ~N[2027-03-03 11:00:00], ~N[2027-03-03 12:00:00])
      ]
    end

    html = board(events: pair.("a"))
    assert style(html, "1") =~ "top:4px"
    assert style(html, "2") =~ "top:50px"
    assert style(html, "3") =~ "top:4px"
    assert attr_of(html, "#s-event-1", "data-conflict")
    # two fit in this row
    refute attr_of(board(events: pair.("b")), "#s-event-1", "data-conflict")
    refute attr_of(board(events: pair.("a"), conflicts: false), "#s-event-1", "data-conflict")
  end

  test "a row says when it is closed or away, and how much of it is booked" do
    rows = [
      %{
        value: "a",
        label: "Amina",
        hours: {8, 18},
        days: 1..5,
        off: [%{start: ~D[2027-03-05], end: ~D[2027-03-05], label: "Leave"}]
      }
    ]

    html =
      board(
        resources: rows,
        load: true,
        first_hour: 8,
        last_hour: 18,
        events: [job("1", "a", ~N[2027-03-01 08:00:00], ~N[2027-03-01 18:00:00])]
      )

    # one of the four days that are left
    assert attr_of(html, "[data-load]", "data-load") == "25"
    assert html =~ "Leave"

    assert attr_of(html, "[data-row]", "data-off") ==
             ~s([["2027-03-05T00:00:00","2027-03-06T00:00:00"]])
  end

  test "what has no start waits in the list" do
    waiting = %{value: "w", label: "Later", minutes: 90}
    html = board(events: [waiting], on_move: "move")
    assert attr_of(html, "[data-wait]", "data-minutes") == "90"
    assert html =~ "1 h 30 min"
    refute board(events: []) =~ "data-tray"
    assert board(events: [], waiting: "always") =~ "Everything is planned."
    refute board(events: [waiting], waiting: "none") =~ "data-tray"
  end

  test "without events for the server there is nothing to press or to move" do
    html = board(events: [job("1", "a", ~N[2027-03-03 09:00:00], ~N[2027-03-03 11:00:00])])
    refute html =~ ~s(<button type="button" id="s-event-1")
    refute html =~ "data-resize"
    refute html =~ "data-free"
    refute html =~ ~s(id="s-today")
  end

  test "a booking says its time and its category, not only its colour" do
    html =
      board(
        categories: [%{value: "x", label: "Repair", tone: "chart-2"}],
        time_format: "12",
        events: [
          job("1", "a", ~N[2027-03-03 09:00:00], ~N[2027-03-03 13:30:00], %{category: "x"})
        ]
      )

    text = html |> LazyHTML.from_fragment() |> LazyHTML.query("#s-event-1") |> LazyHTML.text()
    assert text =~ "Wednesday 3 March, 9:00 AM – 1:30 PM, Repair"
  end

  test "groups fold, each with its rows" do
    html = board([])
    assert attr_of(html, "#s-fold-0", "aria-expanded") == "true"
    assert attr_of(html, "#s-fold-0", "aria-controls") == "s-rows-0"
    assert html =~ "One"
  end

  test "period/3 gives the days of a view" do
    assert period("day", "2027-03-03") == {~D[2027-03-03], ~D[2027-03-03]}
    assert period("week", ~D[2027-03-03], week_starts_on: 1) == {~D[2027-03-01], ~D[2027-03-07]}
    assert period("weeks", ~D[2027-03-03], week_starts_on: 0) == {~D[2027-02-28], ~D[2027-03-13]}
    assert period("month", ~D[2027-02-03]) == {~D[2027-02-01], ~D[2027-02-28]}
  end

  describe "move/2" do
    @to %{
      "item" => "1",
      "resource" => "b",
      "start" => "2027-03-04T09:00:00",
      "end" => "2027-03-04T10:30:00",
      "all_day" => "false"
    }

    test "writes the row and the time, and leaves the others" do
      other = job("2", "a", ~N[2027-03-03 09:00:00], nil)

      assert [one, ^other] =
               move([job("1", "a", ~N[2027-03-03 09:00:00], ~N[2027-03-03 11:00:00]), other], @to)

      assert %{resource: "b", start: ~N[2027-03-04 09:00:00], end: ~N[2027-03-04 10:30:00]} = one
    end

    test "to the list and back again keeps the length" do
      jobs = [
        %{
          "value" => "1",
          "label" => "x",
          "start" => ~N[2027-03-03 09:00:00],
          "end" => ~N[2027-03-03 11:00:00]
        }
      ]

      [waits] = move(jobs, %{"item" => "1", "waiting" => "true"})
      assert %{"start" => nil, "end" => nil, "minutes" => 120} = waits
      assert [%{"start" => ~N[2027-03-04 09:00:00], "resource" => "b"}] = move([waits], @to)
    end

    test "a DateTime is one again, whole days stay days, and nonsense changes nothing" do
      [one] = move([job("1", "a", ~U[2027-03-03 09:00:00Z], ~U[2027-03-03 11:00:00Z])], @to)
      assert one.start == ~U[2027-03-04 09:00:00Z]

      days = %{@to | "start" => "2027-03-04", "end" => "2027-03-05", "all_day" => "true"}
      [one] = move([job("1", "a", ~D[2027-03-03], ~D[2027-03-04])], days)
      assert {one.start, one.end} == {~D[2027-03-04], ~D[2027-03-05]}

      jobs = [job("1", "a", ~N[2027-03-03 09:00:00], ~N[2027-03-03 11:00:00])]
      assert move(jobs, %{@to | "start" => "x"}) == jobs
      assert move(jobs, %{}) == jobs
    end
  end

  describe "free?/3" do
    @taken [
      %{
        value: "9",
        label: "x",
        resource: "a",
        start: ~N[2027-03-04 10:00:00],
        end: ~N[2027-03-04 12:00:00]
      }
    ]

    test "a taken row is not, one with more room and the booking's own time are" do
      refute free?(@taken, @rows, %{@to | "resource" => "a"})
      assert free?(@taken, @rows, %{@to | "resource" => "a", "item" => "9"})
      assert free?(@taken, @rows, %{@to | "resource" => "a", "end" => "2027-03-04T10:00:00"})
      assert free?([%{hd(@taken) | resource: "b"}], @rows, @to)
      two = for n <- 1..2, do: %{hd(@taken) | resource: "b", value: "x#{n}"}
      refute free?(two, @rows, @to)
    end

    test "nor one that is off, or that is not there" do
      off = [%{value: "b", label: "B", off: [%{start: ~D[2027-03-04], end: ~D[2027-03-04]}]}]
      refute free?([], off, @to)
      refute free?([], @rows, %{@to | "resource" => "zz"})
      assert free?([], @rows, %{"item" => "1", "waiting" => "true"})
    end
  end

  test "what cannot be is said" do
    assert_raise ArgumentError, ~r/first_hour/, fn -> board(first_hour: 9, last_hour: 9) end
    assert_raise ArgumentError, ~r/refuse/, fn -> board(refuse: ["over"]) end

    assert_raise ArgumentError, ~r/unknown tone/, fn ->
      board(
        events: [%{value: "1", label: "x", resource: "a", start: ~D[2027-03-03], tone: "pink"}]
      )
    end
  end
end
