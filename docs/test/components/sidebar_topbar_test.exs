defmodule MojaUIDocs.Components.SidebarTopbarTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SidebarTopbar

  defp page(extra \\ %{}) do
    assigns =
      Map.merge(
        %{
          items: [
            %{
              id: "a",
              label: "Alpha",
              icon: "folder",
              children: [%{id: "a1", label: "First", patch: "?p=a1"}]
            },
            %{
              id: "b",
              label: "Beta",
              icon: "folder",
              children: [%{id: "b1", label: "Second", patch: "?p=b1", count: 7}]
            },
            %{id: "c", label: "Gamma", icon: "mail", patch: "?p=c"}
          ],
          current: "a1"
        },
        extra
      )

    rendered_to_string(~H"""
    <SidebarTopbar.sidebar_topbar
      id="app"
      items={@items}
      current={@current}
      brand="Shop"
      secondary={[%{id: "h", label: "Help", patch: "?p=h"}]}
      search=""
      on_search="search"
    >
      x
    </SidebarTopbar.sidebar_topbar>
    """)
  end

  test "one bar holds the button, the brand, the path and the search" do
    bar = page() |> LazyHTML.from_fragment() |> LazyHTML.query("[data-slot=topbar]")
    assert LazyHTML.text(bar) =~ "Shop"
    assert LazyHTML.text(bar) =~ "First"
    refute Enum.empty?(LazyHTML.query(bar, "#app-search"))
    refute Enum.empty?(LazyHTML.query(bar, "[data-sidebar=trigger]"))
  end

  test "the sidebar has the menu and the links at the bottom" do
    html = page()
    assert attr_of(html, "#app-nav-c", "href") == "?p=c"
    assert attr_of(html, "#app-nav-h", "href") == "?p=h"
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page() =~ "Main menu" end)
    with_locale("sw", fn -> assert page() =~ "Menyu kuu" end)
  end
end
