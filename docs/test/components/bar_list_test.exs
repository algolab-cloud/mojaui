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

  defp shares(html) do
    ~r/data-slot="bar-list-share"[^>]*>\s*(.*?)\s*<\/span>/s
    |> Regex.scan(html, capture: :all_but_first)
    |> List.flatten()
  end

  test "zero, negative, missing, tiny and very large values" do
    assigns = %{
      items: [
        %{label: "big", value: 1_234_567_890},
        %{label: "tiny", value: 0.5},
        %{label: "zero", value: 0},
        %{label: "minus", value: -20},
        %{label: "none", value: nil}
      ]
    }

    html = rendered_to_string(~H|<BarList.bar_list id="b" title="T" items={@items} />|)

    assert html =~ "1,234,567,890"
    assert html =~ "-20"
    assert shares(html) == ["100%", "&lt;1%", "0%", "—", "—"]

    widths = Regex.scan(~r/width: ([^%]+)%/, html, capture: :all_but_first)
    assert widths == [["100.0"], ["0.0"], ["0"], ["0"], ["0"]]
  end

  test "all zeros draw no bar and no share" do
    assigns = %{items: [%{label: "a", value: 0}, %{label: "b", value: 0}]}
    html = rendered_to_string(~H|<BarList.bar_list id="b" title="T" items={@items} />|)
    assert Regex.scan(~r/width: 0%/, html) |> length() == 2
    assert shares(html) == ["0%", "0%"]
  end
end
