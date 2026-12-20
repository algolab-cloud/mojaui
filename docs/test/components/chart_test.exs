defmodule MojaUIDocs.Components.ChartTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Chart

  @options %{xAxis: %{type: "category", data: ["a", "b"]}, series: [%{type: "bar", data: [1, 2]}]}

  test "a hooked, ignored canvas named for screen readers, with the options as JSON" do
    assigns = %{options: @options}

    html =
      rendered_to_string(~H"""
      <Chart.chart id="c" label="Calls" options={@options} class="h-40" />
      """)

    canvas = "#c-canvas"
    assert attr_of(html, canvas, "phx-hook") =~ "Chart"
    assert attr_of(html, canvas, "phx-update") == "ignore"
    # the name is on the parent: a patch cannot change an ignored element
    assert attr_of(html, "#c > [role=img]", "aria-label") == "Calls"
    assert attr_of(html, canvas, "aria-label") == nil
    assert attr_of(html, canvas, "data-renderer") == "svg"

    assert Jason.decode!(attr_of(html, canvas, "data-options")) == %{
             "xAxis" => %{"type" => "category", "data" => ["a", "b"]},
             "series" => [%{"type" => "bar", "data" => [1, 2]}]
           }

    # the caller's height wins over the default
    assert "h-40" in classes(html, "#c")
    refute "h-72" in classes(html, "#c")
  end

  test "headers and rows make a hidden table" do
    assigns = %{options: @options}

    html =
      rendered_to_string(~H"""
      <Chart.chart
        id="c"
        label="Calls"
        options={@options}
        headers={["Day", "Calls"]}
        rows={[["Mon", 12], ["Tue", 18]]}
      />
      """)

    assert "sr-only" in classes(html, "[data-slot=chart-table]")
    assert html =~ ~s(<th scope="col">Day</th>)
    assert html =~ ~s(<th scope="row">Tue</th>)
    assert html =~ "<td>18</td>"
    assert html =~ "<caption>Calls</caption>"
  end

  test "without headers there is no table" do
    assigns = %{options: @options}
    html = rendered_to_string(~H|<Chart.chart id="c" label="Calls" options={@options} />|)
    refute html =~ "<table"
  end

  test "the message for a host without the library is in English" do
    with_locale("en", fn ->
      assigns = %{options: @options}
      html = rendered_to_string(~H|<Chart.chart id="c" label="Calls" options={@options} />|)

      assert attr_of(html, "#c-canvas", "data-missing") ==
               "The chart could not be drawn because the chart library is not loaded."
    end)
  end

  test "the message for a host without the library is in Kiswahili" do
    with_locale("sw", fn ->
      assigns = %{options: @options}
      html = rendered_to_string(~H|<Chart.chart id="c" label="Calls" options={@options} />|)
      assert attr_of(html, "#c-canvas", "data-missing") =~ "Chati haikuweza kuchorwa"
    end)
  end

  test "a chart without a label raises" do
    assigns = %{options: @options}

    assert_raise ArgumentError, ~r/label/, fn ->
      rendered_to_string(~H|<Chart.chart id="c" options={@options} />|)
    end
  end

  test "an unknown renderer raises" do
    assigns = %{options: @options}

    assert_raise ArgumentError, ~r/renderer/, fn ->
      rendered_to_string(~H|<Chart.chart id="c" label="x" options={@options} renderer="webgl" />|)
    end
  end

  test "a missing cell is a dash, not an empty cell" do
    assigns = %{options: @options}

    html =
      rendered_to_string(~H"""
      <Chart.chart
        id="c"
        label="x"
        options={@options}
        headers={["D", "N"]}
        rows={[["a", nil], ["b", 0]]}
      />
      """)

    assert html =~ "<td>—</td>"
    assert html =~ "<td>0</td>"
  end
end
