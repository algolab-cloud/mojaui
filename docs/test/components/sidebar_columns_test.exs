defmodule MojaUIDocs.Components.SidebarColumnsTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SidebarColumns

  defp page(extra \\ %{}) do
    assigns =
      Map.merge(
        %{
          sections: [
            %{id: "in", label: "Incoming", icon: "inbox"},
            %{id: "out", label: "Outgoing", icon: "mail"}
          ],
          entries: [%{title: "First", sub: "About", unread: true, current: true, patch: "?m=1"}],
          search: "ab",
          unread: true
        },
        extra
      )

    rendered_to_string(~H"""
    <SidebarColumns.sidebar_columns
      id="app"
      sections={@sections}
      section="in"
      on_section="section"
      entries={@entries}
      search={@search}
      unread={@unread}
    >
      x
    </SidebarColumns.sidebar_columns>
    """)
  end

  test "the sections, then the list of the chosen one, twice over" do
    html = page()

    assert attr_of(html, "#app-sidebar", "data-collapsible-mode") == "icon"
    assert attr_of(html, "#app-section-in", "aria-current") == "true"
    assert attr_of(html, "#app-section-out", "aria-current") == nil
    # on the rail a section also opens the sidebar; in the sheet it only chooses
    assert attr_of(html, "#app-section-out", "phx-click") =~ "moja:open"
    refute attr_of(html, "#app-section-out-mobile", "phx-click") =~ "moja:open"
    assert attr_of(html, "#app-q", "value") == "ab"
    assert attr_of(html, "#app-unread-mobile", "checked") == ""
    assert html =~ "First"
    assert html =~ ~r/data-slot="breadcrumb-page"[^>]*>\s*Incoming\s*</
  end

  test "without a search or a switch, and with an empty list" do
    html = page(%{search: nil, unread: nil, entries: []})

    refute html =~ "app-search"
    refute html =~ "app-unread"
    assert html =~ "Nothing yet"
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page() =~ "Unread only" end)
    with_locale("sw", fn -> assert page() =~ "Zisizosomwa tu" end)
  end
end
