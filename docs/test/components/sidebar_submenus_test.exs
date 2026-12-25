defmodule MojaUIDocs.Components.SidebarSubmenusTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SidebarSubmenus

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
    <SidebarSubmenus.sidebar_submenus
      id="app"
      items={@items}
      current={@current}
      submenus={assigns[:submenus] || "collapsible"}
      search={assigns[:search]}
      on_search="search"
      loading={assigns[:loading] == true}
    >
      x
    </SidebarSubmenus.sidebar_submenus>
    """)
  end

  test "the submenu of the current page starts open, the others closed" do
    html = page()
    assert attr_of(html, "#app-sub-a", "open") == ""
    assert attr_of(html, "#app-sub-b", "open") == nil
    assert attr_of(html, "#app-nav-a1", "aria-current") == "page"
  end

  test "always open: nothing to press, every page shows" do
    html = page(%{submenus: "open"})
    refute html =~ "app-sub-a"
    assert html =~ "First" and html =~ "Second"
  end

  test "a search opens every submenu, and says when nothing fits" do
    html = page(%{search: "se"})
    refute html =~ "app-sub-b"
    assert attr_of(html, "#app-search", "phx-change") == "search"
    assert attr_of(html, "#app-search-q", "value") == "se"

    assert with_locale("en", fn -> page(%{search: "zz", items: []}) end) =~
             "No page fits &quot;zz&quot;."
  end

  test "the path has the section, which is no link, and the page" do
    crumbs = page() |> LazyHTML.from_fragment() |> LazyHTML.query("[data-slot=breadcrumb]")
    assert LazyHTML.text(crumbs) =~ ~r/Alpha.*First/s
    assert Enum.empty?(LazyHTML.query(crumbs, "a[href='#']"))
  end

  test "loading draws placeholders in place of the menu" do
    html = page(%{loading: true})
    refute html =~ "app-nav-c"
    assert html =~ ~s(data-slot="sidebar-menu-skeleton")
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page(%{search: ""}) =~ ~s(placeholder="Search") end)
    with_locale("sw", fn -> assert page(%{search: ""}) =~ ~s(placeholder="Tafuta") end)
  end
end
