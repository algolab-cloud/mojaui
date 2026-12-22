defmodule MojaUIDocs.Components.SidebarFloatingTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SidebarFloating

  defp page(collapsible) do
    assigns = %{
      collapsible: collapsible,
      items: [%{id: "home", label: "Home", icon: "mail", patch: "?p=home"}]
    }

    rendered_to_string(~H"""
    <SidebarFloating.sidebar_floating id="app" items={@items} collapsible={@collapsible}>
      x
    </SidebarFloating.sidebar_floating>
    """)
  end

  test "floats, and has tooltips only when it collapses to icons" do
    html = page("offcanvas")
    assert attr_of(html, "#app-sidebar", "data-variant") == "floating"
    assert attr_of(html, "#app-sidebar", "data-collapsible-mode") == "offcanvas"
    refute html =~ "app-nav-home-tooltip"

    assert page("icon") =~ "app-nav-home-tooltip"
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page("icon") =~ ~s(aria-label="Main menu") end)
    with_locale("sw", fn -> assert page("icon") =~ ~s(aria-label="Menyu kuu") end)
  end
end
