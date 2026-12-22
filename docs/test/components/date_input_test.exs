defmodule MojaUIDocs.Components.DateInputTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.DateInput

  defp render_date(extra) do
    assigns = %{extra: Map.new(extra)}
    rendered_to_string(~H|<DateInput.date_input id="on" {@extra} />|)
  end

  defp order(html) do
    html
    |> LazyHTML.from_fragment()
    |> LazyHTML.query("input[data-part]")
    |> Enum.map(&(&1 |> LazyHTML.attribute("data-part") |> hd()))
  end

  test "needs an id or a field" do
    assigns = %{}

    assert_raise ArgumentError, ~r/needs an `id`/, fn ->
      rendered_to_string(~H|<DateInput.date_input name="on" />|)
    end
  end

  test "day first, and another order on request" do
    with_locale("en", fn -> assert order(render_date([])) == ~w(day month year) end)
    assert order(render_date(order: "mdy")) == ~w(month day year)
    assert order(render_date(order: "ymd")) == ~w(year month day)
  end

  test "a date fills the parts and the value it sends" do
    html = render_date(value: ~D[2026-03-08], name: "on")

    assert attr_of(html, "#on", "value") == "08"
    assert attr_of(html, "#on-month", "value") == "03"
    assert attr_of(html, "#on-year", "value") == "2026"
    assert attr_of(html, "#on-value", "value") == "2026-03-08"
    assert attr_of(html, "#on-value", "name") == "on"
  end

  test "the calendar is an option, with a named button" do
    refute render_date([]) =~ "data-segments-picker"

    with_locale("en", fn ->
      html = render_date(calendar: true)
      assert attr_of(html, "#on-picker-trigger-button", "aria-label") == "Choose a date"
      assert attr_of(html, ~s([data-moja-id="on-calendar"]), "data-moja-id") == "on-calendar"
    end)
  end

  test "names and messages in both languages" do
    with_locale("en", fn ->
      html = render_date(min: "2027-01-04")
      assert attr_of(html, "#on", "aria-label") == "Day"
      assert attr_of(html, "#on-root", "data-messages") =~ "Choose 04/01/2027 or later."
    end)

    with_locale("sw", fn ->
      html = render_date([])
      assert attr_of(html, "#on-month", "aria-label") == "Mwezi"
      assert attr_of(html, "#on-root", "data-messages") =~ "Tarehe hiyo haipo."
    end)
  end
end
