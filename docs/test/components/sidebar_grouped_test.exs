defmodule MojaUIDocs.Components.SidebarGroupedTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SidebarGrouped

  @groups [
    %{id: "a", label: "Work", items: [%{id: "one", label: "One", patch: "?p=1", count: 2}]},
    %{
      id: "b",
      label: "Talk",
      open: false,
      items: [
        %{id: "two", label: "Two", patch: "?p=2", count: 3},
        %{id: "three", label: "Three", patch: "?p=3", count: 4}
      ]
    }
  ]

  defp page(current, event \\ nil) do
    assigns = %{groups: @groups, current: current, event: event}

    rendered_to_string(~H"""
    <SidebarGrouped.sidebar_grouped
      id="app"
      groups={@groups}
      current={@current}
      on_group_open_change={@event}
    >
      x
    </SidebarGrouped.sidebar_grouped>
    """)
  end

  test "a closed group shows the sum of its counts" do
    html = page("one")
    assert attr_of(html, "#app-group-a", "open") == ""
    assert attr_of(html, "#app-group-b", "open") == nil
    assert html =~ ~r/#?data-slot="group-count"[^>]*>\s*7\s*</
    assert attr_of(html, "#app-nav-three-mobile", "href") == "?p=3"
  end

  test "the group of the current page starts open, unless the server owns it" do
    html = page("two")
    assert attr_of(html, "#app-group-b", "open") == ""
    assert html =~ ~r/data-slot="breadcrumb-page"[^>]*>\s*Two\s*</

    assert attr_of(page("two", "group"), "#app-group-b", "open") == nil
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page("one") =~ ~s(aria-label="Main menu") end)
    with_locale("sw", fn -> assert page("one") =~ ~s(aria-label="Menyu kuu") end)
  end
end
