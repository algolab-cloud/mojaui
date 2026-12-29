defmodule MojaUIDocs.Components.CalendarTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.Calendar

  defp calendar_html(attrs \\ []) do
    assigns = %{attrs: Map.new(attrs)}

    rendered_to_string(~H"""
    <.calendar id="due" {@attrs} />
    """)
  end

  # The day and weekday parts live in <template>s, which LazyHTML does not
  # parse into the tree.
  defp template_classes(html, tag) do
    [_, class] = Regex.run(~r{<#{tag}[^>]*class="([^"]*)"}, html)
    String.split(class)
  end

  describe "day_shape" do
    test "round makes circles, and round ends for the band of a range" do
      square = template_classes(calendar_html(), "ui-calendar-day")
      assert "rounded-md" in square
      refute "rounded-full" in square

      round = template_classes(calendar_html(day_shape: "round"), "ui-calendar-day")
      assert "rounded-full" in round
      refute "rounded-md" in round

      range =
        template_classes(calendar_html(day_shape: "round", mode: "range"), "ui-calendar-day")

      assert "data-range-middle:first:rounded-s-full" in range
      refute "data-range-middle:first:rounded-s-md" in range
      assert "[&amp;:is([data-range-start],[data-range-end])]:before:rounded-full" in range
    end
  end

  describe "markup" do
    test "ids derive from the calendar's id; the wrapper is a moja root" do
      html = calendar_html()

      root_id = attr_of(html, "[data-moja-root]", "id")
      assert root_id =~ ~r/^due-[0-9a-z]+$/
      assert attr_of(html, "[data-moja-root]", "data-moja-id") == "due"
      assert attr_of(html, "[data-moja-root]", "phx-update") == "ignore"
      assert attr_of(html, "[data-moja-root]", "data-moja-root") == "ignore"
      assert attr_of(html, "ui-calendar", "id") == "due-calendar"
      assert attr_of(html, "ui-calendar", "data-moja-el") == ""
      assert attr_of(html, "#due-previous", "type") == "button"
      assert attr_of(html, "#due-next", "type") == "button"
      assert attr_of(html, "ui-calendar-heading", "id") == "due-heading"
      assert attr_of(html, "ui-calendar-grid", "id") == "due-grid"
    end

    test "the grid keeps the room of the rows it will have" do
      weeks = fn attrs -> attr_of(calendar_html(attrs), "ui-calendar > div", "style") end

      for {month, sunday, monday} <- [{"2026-02", 4, 5}, {"2026-03", 5, 6}, {"2026-05", 6, 5}] do
        assert weeks.(month: month, week_starts_on: 0) == "--weeks:#{sunday}"
        assert weeks.(month: month, week_starts_on: 1) == "--weeks:#{monday}"
      end

      assert weeks.(month: "2026-02", week_starts_on: 0, fixed_weeks: true) == "--weeks:6"
    end

    test "the caption's month and year lists are named, nameless for the form, and optional" do
      refute calendar_html() =~ "data-moja-caption"

      html = calendar_html(caption: "dropdown")
      assert attr_of(html, "select#due-month", "aria-label") == "Month"
      assert attr_of(html, "select#due-year", "aria-label") == "Year"
      assert attr_of(html, "select#due-month", "name") == nil
      assert attr_of(html, "#due-heading", "class") == "sr-only"
    end

    test "value as a string or a Date reaches data-moja-value and default-value" do
      for value <- ["2026-10-16", ~D[2026-10-16]] do
        html = calendar_html(value: value)
        assert attr_of(html, "[data-moja-root]", "data-moja-value") == "2026-10-16"
        assert attr_of(html, "ui-calendar", "default-value") == "2026-10-16"
      end

      html = calendar_html()
      assert attr_of(html, "[data-moja-root]", "data-moja-value") == ""
      assert attr_of(html, "ui-calendar", "default-value") == nil
    end

    test "a value that is not an ISO date raises" do
      assert_raise ArgumentError, ~r/ISO string/, fn -> calendar_html(value: "16/10/2026") end
      assert_raise ArgumentError, ~r/ISO string/, fn -> calendar_html(value: 20_261_016) end
    end

    test "min, max, month, today and unavailable dates reach the element" do
      html =
        calendar_html(
          min: "2026-10-05",
          max: ~D[2026-11-20],
          month: "2026-10",
          today: "2026-10-12",
          unavailable: ["2026-10-17", ~D[2026-10-18]]
        )

      assert attr_of(html, "ui-calendar", "min") == "2026-10-05"
      assert attr_of(html, "ui-calendar", "max") == "2026-11-20"
      assert attr_of(html, "ui-calendar", "default-month") == "2026-10"
      assert attr_of(html, "ui-calendar", "today") == "2026-10-12"
      assert attr_of(html, "ui-calendar", "unavailable") == "2026-10-17,2026-10-18"

      assert attr_of(calendar_html(month: ~D[2026-03-09]), "ui-calendar", "default-month") ==
               "2026-03"
    end

    test "a new month gives the wrapper a new id; new bounds or a value do not" do
      a = attr_of(calendar_html(), "[data-moja-root]", "id")
      m = attr_of(calendar_html(month: "2026-11"), "[data-moja-root]", "id")
      b = attr_of(calendar_html(min: "2026-10-05", max: "2026-10-30"), "[data-moja-root]", "id")
      c = attr_of(calendar_html(value: "2026-10-16"), "[data-moja-root]", "id")
      refute a == m
      assert a == b
      assert a == c
    end

    test "the bounds travel on the wrapper, for the browser to write to the calendar" do
      html = calendar_html(min: "2026-10-05", max: "2026-10-30", unavailable: ["2026-10-07"])
      assert attr_of(html, "[data-moja-root]", "data-moja-min") == "2026-10-05"
      assert attr_of(html, "[data-moja-root]", "data-moja-max") == "2026-10-30"
      assert attr_of(html, "[data-moja-root]", "data-moja-unavailable") == "2026-10-07"
      assert attr_of(calendar_html(), "[data-moja-root]", "data-moja-min") == nil
    end

    test "on_change is encoded on the wrapper with its target" do
      html = calendar_html(on_change: "picked", target: "#here")
      encoded = attr_of(html, "[data-moja-root]", "data-moja-on-change")
      assert encoded =~ "picked"
      assert encoded =~ "#here"
    end

    test "disabled, outside days and fixed weeks reach the element" do
      html = calendar_html(disabled: true, show_outside_days: false, fixed_weeks: true)
      assert attr_of(html, "ui-calendar", "disabled") == ""
      assert attr_of(html, "ui-calendar", "show-outside-days") == "false"
      assert attr_of(html, "ui-calendar", "fixed-weeks") == ""
      assert attr_of(calendar_html(), "ui-calendar", "show-outside-days") == "true"
    end
  end

  describe "several days, ranges and months" do
    test "a range takes a Date.Range, a pair, a list and a map, and is put in order" do
      for value <- [
            Date.range(~D[2026-10-12], ~D[2026-10-16]),
            {"2026-10-16", ~D[2026-10-12]},
            ["2026-10-12", "2026-10-16"],
            %{"from" => "2026-10-12", "to" => "2026-10-16"},
            %{from: ~D[2026-10-12], to: ~D[2026-10-16]}
          ] do
        html = calendar_html(mode: "range", value: value)
        assert attr_of(html, "ui-calendar", "mode") == "range"
        assert attr_of(html, "ui-calendar", "default-value") == "2026-10-12,2026-10-16"

        assert attr_of(html, "[data-moja-root]", "data-moja-value") ==
                 ~s(["2026-10-12","2026-10-16"])
      end

      for empty <- [nil, "", [], {nil, "2026-10-16"}] do
        html = calendar_html(mode: "range", value: empty)
        assert attr_of(html, "[data-moja-root]", "data-moja-value") == ""
      end

      assert_raise ArgumentError, ~r/a range as/, fn ->
        calendar_html(mode: "range", value: "2026-10-12")
      end
    end

    test "several days are sorted, each once" do
      html = calendar_html(mode: "multiple", value: ["2026-10-16", ~D[2026-10-12], "2026-10-16"])

      assert attr_of(html, "[data-moja-root]", "data-moja-value") ==
               ~s(["2026-10-12","2026-10-16"])
    end

    test "months side by side: a grid each, by offset, over the end of the year" do
      with_locale("sw", fn ->
        html = calendar_html(months: 2, month: "2026-12", page_by: "page")
        assert attr_of(html, "ui-calendar", "months") == "2"
        assert attr_of(html, "ui-calendar", "page-by") == "page"
        assert attr_of(html, "#due-grid", "offset") == "0"
        assert attr_of(html, "#due-grid-1", "offset") == "1"
        assert html =~ ~r{data-moja-month="1"[^>]*>\s*Januari 2027\s*<}
        assert html =~ "Desemba 2026, Januari 2027"
      end)

      html = calendar_html(months: 2, caption: "dropdown")
      assert attr_of(html, "select#due-month-1", "data-moja-offset") == "1"
    end

    test "limits of a range, and unavailable days given as a Date.Range" do
      html =
        calendar_html(
          mode: "range",
          min_days: 2,
          max_days: 7,
          allow_unavailable: true,
          unavailable: [Date.range(~D[2026-10-05], ~D[2026-10-07]), "2026-10-20"]
        )

      assert attr_of(html, "ui-calendar", "min-days") == "2"
      assert attr_of(html, "ui-calendar", "max-days") == "7"
      assert attr_of(html, "ui-calendar", "allow-unavailable") == ""

      assert attr_of(html, "ui-calendar", "unavailable") ==
               "2026-10-05,2026-10-06,2026-10-07,2026-10-20"
    end

    test "the name of a week row is translated" do
      week = fn html -> JSON.decode!(attr_of(html, "ui-calendar", "data-moja-names"))["week"] end

      assert with_locale("en", fn -> week.(calendar_html(show_week_numbers: true)) end) ==
               "Week {number}"

      assert with_locale("sw", fn -> week.(calendar_html(show_week_numbers: true)) end) ==
               "Wiki ya {number}"

      assert attr_of(calendar_html(), "ui-calendar", "data-moja-week-numbers") == nil
    end
  end

  describe "classes (shadcn new-york v4)" do
    test "the root: p-3, a 32 px cell size, the caller's class merged" do
      cls = classes(calendar_html(class: "rounded-md border"), "ui-calendar")
      assert "p-3" in cls
      assert "[--cell-size:--spacing(8)]" in cls
      assert "rounded-md" in cls
      assert "border" in cls
    end

    test "days: rounded-md cells of the cell size, selected bg-primary, today bg-accent, outside muted" do
      cls = template_classes(calendar_html(), "ui-calendar-day")
      assert "rounded-md" in cls
      assert "min-w-(--cell-size)" in cls
      assert "aspect-square" in cls
      assert "data-selected:bg-primary" in cls
      assert "data-selected:text-primary-foreground" in cls
      assert "data-today:not-data-selected:bg-accent" in cls
      assert "data-outside:not-data-selected:text-muted-foreground" in cls
      refute Enum.any?(cls, &String.contains?(&1, "ring-ring/50"))
      refute "rounded" in cls
    end

    test "Previous and Next: ghost buttons the size of a cell, Lucide chevrons" do
      html = calendar_html()
      cls = classes(html, "#due-previous")
      assert "hover:bg-accent" in cls
      assert "size-(--cell-size)" in cls
      assert "rounded-md" in cls
      refute "size-9" in cls
      refute "h-9" in cls
      assert html =~ ~r{id="due-previous".*?<path[^>]*d="m15 18-6-6 6-6"}s
      assert html =~ ~r{id="due-next".*?<path[^>]*d="m9 18 6-6-6-6"}s
    end

    test "weekday headers: muted, 0.8rem" do
      cls = template_classes(calendar_html(), "ui-calendar-weekday")
      assert "text-muted-foreground" in cls
      assert "text-[0.8rem]" in cls
    end
  end

  describe "text" do
    test "English: month names, Sunday first, the button names" do
      with_locale("en", fn ->
        html = calendar_html(value: "2026-10-16")
        assert attr_of(html, "#due-previous", "aria-label") == "Previous month"
        assert attr_of(html, "#due-next", "aria-label") == "Next month"
        assert attr_of(html, "ui-calendar", "week-starts-on") == "0"
        assert attr_of(html, "ui-calendar", "locale") == "en"
        assert html =~ ~r{<span data-moja-heading>October 2026</span>}
        names = JSON.decode!(attr_of(html, "ui-calendar", "data-moja-names"))
        assert hd(names["months"]) == "January"
        assert names["weekdays"] == ~w(Su Mo Tu We Th Fr Sa)
      end)
    end

    test "Kiswahili: month names, Monday first, the button names" do
      with_locale("sw", fn ->
        html = calendar_html(value: "2026-10-16")
        assert attr_of(html, "#due-previous", "aria-label") == "Mwezi uliopita"
        assert attr_of(html, "#due-next", "aria-label") == "Mwezi ujao"
        assert attr_of(html, "ui-calendar", "week-starts-on") == "1"
        assert attr_of(html, "ui-calendar", "locale") == "sw"
        assert html =~ ~r{<span data-moja-heading>Oktoba 2026</span>}
        names = JSON.decode!(attr_of(html, "ui-calendar", "data-moja-names"))
        assert Enum.at(names["months"], 9) == "Oktoba"
        assert names["weekdays"] == ~w(Jpi Jtt Jnn Jtn Alh Iju Jmo)
      end)
    end

    test "the caller's week_starts_on and locale win" do
      with_locale("sw", fn ->
        html = calendar_html(week_starts_on: 0, locale: "sw-KE")
        assert attr_of(html, "ui-calendar", "week-starts-on") == "0"
        assert attr_of(html, "ui-calendar", "locale") == "sw-KE"
      end)
    end
  end

  describe "the examples" do
    import Phoenix.ConnTest, only: [build_conn: 0, get: 2]

    @endpoint MojaUIDocsWeb.Endpoint

    test "every calendar example renders in both languages" do
      conn = build_conn()

      for example <- ~w(basic min_max server_value) do
        {:ok, _view, html} = live(conn, "/examples/calendar/#{example}?locale=en")
        assert html =~ "<ui-calendar", example

        {:ok, _view, sw} = live(conn, "/examples/calendar/#{example}?locale=sw")
        assert sw =~ "<ui-calendar", example
        assert sw =~ "Oktoba 2026", example
      end

      {:ok, _view, sw} = live(conn, "/examples/calendar/server_value?locale=sw")
      assert sw =~ "Chagua 31 Oktoba"
      refute sw =~ "Choose October 31"
    end

    test "the server sets the value through data-moja-value" do
      {:ok, view, _html} = live(build_conn(), "/examples/calendar/server_value")
      html = view |> element("#calendar-server-set") |> render_click()
      assert attr_of(html, "[data-moja-id=calendar-server]", "data-moja-value") == "2026-10-31"
      html = view |> element("#calendar-server-clear") |> render_click()
      assert attr_of(html, "[data-moja-id=calendar-server]", "data-moja-value") == ""
    end
  end
end
