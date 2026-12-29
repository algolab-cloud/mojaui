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

  describe "looks" do
    defp look(html), do: Jason.decode!(attr_of(html, "#c-canvas", "data-look"))

    test "without any, the names are the ones that change nothing" do
      assigns = %{options: @options}
      html = rendered_to_string(~H|<Chart.chart id="c" label="Calls" options={@options} />|)

      assert look(html) == %{
               "fill" => nil,
               "stroke" => nil,
               "glow" => false,
               "dots" => nil,
               "reveal" => "none",
               "highlight" => false,
               "trace" => false,
               "legend" => "auto",
               "legendShape" => "dot",
               "tooltip" => "card",
               "brush" => false,
               "group" => nil,
               "loading" => false
             }

      refute html =~ "chart-background"
      refute html =~ "chart-loading"
      assert attr_of(html, "#c-canvas", "data-select") == nil
      assert attr_of(html, "#c-canvas", "phx-target") == nil
    end

    test "each name reaches the hook" do
      assigns = %{options: @options}

      html =
        rendered_to_string(~H"""
        <Chart.chart
          id="c"
          label="Calls"
          options={@options}
          fill="hatched"
          stroke="flowing"
          glow
          dots="halo"
          reveal="edges"
          highlight
          trace
          legend="end"
          legend_shape="bar"
          tooltip="glass"
          brush
          group="calls"
          on_select="pick"
          target="#there"
        />
        """)

      assert %{
               "fill" => "hatched",
               "stroke" => "flowing",
               "glow" => true,
               "dots" => "halo",
               "reveal" => "edges",
               "highlight" => true,
               "trace" => true,
               "legend" => "end",
               "legendShape" => "bar",
               "tooltip" => "glass",
               "brush" => true,
               "group" => "calls"
             } = look(html)

      assert attr_of(html, "#c-canvas", "data-select") == "pick"
      assert attr_of(html, "#c-canvas", "phx-target") == "#there"
    end

    test "a background is drawn for the eye only" do
      for background <- ~w(dots grid lines checks) do
        assigns = %{options: @options, background: background}

        html =
          rendered_to_string(
            ~H|<Chart.chart id="c" label="x" options={@options} background={@background} />|
          )

        assert attr_of(html, "[data-slot=chart-background]", "aria-hidden") == "true"
      end
    end

    test "while it loads the picture is busy and says so" do
      assigns = %{options: @options}
      html = rendered_to_string(~H|<Chart.chart id="c" label="x" options={@options} loading />|)
      assert attr_of(html, "#c > [role=img]", "aria-busy") == "true"
      assert "opacity-0" in classes(html, "#c > [role=img]")
      assert html =~ ~s(data-slot="chart-loading")
      assert look(html)["loading"]
    end

    test "a typo raises and names the choices" do
      for name <- ~w(fill stroke dots reveal legend legend_shape tooltip background)a do
        assigns = %{looks: %{name => "nope"}, options: @options}

        assert_raise ArgumentError, ~r/#{name}="nope"> must be one of/, fn ->
          rendered_to_string(~H|<Chart.chart id="c" label="x" options={@options} {@looks} />|)
        end
      end
    end

    test "a typo in one series raises, with atom and with string keys" do
      for series <- [%{type: "bar", fill: "nope"}, %{"type" => "line", "dots" => "nope"}] do
        assigns = %{options: %{series: [series]}}

        assert_raise ArgumentError, ~r/series (fill|dots)="nope"/, fn ->
          rendered_to_string(~H|<Chart.chart id="c" label="x" options={@options} />|)
        end
      end
    end
  end
end
