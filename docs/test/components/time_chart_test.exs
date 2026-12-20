defmodule MojaUIDocs.Components.TimeChartTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.TimeChart

  @series [
    %{name: "Staff", color: "chart-1"},
    %{name: "Missed", color: "destructive", hatch: true}
  ]
  @data [%{label: "09", values: [3, 1]}, %{label: "10", values: [5, 0]}]

  test "draws the columns, the legend and a hidden table with the x label" do
    assigns = %{series: @series, data: @data}

    html =
      rendered_to_string(~H"""
      <TimeChart.time_chart id="t" title="Calls" x_label="Hour" series={@series} data={@data} />
      """)

    assert html =~ ~s(data-slot="time-chart-col")
    assert length(Regex.scan(~r/data-slot="time-chart-legend"/, html)) == 2
    assert "sr-only" in classes(html, "[data-slot=time-chart-table]")
    assert html =~ ~s(<th scope="col">Hour</th>)
    assert html =~ ~s(<th scope="row">09</th>)
    assert html =~ "<caption>Calls</caption>"
    assert attr_of(html, "[data-slot=time-chart-col]", "title") == "09: Staff 3, Missed 1"
    # the plot is hidden from screen readers; the table is not
    assert html =~ ~s(aria-hidden="true")
  end

  test "only the top segment is rounded, a gap separates the others, hatch uses stripes" do
    assigns = %{series: @series, data: @data}

    html =
      rendered_to_string(~H"""
      <TimeChart.time_chart id="t" title="Calls" x_label="Hour" series={@series} data={@data} />
      """)

    segments = Regex.scan(~r/<span[^>]*data-slot="time-chart-segment"[^>]*>/, html)
    [[bottom], [top] | _] = segments
    refute bottom =~ "rounded-t-xs"
    refute bottom =~ "border-t-2"
    assert top =~ "rounded-t-xs"
    assert top =~ "border-t-2"
    assert top =~ "repeating-linear-gradient(135deg, var(--destructive)"
  end

  test "the axis rounds up to four equal steps and the cap line is drawn" do
    assert TimeChart.axis_max(5) == 8
    assert TimeChart.axis_max(16) == 20
    assert TimeChart.axis_max(0) == 4

    assigns = %{series: @series, data: @data}

    html =
      rendered_to_string(~H"""
      <TimeChart.time_chart
        id="t"
        title="C"
        x_label="H"
        series={@series}
        data={@data}
        cap={%{value: 4, label: "4 lines"}}
      />
      """)

    assert html =~ "4 lines"
    assert html =~ ~s(data-slot="time-chart-cap")
  end

  test "x_label is required" do
    assigns = %{series: @series, data: @data}

    assert_raise ArgumentError, ~r/x_label/, fn ->
      rendered_to_string(~H"""
      <TimeChart.time_chart id="t" title="C" series={@series} data={@data} />
      """)
    end
  end

  test "an unknown colour name never reaches the style attribute" do
    assigns = %{data: @data}

    html =
      rendered_to_string(~H"""
      <TimeChart.time_chart
        id="t"
        title="C"
        x_label="H"
        data={@data}
        series={[%{name: "A", color: "red; x: y"}, %{name: "B", color: "chart-3"}]}
      />
      """)

    refute html =~ "red; x"
    assert html =~ "var(--chart-1)"
  end

  test "the axis holds every size in whole steps" do
    for top <- [1, 3, 9, 41, 101, 399, 1001, 1_234_567, 98_765_432_100] do
      max = TimeChart.axis_max(top)
      assert max >= top and rem(max, 4) == 0
      assert max <= top * 4
    end

    assert TimeChart.axis_max(1_234_567) == 2_000_000
  end

  test "zero, negative, missing and left-out values" do
    assigns = %{
      series: @series,
      data: [
        %{label: "a", values: [0, 0]},
        %{label: "b", values: [-5, nil]},
        %{label: "c", values: [12_000]}
      ]
    }

    html =
      rendered_to_string(~H"""
      <TimeChart.time_chart id="t" title="C" x_label="H" series={@series} data={@data} />
      """)

    cells = Regex.scan(~r/<td>(.*?)<\/td>/, html, capture: :all_but_first) |> List.flatten()
    assert cells == ["0", "0", "-5", "—", "12,000", "—"]
    assert html =~ ~s(title="b: Staff -5, Missed —")
    # only the 12,000 is drawn, at 60% of an axis that ends at 20,000
    assert Regex.scan(~r/time-chart-segment/, html) |> length() == 1
    assert html =~ "height: 60.0%"
    assert html =~ "20,000"
  end

  test "the note follows the title, not the legend, where it would read as a series" do
    assigns = %{series: @series, data: @data}

    html =
      rendered_to_string(~H"""
      <TimeChart.time_chart
        id="t"
        title="Busy hours"
        note="calls"
        x_label="H"
        series={@series}
        data={@data}
      />
      """)

    places =
      for s <- ["<h3", "time-chart-note", "time-chart-legend"],
          do: elem(:binary.match(html, s), 0)

    assert places == Enum.sort(places)
  end

  test "a limit above the data stays inside the plot" do
    assigns = %{series: @series, data: @data}

    html =
      rendered_to_string(~H"""
      <TimeChart.time_chart
        id="t"
        title="C"
        x_label="H"
        series={@series}
        data={@data}
        cap={%{value: 16, label: "x"}}
      />
      """)

    assert attr_of(html, "[data-slot=time-chart-cap]", "style") =~ "* 0.8)"
  end
end
