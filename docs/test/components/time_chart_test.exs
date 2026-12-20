defmodule MojaUIDocs.Components.TimeChartTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.TimeChart

  @series [
    %{name: "Staff", color: "chart-2"},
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
    assert html =~ "var(--chart-2)"
  end
end
