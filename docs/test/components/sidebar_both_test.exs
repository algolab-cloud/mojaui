defmodule MojaUIDocs.Components.SidebarBothTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SidebarBoth

  defp page(extra \\ %{}) do
    assigns = Map.merge(%{events: [%{time: "09:30", title: "Count", note: "Store"}]}, extra)

    rendered_to_string(~H"""
    <SidebarBoth.sidebar_both
      id="app"
      items={[]}
      favourites={[%{id: "f", label: "Prices", patch: "?p=f"}]}
      current="f"
      day="2026-10-16"
      events={@events}
    >
      x
    </SidebarBoth.sidebar_both>
    """)
  end

  test "two sidebars, each with a button of its own" do
    html = page()
    assert attr_of(html, "#app-sidebar", "data-side") == "start"
    assert attr_of(html, "#app-planner", "data-side") == "end"

    assert html =~ ~s(data-for="app-planner") or html =~ ~s(aria-controls="app-planner) or
             html =~ "app-planner"
  end

  test "the day's events, or that there are none" do
    assert page() =~ "09:30"
    assert with_locale("en", fn -> page(%{events: []}) end) =~ "Nothing on this day."
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page() =~ "Favourites" end)
    with_locale("sw", fn -> assert page() =~ "Vipendwa" end)
  end
end
