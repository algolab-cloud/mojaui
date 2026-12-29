defmodule MojaUIDocs.Components.FunnelChartTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.FunnelChart

  @stages [
    %{label: "Issued", value: 200},
    %{label: "Paid", value: 50, color: "chart-3"}
  ]

  test "draws one segment per stage, an image name, and the shares" do
    assigns = %{stages: @stages}

    html =
      rendered_to_string(~H|<FunnelChart.funnel_chart id="f" label="Bills" stages={@stages} />|)

    assert attr_of(html, "#f [role=img]", "aria-label") == "Bills"
    assert html =~ ~s(data-funnel-stage="0")
    assert html =~ ~s(data-funnel-stage="1")
    assert html =~ "100%"
    assert html =~ "25%"
    assert "text-chart-3" in classes(html, "[data-funnel-stage='1'] svg")
    assert "text-chart-1" in classes(html, "[data-funnel-stage='0'] svg")
  end

  test "a hidden table lists each stage with its value and share" do
    with_locale("en", fn ->
      assigns = %{stages: @stages}

      html =
        rendered_to_string(~H|<FunnelChart.funnel_chart id="f" stages={@stages} />|)

      assert "sr-only" in classes(html, "[data-slot=funnel-chart-table]")
      assert html =~ "Share of the first stage"
      assert html =~ ~s(<th scope="row">Paid</th>)
      assert attr_of(html, "#f [role=img]", "aria-label") == "Funnel chart"
    end)
  end

  test "the hidden table and the name are in Kiswahili" do
    with_locale("sw", fn ->
      assigns = %{stages: @stages}
      html = rendered_to_string(~H|<FunnelChart.funnel_chart id="f" stages={@stages} />|)
      assert html =~ "Sehemu ya hatua ya kwanza"
      assert attr_of(html, "#f [role=img]", "aria-label") == "Chati ya faneli"
    end)
  end

  test "an empty list or a zero first stage draws nothing" do
    assigns = %{}

    assert rendered_to_string(~H|<FunnelChart.funnel_chart id="f" stages={[]} />|)
           |> String.trim() ==
             ""

    zero = [%{label: "A", value: 0}]
    assigns = %{zero: zero}

    assert rendered_to_string(~H|<FunnelChart.funnel_chart id="f" stages={@zero} />|)
           |> String.trim() == ""
  end

  test "a larger, a missing and a tiny later stage" do
    assigns = %{
      stages: [
        %{label: "A", value: 1_000_000},
        %{label: "B", value: 1_500_000},
        %{label: "C", value: nil},
        %{label: "D", value: 10}
      ]
    }

    html = rendered_to_string(~H|<FunnelChart.funnel_chart id="f" stages={@stages} />|)

    cells = Regex.scan(~r/<td>(.*?)<\/td>/, html, capture: :all_but_first) |> List.flatten()
    assert cells == ["1,000,000", "100%", "1,500,000", "150%", "—", "—", "10", "&lt;1%"]
    # never outside the box: the tallest ring starts at 6 of 100
    assert html =~ "M 0 6.0"
    refute html =~ ~r/M 0 -/
  end

  test "a missing first stage draws nothing" do
    assigns = %{stages: [%{label: "A", value: nil}, %{label: "B", value: 1}]}
    html = rendered_to_string(~H|<FunnelChart.funnel_chart id="f" stages={@stages} />|)
    assert String.trim(html) == ""
  end

  describe "narrow boxes" do
    test "the numbers move to a list below the width they need" do
      assigns = %{stages: @stages}
      html = rendered_to_string(~H|<FunnelChart.funnel_chart id="f" stages={@stages} />|)

      # two stages of "200" and "Issued": 2 x (3 x 8.5 + 26 + 4) and no more
      drawing = classes(html, "[data-slot=funnel-chart-drawing]")
      assert "[--inside:none]" in drawing
      assert "@3xs/funnel:[--inside:flex]" in drawing
      assert "@3xs/funnel:hidden" in classes(html, "[data-slot=funnel-chart-list]")
      assert attr_of(html, "[data-slot=funnel-chart-list]", "aria-hidden") == "true"
    end

    test "longer numbers, longer names and more stages ask for a wider box" do
      large = [%{label: "A", value: 1_248_500_000}, %{label: "B", value: 934_200_000}]
      named = [%{label: "Transportation", value: 2}, %{label: "B", value: 1}]
      many = for n <- 1..40, do: %{label: "A", value: 100 - n}

      # 2 x (13 x 8.5 + 30) = 281, and with a third stage 422
      assert "@2xs/funnel:[--inside:flex]" in drawing(large)
      assert "@md/funnel:[--inside:flex]" in drawing(large ++ [%{label: "C", value: nil}])

      assert "@3xs/funnel:[--inside:flex]" in drawing(named)
      refute Enum.any?(drawing(many), &(&1 =~ "/funnel:"))
    end

    test "class sets the height of the drawing, not of the list" do
      assigns = %{stages: @stages}

      html =
        rendered_to_string(~H|<FunnelChart.funnel_chart id="f" stages={@stages} class="h-72" />|)

      assert "h-72" in classes(html, "[data-slot=funnel-chart-drawing]")
      refute "h-48" in classes(html, "[data-slot=funnel-chart-drawing]")
      refute "h-72" in classes(html, "#f")
    end
  end

  defp drawing(stages) do
    assigns = %{stages: stages}

    ~H|<FunnelChart.funnel_chart id="f" stages={@stages} />|
    |> rendered_to_string()
    |> classes("[data-slot=funnel-chart-drawing]")
  end

  test "it moves at first show only when asked" do
    for on <- [true, false] do
      assigns = %{on: on}

      html =
        rendered_to_string(~H"""
        <MojaUI.Components.FunnelChart.funnel_chart
          id="x"
          stages={[%{label: "A", value: 3}, %{label: "B", value: 1}]}
          animate={@on}
        />
        """)

      assert html =~ "animate-reveal" == on
    end
  end
end
