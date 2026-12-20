defmodule MojaUIDocs.Components.FilterChipTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.FilterChip

  test "a chip is a rounded-md button, not a pill" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.filter_chip id="c" label="Status" value="Paid" active phx-click="open" class="mt-1" />
      """)

    assert attr_of(html, "button", "type") == "button"
    assert attr_of(html, "button", "phx-click") == "open"
    classes = classes(html, "button")
    assert "rounded-md" in classes
    refute "rounded-full" in classes
    assert "bg-accent" in classes
    assert "mt-1" in classes
    assert attr_of(html, "button", "data-active") == "true"
    assert html =~ "Paid"
  end

  test "a chip with no filter set has the quiet look" do
    assigns = %{}
    html = rendered_to_string(~H|<.filter_chip label="Date" />|)
    assert "bg-background" in classes(html, "button")
    refute "bg-accent" in classes(html, "button")
  end

  defp filters(assigns) do
    ~H"""
    <.active_filters id="af" count={3} filters={[{"Status", "Missed", "?s=m"}]} clear_path="?" />
    """
  end

  test "active filters in English" do
    with_locale("en", fn ->
      html = rendered_to_string(filters(%{}))
      assert html =~ "3 results"

      assert attr_of(html, "a[data-filter=Status]", "aria-label") ==
               "Remove filter Status: Missed"

      assert attr_of(html, "a[data-filter=Status]", "data-phx-link") == "patch"
      assert attr_of(html, "#af-clear", "href") == "?"
      assert html =~ "Clear filters"
    end)
  end

  test "active filters in Kiswahili" do
    with_locale("sw", fn ->
      html = rendered_to_string(filters(%{}))
      assert html =~ "3 matokeo"

      assert attr_of(html, "a[data-filter=Status]", "aria-label") ==
               "Ondoa kichujio Status: Missed"

      assert html =~ "Futa vichujio"
    end)
  end

  test "nothing renders with no filter and no count" do
    assigns = %{}
    assert rendered_to_string(~H|<.active_filters id="none" />|) =~ ~r/^\s*$/
  end
end
