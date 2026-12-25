defmodule MojaUIDocs.Components.AppSettingsTest do
  use MojaUIDocs.ComponentCase
  alias MojaUI.Components.AppSettings

  defp page(extra \\ %{}) do
    assigns =
      Map.merge(
        %{
          sections: [%{id: "a", label: "A", patch: "?s=a"}, %{id: "b", label: "B", patch: "?s=b"}]
        },
        extra
      )

    rendered_to_string(~H"""
    <AppSettings.app_settings
      id="s"
      sections={@sections}
      section="b"
      loading={assigns[:loading] == true}
    >
      <AppSettings.settings_group title="Alerts">
        <AppSettings.setting label="Email" for="e">a switch</AppSettings.setting>
        <AppSettings.setting label="Plan">a button</AppSettings.setting>
      </AppSettings.settings_group>
      <AppSettings.save_bar form="f" on_discard="discard" />
    </AppSettings.app_settings>
    """)
  end

  test "the sections are links, and one is the current" do
    html = page()
    assert attr_of(html, "#s-section-a", "href") == "?s=a"
    assert attr_of(html, "#s-section-a", "aria-current") == nil
    assert attr_of(html, "#s-section-b", "aria-current") == "page"
  end

  test "a name is a label only for a control" do
    html = page()
    assert attr_of(html, "label", "for") == "e"
    assert html |> LazyHTML.from_fragment() |> LazyHTML.query("label") |> Enum.count() == 1
  end

  test "the bar submits the form and can discard" do
    html = page()
    assert attr_of(html, "[data-slot=save-bar] button[type=submit]", "form") == "f"
    assert attr_of(html, "[data-slot=save-bar] button[phx-click]", "phx-click") == "discard"
  end

  test "loading holds the section back" do
    html = page(%{loading: true})
    refute html =~ "Alerts"
    assert attr_of(html, "#s-content", "aria-busy") == "true"
  end

  test "speaks English and Kiswahili" do
    with_locale("en", fn -> assert page() =~ "You have changes" end)
    with_locale("sw", fn -> assert page() =~ "Una mabadiliko" end)
  end
end
