defmodule MojaUIDocs.Components.SidebarRaisedTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SidebarRaised

  defp page(extra \\ %{}) do
    assigns =
      Map.merge(
        %{
          groups: [%{id: "w", label: "Work", items: [%{id: "o", label: "Orders", patch: "?p=o"}]}],
          secondary: [%{id: "help", label: "Help", patch: "?p=help"}]
        },
        extra
      )

    rendered_to_string(~H"""
    <SidebarRaised.sidebar_raised
      id="app"
      groups={@groups}
      secondary={@secondary}
      current="help"
      loading={assigns[:loading] == true}
    >
      x
    </SidebarRaised.sidebar_raised>
    """)
  end

  test "the page lies on the sidebar's ground, and the small links count as pages" do
    html = page()
    assert attr_of(html, "#app-sidebar", "data-variant") == "inset"
    assert attr_of(html, "#app-nav-help", "aria-current") == "page"
    assert html =~ "Work"
  end

  test "loading keeps the small links" do
    html = page(%{loading: true})
    refute html =~ "app-nav-o"
    assert html =~ "app-nav-help"
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page() =~ "Main menu" end)
    with_locale("sw", fn -> assert page() =~ "Menyu kuu" end)
  end
end
