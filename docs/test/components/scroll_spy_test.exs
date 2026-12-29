defmodule MojaUIDocs.Components.ScrollSpyTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.ScrollSpy

  defp spy(attrs) do
    attrs = Keyword.merge([id: "s", items: [{"Rent", "rent"}, {"Guests", "guests"}]], attrs)
    render_component(&ScrollSpy.scroll_spy/1, attrs)
  end

  test "plain links, with the first one marked" do
    html = spy([])
    assert attr_of(html, "[data-spy=rent]", "href") == "#rent"
    assert attr_of(html, "[data-spy=rent]", "aria-current") == "location"
    assert attr_of(html, "[data-spy=guests]", "aria-current") == nil
    assert attr_of(spy(value: "guests"), "[data-spy=guests]", "aria-current") == "location"
    assert spy(items: []) =~ "<nav"
  end

  test "levels are set in" do
    items = [
      %{label: "A", id: "a"},
      %{label: "B", id: :b, level: 2},
      %{label: "C", id: "c", level: 3}
    ]

    html = spy(items: items)
    assert "px-3" in classes(html, "[data-spy=a]")
    assert "ps-6" in classes(html, "[data-spy=b]")
    assert "ps-9" in classes(html, "[data-spy=c]")
  end

  test "the hook gets the box, the line and the event" do
    html = spy(root: "#text", offset: 20, smooth: false, on_change: "seen", target: "#x")
    assert attr_of(html, "#s", "data-root") == "#text"
    assert attr_of(html, "#s", "data-offset") == "20"
    assert attr_of(html, "#s", "data-smooth") == nil
    assert attr_of(spy([]), "#s", "data-smooth") == ""

    assert html |> attr_of("#s", "data-on-change") |> JSON.decode!() ==
             [["push", %{"event" => "seen", "target" => "#x"}]]
  end

  test "every mark, both ways" do
    for variant <- ~w(line fill soft), way <- ~w(vertical horizontal) do
      html = spy(variant: variant, orientation: way)
      assert "absolute" in classes(html, "[data-spy-mark]")
      assert attr_of(html, "#s", "data-orientation") == way
    end

    assert "bg-accent" in classes(spy(variant: "soft"), "[data-spy-mark]")
    assert "text-xs" in classes(spy(size: "sm"), "[data-spy=rent]")
    assert "mt-2" in classes(spy(class: "mt-2"), "#s")
  end

  test "a title names it; without one it has a name in both languages" do
    html = spy(title: "Rules")
    assert attr_of(html, "#s", "aria-labelledby") == "s-title"
    assert attr_of(html, "#s", "aria-label") == nil
    assert attr_of(spy(label: "Rules"), "#s", "aria-label") == "Rules"
    with_locale("en", fn -> assert attr_of(spy([]), "#s", "aria-label") == "On this page" end)

    with_locale("sw", fn ->
      assert attr_of(spy([]), "#s", "aria-label") == "Kwenye ukurasa huu"
    end)
  end
end
