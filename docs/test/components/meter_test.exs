defmodule MojaUIDocs.Components.MeterTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Meter

  test "a meter with its ARIA values and a round track" do
    assigns = %{}
    html = rendered_to_string(~H|<Meter.meter id="m" value={6} max={16} label="Lines" />|)

    meter = "#m [role=meter]"
    assert attr_of(html, meter, "aria-label") == "Lines"
    assert attr_of(html, meter, "aria-valuemin") == "0"
    assert attr_of(html, meter, "aria-valuemax") == "16"
    assert attr_of(html, meter, "aria-valuenow") == "6"
    assert "rounded-full" in classes(html, meter)
    assert attr_of(html, "#m", "data-state") == "ok"
    assert attr_of(html, "[data-slot=meter-fill]", "style") == "width: 37.5%"
    assert "bg-muted-foreground" in classes(html, "[data-slot=meter-fill]")
  end

  test "the state turns warm at 80% and destructive at the limit" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Meter.meter id="w" value={13} max={16} label="A" />
      <Meter.meter id="f" value={16} max={16} label="B" />
      <Meter.meter id="o" value={40} max={16} label="C" />
      """)

    assert attr_of(html, "#w", "data-state") == "warn"
    assert "bg-destructive/60" in classes(html, "#w [data-slot=meter-fill]")
    assert attr_of(html, "#f", "data-state") == "bad"
    assert "bg-destructive" in classes(html, "#f [data-slot=meter-fill]")
    # a value above the limit is clamped
    assert attr_of(html, "#o [role=meter]", "aria-valuenow") == "16"
  end

  test "valuetext names the level in words, else value / max" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Meter.meter id="p" value={12} max={15} label="Minutes" valuetext="80%" />
      <Meter.meter id="d" value={1200} max={1500} label="Minutes" />
      """)

    assert attr_of(html, "#p [role=meter]", "aria-valuetext") == "80%"
    assert attr_of(html, "#d [role=meter]", "aria-valuetext") == "1,200 / 1,500"
  end

  test "show_text writes the numbers in tabular figures" do
    assigns = %{}
    html = rendered_to_string(~H|<Meter.meter id="m" value={10} max={16} label="L" show_text />|)
    assert html =~ "tabular-nums"
    assert html =~ "/ 16"
  end

  test "a meter without a label raises" do
    assigns = %{}

    assert_raise ArgumentError, ~r/label/, fn ->
      rendered_to_string(~H|<Meter.meter value={1} max={2} />|)
    end
  end

  test "a limit of zero raises" do
    assigns = %{}

    assert_raise ArgumentError, ~r/max/, fn ->
      rendered_to_string(~H|<Meter.meter value={1} max={0} label="x" />|)
    end
  end

  test "over the limit the bar is full but the numbers stay true" do
    assigns = %{}

    html =
      rendered_to_string(~H|<Meter.meter id="m" value={1200} max={1000} label="L" show_text />|)

    assert attr_of(html, "[data-slot=meter-fill]", "style") == "width: 100.0%"
    assert attr_of(html, "#m [role=meter]", "aria-valuenow") == "1000"
    assert attr_of(html, "#m [role=meter]", "aria-valuetext") == "1,200 / 1,000"
    assert html =~ ~s(<span class="text-foreground">1,200</span> / 1,000)
  end

  test "zero is empty, and just under the limit is not at the limit" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Meter.meter id="z" value={0} max={10} label="A" />
      <Meter.meter id="n" value={9999} max={10_000} label="B" />
      """)

    assert attr_of(html, "#z [data-slot=meter-fill]", "style") == "width: 0.0%"
    assert attr_of(html, "#n", "data-state") == "warn"
  end
end
