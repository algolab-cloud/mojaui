defmodule MojaUIDocs.Components.SidebarIconsTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SidebarIcons

  defp page do
    assigns = %{items: [%{id: "home", label: "Home", icon: "mail", patch: "?p=home"}]}

    rendered_to_string(~H"""
    <SidebarIcons.sidebar_icons id="app" items={@items} current="home" open={false}>
      x
    </SidebarIcons.sidebar_icons>
    """)
  end

  test "collapses to a rail, with a tooltip on every item" do
    html = page()

    assert attr_of(html, "#app-sidebar", "data-collapsible") == "icon"
    assert attr_of(html, "#app-sidebar", "data-state") == "collapsed"
    assert html =~ ~s(id="app-nav-home-tooltip")
    assert html =~ ~s(id="app-nav-home-mobile-tooltip")
    assert html =~ ~s(data-slot="sidebar-rail")
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page() =~ ~s(aria-label="Main menu") end)
    with_locale("sw", fn -> assert page() =~ ~s(aria-label="Menyu kuu") end)
  end
end
