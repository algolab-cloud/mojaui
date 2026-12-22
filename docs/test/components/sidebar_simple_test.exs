defmodule MojaUIDocs.Components.SidebarSimpleTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SidebarSimple

  @items [
    %{id: "home", label: "Home", icon: "layout-dashboard", patch: "?p=home"},
    %{id: "mail", label: "Mail", icon: "mail", navigate: "/mail", count: 4}
  ]

  defp page(extra \\ %{}) do
    assigns = Map.merge(%{items: @items, user: %{name: "Ada Byron", email: "a@b.c"}}, extra)

    rendered_to_string(~H"""
    <SidebarSimple.sidebar_simple id="app" items={@items} current="mail" user={@user} brand="Desk">
      <:actions>Act</:actions>
      <:account_menu>Out</:account_menu>
      Page text
    </SidebarSimple.sidebar_simple>
    """)
  end

  test "frames the page with the sidebar, the path and the account button" do
    html = page()

    assert attr_of(html, "#app-sidebar", "data-collapsible-mode") == "offcanvas"
    assert attr_of(html, "#app-nav-mail", "aria-current") == "page"
    assert attr_of(html, "#app-nav-mail-mobile", "href") == "/mail"
    assert attr_of(html, "#app-nav-home", "aria-current") == nil
    # the default path is the current item's name
    assert html =~ ~r/data-slot="breadcrumb-page"[^>]*>\s*Mail\s*</
    assert html =~ ~r/data-slot="avatar-fallback"[^>]*>\s*AB\s*</
    assert html =~ "Page text"
    assert html =~ "Act"
  end

  test "without a person or a current item there is no account button and no path" do
    assigns = %{items: @items}

    html =
      rendered_to_string(~H"""
      <SidebarSimple.sidebar_simple id="app" items={@items}>x</SidebarSimple.sidebar_simple>
      """)

    refute html =~ "app-account"
    refute html =~ ~s(data-slot="breadcrumb")
    refute html =~ ~s(data-slot="sidebar-brand")
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page() =~ ~s(aria-label="Main menu") end)
    with_locale("sw", fn -> assert page() =~ ~s(aria-label="Menyu kuu") end)
  end
end
