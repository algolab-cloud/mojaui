defmodule MojaUIDocs.Components.SidebarEndTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SidebarEnd

  defp page do
    assigns = %{items: [%{id: "home", label: "Home", icon: "mail", patch: "?p=home"}]}

    rendered_to_string(~H"""
    <SidebarEnd.sidebar_end id="app" items={@items} current="home" details_open={false}>
      <:details :let={sb}><span id={"about" <> sb.suffix}>About it</span></:details>
      x
    </SidebarEnd.sidebar_end>
    """)
  end

  test "a second sidebar at the end, with its own state and its own sheet" do
    html = page()

    assert attr_of(html, "#app-sidebar", "data-side") == "start"
    assert attr_of(html, "#app-sidebar", "data-state") == "expanded"
    assert attr_of(html, "#app-details", "data-side") == "end"
    assert attr_of(html, "#app-details", "data-state") == "collapsed"
    assert attr_of(html, "#app-details", "data-cookie") == "sidebar_end_state"
    assert attr_of(html, "#app-details", "data-shortcut") == nil
    assert attr_of(html, "#app-details", "data-mobile-id") == "app-details-mobile"
    assert html =~ ~s(id="about")
    assert html =~ ~s(id="about-mobile")
    assert attr_of(html, "[aria-controls=app-details]", "data-sidebar") == "trigger"
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page() =~ "Toggle details" end)
    with_locale("sw", fn -> assert page() =~ "Fungua au funga maelezo" end)
  end
end
