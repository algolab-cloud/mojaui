defmodule MojaUIDocs.Components.SidebarDialogTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.SidebarDialog

  defp page(extra \\ %{}) do
    assigns =
      Map.merge(%{sections: [%{id: "a", label: "Alerts"}, %{id: "b", label: "Billing"}]}, extra)

    rendered_to_string(~H"""
    <SidebarDialog.sidebar_dialog
      id="s"
      title="Settings"
      sections={@sections}
      section="b"
      on_section="section"
      loading={assigns[:loading] == true}
    >
      <:footer>Save it</:footer>
      The fields
    </SidebarDialog.sidebar_dialog>
    """)
  end

  test "the sections send their id, and the current one names the content" do
    html = page()
    assert attr_of(html, "#s-section-a", "phx-click") == "section"
    assert attr_of(html, "#s-section-a", "phx-value-id") == "a"
    assert attr_of(html, "#s-section-b", "aria-current") == "true"

    assert html |> LazyHTML.from_fragment() |> LazyHTML.query("#s-heading") |> LazyHTML.text() =~
             "Billing"
  end

  test "loading holds the content back and keeps the footer" do
    html = page(%{loading: true})
    refute html =~ "The fields"
    assert html =~ "Save it"
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page(%{loading: true}) =~ "Loading" end)
    with_locale("sw", fn -> assert page(%{loading: true}) =~ "Inapakia" end)
  end
end
