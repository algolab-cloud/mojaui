defmodule MojaUIDocs.Components.StatTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Stat

  test "an open stat has no frame and sets the figure in tabular numbers" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Stat.stat_band id="b" cols={3}>
        <Stat.stat id="s" label="Calls" value="128" />
      </Stat.stat_band>
      """)

    assert attr_of(html, "#b", "data-framed") == "false"
    refute "border" in classes(html, "#b")
    refute "rounded-xl" in classes(html, "#b")
    assert "sm:grid-cols-3" in classes(html, "#b dl")
    assert "tabular-nums" in classes(html, "[data-stat-value]")
    assert "text-3xl" in classes(html, "[data-stat-value]")
  end

  test "framed draws the border and rounded-xl" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Stat.stat_band id="b" framed>
        <Stat.stat label="Calls" value="1" />
      </Stat.stat_band>
      """)

    assert attr_of(html, "#b", "data-framed") == "true"
    assert "border" in classes(html, "#b")
    assert "rounded-xl" in classes(html, "#b")
  end

  test "spark draws an inline graph that is decorative unless named" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Stat.stat id="s" label="Calls" value="1" spark={[1, 3, 2, 5]} />
      """)

    assert attr_of(html, "#s [data-slot=sparkline]", "aria-hidden") == "true"
    assert html =~ "<polyline"
    assert html =~ "<polygon"

    named =
      rendered_to_string(~H"""
      <Stat.stat id="s" label="Calls" value="1" spark={[1, 3]} spark_label="Trend" />
      """)

    assert attr_of(named, "[data-slot=sparkline]", "role") == "img"
    assert attr_of(named, "[data-slot=sparkline]", "aria-label") == "Trend"
  end

  test "no graph for fewer than two points" do
    assigns = %{}
    html = rendered_to_string(~H|<Stat.stat label="Calls" value="1" spark={[4]} />|)
    refute html =~ "sparkline"
  end

  test "the change is coloured by whether its direction is good" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Stat.stat label="A" value="1" delta="3%" delta_dir="down" delta_good="down" />
      <Stat.stat label="B" value="1" delta="3%" delta_dir="down" />
      """)

    assert html =~ "text-success"
    assert html =~ "text-destructive"
  end

  test "the change is spoken in English" do
    with_locale("en", fn ->
      assigns = %{}
      html = rendered_to_string(~H|<Stat.stat label="A" value="1" delta="12%" delta_dir="up" />|)
      assert html =~ "Up 12%"
    end)
  end

  test "the change is spoken in Kiswahili, and the limit word too" do
    with_locale("sw", fn ->
      assigns = %{}

      html =
        rendered_to_string(
          ~H|<Stat.stat label="A" value="1" of="16" delta="12%" delta_dir="up" />|
        )

      assert html =~ "Imepanda 12%"
      assert html =~ "kati ya 16"
      refute html =~ "Up 12%"
    end)
  end

  test "prefix, unit and a missing value" do
    assigns = %{}

    html =
      rendered_to_string(~H|<Stat.stat label="A" value={nil} prefix="TZS" unit="%" />|)

    assert html =~ "TZS"
    assert html =~ "—"
    assert html =~ "%"
  end

  test "a missing point breaks the line instead of falling to zero" do
    assigns = %{}

    html =
      rendered_to_string(~H|<Stat.sparkline points={[5, 6, nil, 8, 7]} width={40} height={32} />|)

    assert Regex.scan(~r/<polyline\s+points="([^"]*)"/, html, capture: :all_but_first) == [
             ["0.0,29.0 10.0,20.33"],
             ["30.0,3.0 40.0,11.67"]
           ]
  end

  test "points that are all equal, single or absent" do
    assigns = %{}
    flat = rendered_to_string(~H|<Stat.sparkline points={[0, 0]} width={40} height={32} />|)
    assert flat =~ "0.0,16.0 40.0,16.0"

    one = rendered_to_string(~H|<Stat.sparkline points={[3]} />|)
    assert one =~ "<circle"

    for points <- [[], [nil, nil]] do
      assigns = %{points: points}
      refute rendered_to_string(~H|<Stat.sparkline points={@points} />|) =~ "<svg"
    end
  end

  test "a whole number is grouped in thousands" do
    assigns = %{}
    assert rendered_to_string(~H|<Stat.stat label="A" value={-1_234_567} />|) =~ "-1,234,567"
  end

  test "animate rolls the digits, keeps the text whole, and needs an id" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <MojaUI.Components.Stat.stat id="s" animate label="Calls" value={1280} spark={[1, 2, 3]} />
      """)

    assert html =~ ~s(<span class="sr-only">1,280</span>)
    assert "animate-reveal" in classes(html, "[data-slot=sparkline]")

    assert_raise ArgumentError, ~r/needs an `id`/, fn ->
      rendered_to_string(~H"""
      <MojaUI.Components.Stat.stat animate label="Calls" value={1} />
      """)
    end
  end
end
