defmodule MojaUIDocs.Components.GanttTest do
  use MojaUIDocs.ComponentCase, async: true
  import MojaUI.Components.Gantt

  @tasks [
    %{
      id: "build",
      label: "Build",
      children: [
        %{id: "dig", label: "Dig", start: ~D[2026-10-05], end: ~D[2026-10-08], progress: 100},
        %{
          "id" => "lay",
          "label" => "Lay",
          "start" => "2026-10-08",
          "end" => "2026-10-13",
          "progress" => 50,
          "after" => ["dig"]
        },
        %{id: "done", label: "Done", start: ~D[2026-10-16], milestone: true, after: ["lay"]}
      ]
    },
    %{id: "later", label: "Later"}
  ]

  defp chart(attrs \\ []) do
    assigns = %{
      attrs:
        Map.merge(
          %{id: "g", label: "Plan", tasks: @tasks, today: ~D[2026-10-12]},
          Map.new(attrs)
        )
    }

    rendered_to_string(~H"<.gantt {@attrs} />")
  end

  defp all(html, selector, name),
    do: html |> LazyHTML.from_fragment() |> LazyHTML.query(selector) |> LazyHTML.attribute(name)

  defp text(html, selector) do
    html
    |> LazyHTML.from_fragment()
    |> LazyHTML.query(selector)
    |> LazyHTML.text()
    |> String.split()
    |> Enum.join(" ")
  end

  defp gap(html, selector),
    do: String.to_integer(attr_of(html, selector, "data-at"))

  test "the rows are a tree grid with levels and places" do
    html = chart()
    assert attr_of(html, "#g [aria-label=Plan]", "role") == "treegrid"
    assert all(html, "[data-gantt-row]", "data-gantt-row") == ~w(build dig lay done later)
    assert all(html, "[data-gantt-row]", "aria-level") == ~w(1 2 2 2 1)
    assert all(html, "[data-gantt-row]", "aria-posinset") == ~w(1 1 2 3 2)
    assert all(html, "[data-gantt-row]", "aria-setsize") == ~w(2 3 3 3 2)
    assert attr_of(html, "#g-row-build", "aria-expanded") == "true"
    refute attr_of(html, "#g-row-dig", "aria-expanded")
    assert all(html, "[data-gantt-row]", "tabindex") == ~w(0 -1 -1 -1 -1)

    flat = chart(tasks: [%{id: 1, label: "One", start: ~D[2026-10-05]}])
    assert attr_of(flat, "#g [aria-label=Plan]", "role") == "grid"
    # only the rows of a tree grid have a level and a place
    for name <- ~w(aria-level aria-posinset aria-setsize) do
      assert all(flat, "[data-gantt-row]", name) == []
    end
  end

  test "bars stand where their days are, and a summary covers its parts" do
    html = chart()
    assert attr_of(html, "#g-bar-dig", "data-days") == "4"
    assert gap(html, "#g-bar-lay") - gap(html, "#g-bar-dig") == 3
    assert gap(html, "#g-bar-build") == gap(html, "#g-bar-dig")
    assert attr_of(html, "#g-bar-build", "data-days") == "12"
    # (4 days at 100 and 6 days at 50) / 10
    assert attr_of(html, "#g-bar-build", "data-progress") == "70"
    assert attr_of(html, "#g-bar-build", "data-summary") == ""
    assert attr_of(html, "#g-bar-done", "data-milestone") == ""
    refute html =~ "g-bar-later"
  end

  test "the head: days, weeks, months and quarters, whole ones" do
    with_locale("en", fn ->
      assert attr_of(chart(), "#g", "data-from") == "2026-10-04"
      assert attr_of(chart(week_starts_on: 1), "#g", "data-from") == "2026-09-28"
      assert chart() =~ "October 2026"
      assert attr_of(chart(scale: "day"), "#g", "data-from") == "2026-10-03"
      assert attr_of(chart(scale: "month"), "#g", "data-from") == "2026-10-01"
      assert attr_of(chart(scale: "quarter"), "#g", "data-from") == "2026-10-01"
      assert text(chart(scale: "quarter"), "[role=columnheader]") =~ "Q4"
      assert attr_of(chart(from: "2026-10-01", to: ~D[2026-10-31]), "#g", "data-total") == "31"
    end)

    with_locale("sw", fn ->
      assert attr_of(chart(), "#g", "data-from") == "2026-09-28"
      assert chart() =~ "Oktoba 2026"
      assert text(chart(scale: "quarter"), "[role=columnheader]") =~ "Robo 4"
    end)
  end

  test "days off, holidays and today" do
    opts = [from: ~D[2026-10-05], to: ~D[2026-10-18]]
    assert all(chart(opts), "[data-off]", "style") == ["--at:5;--days:2", "--at:12;--days:2"]

    assert all(chart([holidays: ["2026-10-09"]] ++ opts), "[data-off]", "style") ==
             ["--at:4;--days:3", "--at:12;--days:2"]

    assert all(chart([days_off: []] ++ opts), "[data-off]", "style") == []
    assert all(chart([scale: "month"] ++ opts), "[data-off]", "style") == []
    assert attr_of(chart(opts), "[data-gantt-now]", "style") == "--at:7"
    refute chart([today: false] ++ opts) =~ "data-gantt-now"
    refute chart([today: ~D[2027-01-01]] ++ opts) =~ "data-gantt-now"
  end

  test "the dates and what waits for what are said in words, in both languages" do
    with_locale("en", fn ->
      said = text(chart(), "#g-row-lay [role=gridcell] > .sr-only")

      assert said ==
               "Oct 8, 2026 to Oct 13, 2026, 6 days, 50% done, after Dig, Starts before Dig has ended."

      assert text(chart(), "#g-row-done [role=gridcell] > .sr-only") =~ "Oct 16, 2026, milestone"
      assert text(chart(), "#g-row-later [role=gridcell] > .sr-only") == "No dates yet"
      assert chart(tasks: []) =~ "Nothing here."
    end)

    with_locale("sw", fn ->
      assert text(chart(), "#g-row-lay [role=gridcell] > .sr-only") ==
               "8 Okt 2026 hadi 13 Okt 2026, Siku 6, 50% imekamilika, baada ya Dig, Inaanza kabla ya Dig kuisha."

      assert chart(tasks: []) =~ "Hakuna kitu hapa."
    end)
  end

  test "lines between tasks, and one that starts too early" do
    html = chart()
    assert all(html, "[data-gantt-link]", "data-from") == ~w(dig lay)
    assert all(html, "[data-gantt-link]", "data-to") == ~w(lay done)
    assert all(html, "[data-gantt-link]", "data-conflict") == [""]
    assert attr_of(html, ~s([data-to=done] path), "d") =~ ~r/^M[\d.]+,\d+L/
    refute chart(links: false) =~ "data-gantt-link"
    refute text(chart(marks: false), "#g-row-lay") =~ "Starts before"
    # a task that is not there is left out
    refute chart(tasks: [%{id: 1, label: "One", start: ~D[2026-10-05], after: ["x"]}]) =~
             "data-gantt-link"
  end

  test "a task that ends later than planned, or should have ended" do
    with_locale("en", fn ->
      task = %{
        id: "a",
        label: "A",
        start: ~D[2026-10-05],
        end: ~D[2026-10-09],
        progress: 80,
        planned: {~D[2026-10-05], ~D[2026-10-07]}
      }

      html = chart(tasks: [task], baseline: true)
      assert text(html, "#g-bar-a-tip") =~ "2 days later than planned"
      assert text(html, "#g-bar-a-tip") =~ "Should have ended"
      assert attr_of(html, "[data-gantt-planned]", "style") =~ "--days:3"
      refute chart(tasks: [task]) =~ "data-gantt-planned"
      refute chart(tasks: [%{task | progress: 100}]) =~ "Should have ended"
    end)
  end

  test "closed tasks hide their parts and the lines to them" do
    html = chart(open: [])
    assert attr_of(html, "#g-row-build", "aria-expanded") == "false"
    assert attr_of(html, "#g-row-dig", "hidden") == ""
    refute attr_of(html, "#g-row-later", "hidden")
    assert attr_of(html, "[data-gantt-link]", "style") == "display:none"
    refute attr_of(chart(open: ["build"]), "#g-row-dig", "hidden")
  end

  test "bars that overlap go on lanes of their own" do
    row = %{
      id: "p",
      label: "Person",
      bars: [
        %{id: "x", label: "X", start: ~D[2026-10-05], end: ~D[2026-10-09]},
        %{id: "y", label: "Y", start: ~D[2026-10-09], end: ~D[2026-10-12]},
        %{id: "z", label: "Z", start: ~D[2026-10-10], end: ~D[2026-10-12]}
      ]
    }

    html = chart(tasks: [row])
    assert attr_of(html, "#g-row-p", "style") == "--row:80px"
    assert all(html, "[data-gantt-bar]", "data-y") == ~w(20 60 20)

    # the slots of the row get the row, over all its bars
    assigns = %{row: row}

    html =
      rendered_to_string(~H"""
      <.gantt id="g" label="Work" tasks={[@row]}>
        <:name :let={person}>{person.task.label} {person.start} {person.end}</:name>
      </.gantt>
      """)

    assert text(html, "#g-row-p [role=rowheader]") == "Person 2026-10-05 2026-10-12"
  end

  test "only what may be changed can be taken hold of" do
    refute chart() =~ "data-grip"
    refute attr_of(chart(), "#g-bar-dig", "role")

    html = chart(on_change: "change")
    assert attr_of(html, "#g-bar-dig", "role") == "button"
    assert attr_of(html, "#g-bar-dig", "data-edit") == "move resize progress"
    assert attr_of(html, "#g-bar-done", "data-edit") == "move"
    refute attr_of(html, "#g-bar-build", "data-edit")
    assert all(html, "#g-bar-dig [data-grip]", "data-grip") == ~w(start end progress)

    moves = chart(on_change: "change", editable: ["move"])
    refute moves =~ "data-grip"
    locked = %{id: "l", label: "L", start: ~D[2026-10-05], locked: true}
    refute attr_of(chart(on_change: "change", tasks: [locked]), "#g-bar-l", "data-edit")
  end

  test "the chosen task, the buttons and the slots" do
    assert all(chart(on_select: "pick", value: :dig), "[data-gantt-row]", "aria-selected") ==
             ~w(false true false false false)

    refute attr_of(chart(), "#g-row-dig", "aria-selected")

    html = chart(on_scale_change: "scale", scales: ~w(day week), target: "#box")
    assert all(html, "[role=menuitemradio]", "value") == ~w(day week)
    assert all(html, "[role=menuitemradio]", "data-key") == ~w(d w)
    assert all(html, "[role=menuitemradio]", "aria-checked") == ~w(false true)
    assert attr_of(html, "#g-scale-day", "phx-click") =~ "scale"
    assert text(html, "#g-scale") == "Scale: Week"
    assert text(html, "#g-title") == "October to December 2026"

    # Without the event there is nothing to choose, and without `controls` no bar.
    refute chart() =~ "menuitemradio"
    assert attr_of(chart(), "#g-next", "aria-label") == "Next"
    refute chart(controls: false) =~ "gantt-controls"
    html = chart(on_scale_change: "scale", shortcuts: false)
    refute html =~ "<kbd"
    assert all(html, "[data-key]", "id") == []
    assert html =~ "data-gantt-today"

    assigns = %{tasks: @tasks}

    html =
      rendered_to_string(~H"""
      <.gantt id="g" label="Plan" tasks={@tasks}>
        <:name :let={row}>{row.task[:label] || "?"}!</:name>
        <:bar :let={bar}>{bar.progress} of 100</:bar>
        <:tooltip_content :let={bar}>until {bar.end}</:tooltip_content>
        <:col :let={row} label="From">{row.start}</:col>
      </.gantt>
      """)

    assert text(html, "#g-row-dig [role=rowheader]") == "Dig!"
    assert text(html, "#g-bar-dig") == "100 of 100"
    assert text(html, "#g-bar-dig-tip") == "until 2026-10-08"
    assert text(html, "#g-row-dig") =~ "2026-10-05"
  end

  test "while loading" do
    with_locale("en", fn ->
      html = chart(tasks: [], loading: true)
      assert text(html, "[aria-busy=true] [role=status]") == "Loading"
      refute html =~ "Nothing here."
      assert attr_of(chart(loading: true), "[role=treegrid]", "aria-busy") == "true"
    end)
  end

  test "put_change/2 writes what the browser sent, wherever the task is" do
    sent = %{"start" => "2026-10-06", "end" => "2026-10-10", "progress" => 30}

    [build, _later] = put_change(@tasks, Map.put(sent, "value", "dig"))

    assert %{start: ~D[2026-10-06], end: ~D[2026-10-10], progress: 30} =
             Enum.find(build.children, &(&1[:id] == "dig"))

    [build, _later] = put_change(@tasks, Map.put(sent, "value", "lay"))
    assert Enum.at(build.children, 1)["end"] == ~D[2026-10-10]
    refute is_map_key(Enum.at(build.children, 1), :end)

    # a summary, a wrong date and an end before the start change nothing
    assert put_change(@tasks, Map.put(sent, "value", "build")) == @tasks

    for bad <- [%{"end" => "soon"}, %{"end" => "2026-10-01"}, %{"start" => nil}] do
      assert put_change(@tasks, sent |> Map.put("value", "dig") |> Map.merge(bad)) == @tasks
    end

    row = [%{id: "p", bars: [%{id: "x", start: nil}]}]

    assert [%{bars: [%{start: ~D[2026-10-06], progress: 30}]}] =
             put_change(row, Map.put(sent, "value", "x"))
  end

  test "what cannot be drawn raises with a clear message" do
    assert_raise ArgumentError, ~r/label/, fn -> chart(label: nil) end
    assert_raise ArgumentError, ~r/scale "year"/, fn -> chart(scale: "year") end

    for {task, message} <- [
          {%{label: "x"}, ~r/no `id`/},
          {%{id: 1, start: "soon"}, ~r/"soon"/},
          {%{id: 1, start: ~D[2026-10-05], end: ~D[2026-10-01]}, ~r/ends before/},
          {%{id: 1, start: ~D[2026-10-05], tone: "pink"}, ~r/"pink"/}
        ] do
      assert_raise ArgumentError, message, fn -> chart(tasks: [task]) end
    end
  end

  test "the title is in the months of the time line, in both languages" do
    title = &text(chart(from: &1, to: &2), "#g-title")
    assert title.(~D[2026-10-02], ~D[2026-10-30]) == "October 2026"
    assert title.(~D[2026-10-02], ~D[2026-11-30]) == "October to November 2026"
    assert title.(~D[2026-10-02], ~D[2027-01-30]) == "October 2026 to January 2027"

    html =
      Gettext.with_locale("sw", fn -> chart(from: ~D[2026-10-02], to: ~D[2026-11-30]) end)

    assert text(html, "#g-title") == "Oktoba hadi Novemba 2026"
  end

  # The two components keep their own copy of the bar and its menu.
  test "a chart with no rows has a bar only for the actions of the host" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.gantt id="g" label="Plan" tasks={[]} />
      """)

    refute html =~ "gantt-controls"

    html =
      rendered_to_string(~H"""
      <.gantt id="g" label="Plan" tasks={[]} loading>
        <:actions>Add</:actions>
      </.gantt>
      """)

    assert html =~ "gantt-controls"
    refute html =~ "data-gantt-today"
  end

  test "the bar has the classes of the bar of event_calendar" do
    assigns = %{}

    calendar =
      rendered_to_string(~H"""
      <MojaUI.Components.EventCalendar.event_calendar id="g" label="Diary" on_navigate="show">
        <:actions>New</:actions>
      </MojaUI.Components.EventCalendar.event_calendar>
      """)

    plan =
      rendered_to_string(~H"""
      <.gantt
        id="g"
        label="Plan"
        tasks={[%{id: "a", label: "A", start: ~D[2026-10-05], end: ~D[2026-10-06]}]}
        narrow="timeline"
        on_scale_change="scale"
      >
        <:actions>New</:actions>
      </.gantt>
      """)

    classes = fn html, selector ->
      found = all(html, selector, "class")
      assert found != [], selector
      found |> hd() |> String.split() |> Enum.sort() |> Enum.reject(&(&1 =~ "aria-disabled"))
    end

    for {ours, theirs} <- [
          {"[data-slot=gantt-controls]", "[data-slot=event-calendar-bar]"},
          {"[data-slot=gantt-controls] > div", "[data-slot=event-calendar-bar] > div"},
          {"[data-slot=gantt-controls] > .ms-auto", "[data-slot=event-calendar-bar] > .ms-auto"},
          {"[data-slot=gantt-controls] > .ms-auto > span",
           "[data-slot=event-calendar-bar] > .ms-auto > span"},
          {"#g-today", "#g-today"},
          {"#g-scale", "#g-view"},
          {"#g-previous", "#g-previous"},
          {"#g-next", "#g-next"},
          {"#g-title", "#g-title"},
          {"[role=menu]", "[role=menu]"},
          {"[role=menu] p", "[role=menu] p"},
          {"[role=menuitemradio]", "[role=menuitemradio]"},
          {"[role=menuitemradio] kbd", "[role=menuitemradio] kbd"},
          {"#g-hint", "#g-hint"}
        ],
        do: assert({ours, classes.(plan, ours)} == {ours, classes.(calendar, theirs)})
  end
end
