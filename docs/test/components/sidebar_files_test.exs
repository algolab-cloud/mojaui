defmodule MojaUIDocs.Components.SidebarFilesTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SidebarFiles

  defp page(extra \\ %{}) do
    assigns =
      Map.merge(
        %{
          files: [
            %{
              value: "lib",
              label: "lib",
              children: [%{value: "lib/a.ex", label: "a.ex", patch: "?f=a"}]
            },
            %{
              value: "test",
              label: "test",
              children: [%{value: "test/a.exs", label: "a.exs", patch: "?f=t"}]
            }
          ],
          changes: [%{value: "lib/a.ex", label: "a.ex", state: "modified", patch: "?f=a"}]
        },
        extra
      )

    rendered_to_string(~H"""
    <SidebarFiles.sidebar_files
      id="app"
      files={@files}
      current="lib/a.ex"
      changes={@changes}
      loading={assigns[:loading] == true}
    >
      x
    </SidebarFiles.sidebar_files>
    """)
  end

  test "the path to the file is the page's path" do
    crumbs = page() |> LazyHTML.from_fragment() |> LazyHTML.query("[data-slot=breadcrumb]")
    assert LazyHTML.text(crumbs) =~ ~r/lib.*a\.ex/s
  end

  test "loading draws placeholders in place of the files" do
    html = page(%{loading: true})
    refute html =~ "app-files"
    assert html =~ ~s(data-slot="sidebar-menu-skeleton")
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page() =~ "Modified" end)
    with_locale("sw", fn -> assert page() =~ "Imebadilishwa" end)
  end
end
