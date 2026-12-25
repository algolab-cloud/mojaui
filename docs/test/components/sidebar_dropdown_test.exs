defmodule MojaUIDocs.Components.SidebarDropdownTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SidebarDropdown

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
    <SidebarDropdown.sidebar_dropdown
      id="app"
      items={@items}
      current={@current}
      loading={assigns[:loading] == true}
    >
      <:note>A note</:note>
      x
    </SidebarDropdown.sidebar_dropdown>
    """)
  end

  test "a section is a button that opens a menu of its pages" do
    html = page()
    assert attr_of(html, "#app-nav-a", "data-active") == "true"
    assert attr_of(html, "#app-nav-b", "data-active") != "true"
    assert html =~ ~s(href="?p=b1")
    assert attr_of(html, "#app-nav-c", "href") == "?p=c"
  end

  test "the note stands in the sidebar's footer" do
    footer = page() |> LazyHTML.from_fragment() |> LazyHTML.query("[data-slot=sidebar-footer]")
    assert LazyHTML.text(footer) =~ "A note"
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page(%{items: []}) =~ "Nothing here." end)
    with_locale("sw", fn -> assert page(%{items: []}) =~ "Hakuna kitu hapa." end)
  end
end
