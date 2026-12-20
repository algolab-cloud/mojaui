defmodule MojaUIDocs.Components.BarListTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.BarList

  @items [%{label: "Ana", value: 30}, %{label: "Ben", value: 10, display: "ten", tone: "primary"}]

  test "the widest bar is the largest value and the share is of the sum" do
    assigns = %{items: @items}

    html =
      rendered_to_string(~H|<BarList.bar_list id="b" title="Answered" items={@items} />|)

    assert attr_of(html, "#b", "data-slot") == "bar-list"
    assert attr_of(html, "#b ul", "aria-label") == "Answered"
    assert attr_of(html, "[data-slot=bar-list-fill]", "style") == "width: 100.0%"
    assert html =~ "width: 33.33%"
    assert html =~ "75%"
    assert html =~ "25%"
    assert html =~ "ten"
    assert "bg-primary" in classes(html, "li:last-child [data-slot=bar-list-fill]")
    assert "bg-chart-2" in classes(html, "li:first-child [data-slot=bar-list-fill]")
  end

  test "the track is round, the figures tabular and the list open" do
    assigns = %{items: @items}
    html = rendered_to_string(~H|<BarList.bar_list id="b" title="T" items={@items} />|)

    assert "rounded-full" in classes(html, "[data-slot=bar-list-track]")
    assert "tabular-nums" in classes(html, "[data-slot=bar-list-share]")
    refute "border" in classes(html, "#b")
  end

  test "framed draws a border, show_share false drops the share" do
    assigns = %{items: @items}

    html =
      rendered_to_string(
        ~H|<BarList.bar_list id="b" title="T" items={@items} framed show_share={false} />|
      )

    assert "border" in classes(html, "#b")
    refute html =~ "bar-list-share"
  end

  test "no items shows the empty text in English" do
    with_locale("en", fn ->
      assigns = %{}
      html = rendered_to_string(~H|<BarList.bar_list id="b" title="T" items={[]} />|)
      assert html =~ "No data"
      refute html =~ "<ul"
    end)
  end

  test "no items shows the empty text in Kiswahili" do
    with_locale("sw", fn ->
      assigns = %{}
      html = rendered_to_string(~H|<BarList.bar_list id="b" title="T" items={[]} />|)
      assert html =~ "Hakuna data"
    end)
  end
end
