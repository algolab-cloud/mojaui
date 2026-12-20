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
    assert attr_of(html, "form", "phx-auto-recover") == "ignore"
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

  defp custom(from, to) do
    assigns = %{from: from, to: to, options: @options}

    rendered_to_string(~H"""
    <.date_range_filter id="r" preset="custom" from={@from} to={@to} options={@options} />
    """)
  end

  test "a value that is not a date is empty and does not raise" do
    for bad <- ["abc", "2026-02-31", "", 20_260_901, :soon] do
      html = custom(bad, bad)
      assert attr_of(html, "#r-from-input", "value") == nil
      assert attr_of(html, "#r-to-input", "value") == nil
      assert html =~ "Pick a date"
    end

    html = custom("abc", "2026-09-30")
    assert attr_of(html, "#r-from-input", "value") == nil
    assert attr_of(html, "#r-to-input", "value") == "2026-09-30"
  end

  test "a range the wrong way round is put the right way round, shown and sent" do
    for {from, to} <- [{"2026-09-30", "2026-09-01"}, {~D[2026-09-30], "2026-09-01"}] do
      html = custom(from, to)
      assert attr_of(html, "#r-from-input", "value") == "2026-09-01"
      assert attr_of(html, "#r-to-input", "value") == "2026-09-30"
      assert attr_of(html, "#r-from-input", "name") == "date_range[from]"
      assert attr_of(html, "[data-moja-id=r-from]", "data-moja-max") == "2026-09-30"
      assert attr_of(html, "[data-moja-id=r-to]", "data-moja-min") == "2026-09-01"
    end
  end
end
