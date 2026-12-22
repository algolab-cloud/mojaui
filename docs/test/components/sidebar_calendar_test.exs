defmodule MojaUIDocs.Components.SidebarCalendarTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SidebarCalendar

  @groups [%{id: "g", label: "Lists", items: [%{id: "a", label: "One", checked: true}]}]

  defp page do
    assigns = %{groups: @groups}

    rendered_to_string(~H"""
    <SidebarCalendar.sidebar_calendar id="app" value={~D[2026-10-16]} groups={@groups}>
      x
    </SidebarCalendar.sidebar_calendar>
    """)
  end

  test "a calendar and lists in the sidebar, the day in the header" do
    html = page()

    assert html =~ ~s(id="app-calendar-calendar")
    assert html =~ ~s(id="app-calendar-mobile-calendar")
    assert attr_of(html, "[data-moja-value=\"2026-10-16\"]", "data-moja-value") == "2026-10-16"
    assert attr_of(html, "#app-g-a", "checked") == ""
    assert attr_of(html, "#app-g-a-mobile", "phx-value-group") == "g"
    assert html =~ ~r/data-slot="breadcrumb-page"[^>]*>\s*16 October 2026\s*</
    refute html =~ "<nav aria-label=\"Main menu\""
  end

  test "a panel takes the place of the calendar and the lists" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <SidebarCalendar.sidebar_calendar id="app">
        <:panel :let={sb}><span id={"tree" <> sb.suffix}>Files</span></:panel>
        x
      </SidebarCalendar.sidebar_calendar>
      """)

    assert html =~ ~s(id="tree-mobile")
    refute html =~ "app-calendar"
  end

  test "names the day in English and Kiswahili" do
    with_locale("en", fn -> assert page() =~ "16 October 2026" end)
    with_locale("sw", fn -> assert page() =~ "16 Oktoba 2026" end)
  end
end
