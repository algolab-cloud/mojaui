defmodule MojaUIDocs.Components.CellChartTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.CellChart

  defp text(html),
    do: html |> LazyHTML.from_fragment() |> LazyHTML.text() |> String.split() |> Enum.join(" ")

  test "a line says what it shows and writes the last number, past a missing one" do
    html = render_component(&cell_line/1, points: [1, 2300, nil], label: "Visits", class: "mt-2")
    assert text(html) == "Visits: 2,300"
    assert "mt-2" in classes(html, "[data-slot=cell-line]")
    assert attr_of(html, "svg", "aria-hidden") == "true"
    assert "text-chart-1" in classes(html, "svg")

    hidden = render_component(&cell_line/1, points: [1, 2], label: "Visits", show_value: false)
    assert "sr-only" in classes(hidden, "[data-slot=cell-line] > span:last-child")
    assert text(render_component(&cell_line/1, points: [], label: "Visits")) == "Visits: —"
  end

  test "a bar fills its share, and the text tells more than the whole" do
    html = render_component(&cell_bar/1, value: 30, max: 40, tone: "chart-3")
    assert attr_of(html, "[data-slot=cell-bar-track] .bg-chart-3", "style") == "width:75.0%"
    assert text(html) == "75%"
    over = render_component(&cell_bar/1, value: 60, max: 40)

    assert attr_of(over, "[data-slot=cell-bar-track] .bg-chart-1", "style") =~
             ~r/width:100(\.0)?%/

    assert text(over) == "150%"
    assert text(render_component(&cell_bar/1, value: 60, max: 40, display: "60 l")) == "60 l"
  end

  test "a target draws a mark, and the bar on its wrong side loses the colour" do
    bar = &render_component(fn a -> cell_bar(a) end, Keyword.merge([max: 100, target: 75], &1))
    reached = with_locale("en", fn -> bar.(value: 80) end)
    assert attr_of(reached, "[data-slot=cell-bar-target]", "style") == "inset-inline-start:75.0%"
    assert text(reached) == "80% The target of 75 is reached"
    assert reached =~ "bg-chart-1"

    below = with_locale("sw", fn -> bar.(value: 20) end)
    assert text(below) == "20% Chini ya lengo la 75"
    refute below =~ "bg-chart-1"
    assert bar.(value: 20, good: "under") =~ "bg-chart-1"
    refute bar.(value: 80, good: "under") =~ "bg-chart-1"
  end

  test "a ring draws its share, and nothing at zero but the track" do
    html = render_component(&cell_ring/1, value: 25)
    assert attr_of(html, "circle:last-child", "stroke-dasharray") == "25.0 100"
    assert text(html) == "25%"
    zero = render_component(&cell_ring/1, value: 0)
    assert zero |> LazyHTML.from_fragment() |> LazyHTML.query("circle") |> Enum.count() == 1
  end

  test "a change has an arrow, a sign and the colour of its news" do
    change = &with_locale("en", fn -> render_component(fn a -> cell_change(a) end, &1) end)
    up = change.(value: 12.5)
    assert text(up) == "Up +12.5%"
    assert "text-success" in classes(up, "[data-way=up]")
    assert "text-destructive" in classes(change.(value: 3, good: "down"), "[data-way=up]")
    down = change.(value: -1200, unit: " kg")
    assert text(down) == "Down −1,200 kg"
    assert "text-destructive" in classes(down, "[data-way=down]")
    assert "text-muted-foreground" in classes(change.(value: 0), "[data-way=flat]")
    sw = with_locale("sw", fn -> render_component(&cell_change/1, value: 2) end)
    assert text(sw) == "Imepanda +2%"
  end

  test "a score fills its dots and says the number" do
    html = with_locale("en", fn -> render_component(&cell_score/1, value: 3.6, max: 5) end)
    dots = html |> LazyHTML.from_fragment() |> LazyHTML.query(".bg-primary") |> Enum.count()
    assert dots == 4
    on = html |> LazyHTML.from_fragment() |> LazyHTML.query("[data-on]") |> Enum.count()
    assert on == 4
    assert text(html) == "3.6 out of 5"
    sw = with_locale("sw", fn -> render_component(&cell_score/1, value: 3) end)
    assert text(sw) == "3 kati ya 5"
  end

  test "a heat is a tint from its smallest to its largest value" do
    heat =
      &attr_of(
        render_component(fn a -> cell_heat(a) end, &1),
        "[data-slot=cell-heat]",
        "data-heat"
      )

    assert heat.(value: 0, max: 10) == "0"
    assert heat.(value: 10, max: 10) == "35"
    assert heat.(value: 99, max: 10) == "35"
    assert heat.(value: 15, min: 10, max: 20) == "18"
    assert heat.(value: 5, max: 0) == "0"
    html = render_component(&cell_heat/1, value: 9.96, max: 10, tone: "success")
    assert text(html) == "10"
    assert html =~ "var(--success)"
  end

  test "a missing value is a dash with no shape" do
    for {fun, opts} <- [
          {&cell_bar/1, [max: 10, target: 5]},
          {&cell_ring/1, []},
          {&cell_change/1, []},
          {&cell_score/1, []},
          {&cell_heat/1, [max: 10]}
        ] do
      html = render_component(fun, [value: nil] ++ opts)
      assert text(html) == "—"
      refute html =~ "<svg"
      refute html =~ "cell-bar-track"
    end
  end

  test "a whole of zero raises" do
    assert_raise ArgumentError, ~r/`max` above 0/, fn ->
      render_component(&cell_bar/1, value: 1, max: 0)
    end
  end
end
