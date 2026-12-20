defmodule MojaUIDocs.Components.DateRangeFilterTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.DateRangeFilter

  @options [{"Last month", "last_month"}, {"Custom", "custom"}]

  defp filter(assigns) do
    ~H"""
    <.date_range_filter
      id="r"
      preset={@preset}
      from={~D[2026-09-01]}
      to={~D[2026-09-30]}
      options={@options}
      summary="September"
      on_change="range"
    />
    """
  end

  test "a preset shows the select and the summary, with no pickers" do
    html = rendered_to_string(filter(%{preset: "last_month", options: @options}))
    assert attr_of(html, "form", "phx-change") == "range"
    assert attr_of(html, "form", "phx-submit") == "range"
    assert html =~ ~s(id="r-preset")
    assert html =~ "September"
    refute html =~ ~s(id="r-from")
  end

  test "custom shows both pickers, bounded by each other" do
    html = rendered_to_string(filter(%{preset: "custom", options: @options}))
    assert html =~ ~s(id="r-from")
    assert html =~ ~s(id="r-to")
    assert html =~ ~s(date_range[from])
    assert html =~ "2026-09-30"
  end

  test "the select is named in English and Kiswahili" do
    with_locale("en", fn ->
      assert rendered_to_string(filter(%{preset: "custom", options: @options})) =~ "Date range"
    end)

    with_locale("sw", fn ->
      html = rendered_to_string(filter(%{preset: "custom", options: @options}))
      assert html =~ "Kipindi cha tarehe"
      assert html =~ "hadi"
    end)
  end
end
