defmodule MojaUIDocs.Components.SegmentedTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.Segmented

  @links [
    %{value: "all", label: "All", patch: "?v=all"},
    %{value: "m", label: "Missed", patch: "?v=m"}
  ]
  @buttons [%{value: "day", label: "Day"}, %{value: "week", label: "Week"}]

  test "tabs with patch are a nav with aria-current on the chosen link" do
    assigns = %{items: @links}

    html =
      rendered_to_string(
        ~H|<.segmented_tabs label="Calls" items={@items} value="m" class="mt-1" />|
      )

    assert attr_of(html, "nav", "aria-label") == "Calls"
    assert attr_of(html, "a[aria-current]", "data-value") == "m"
    assert attr_of(html, "a[aria-current]", "aria-current") == "page"
    assert "bg-background" in classes(html, "a[aria-current]")
    refute attr_of(html, "a[data-value=all]", "aria-current")
    assert "rounded-lg" in classes(html, "nav")
    assert "mt-1" in classes(html, "nav")
    refute html =~ ~s(role="tab")
  end

  test "tabs without patch are a group of buttons with aria-pressed and the event" do
    assigns = %{items: @buttons}

    html =
      rendered_to_string(
        ~H|<.segmented_tabs label="Period" items={@items} value="day" on_change="mode" />|
      )

    assert attr_of(html, "div[role=group]", "aria-label") == "Period"
    assert attr_of(html, "button[data-value=day]", "aria-pressed") == "true"
    assert attr_of(html, "button[data-value=week]", "aria-pressed") == "false"
    assert attr_of(html, "button[data-value=week]", "phx-click") == "mode"
    assert attr_of(html, "button[data-value=week]", "value") == "week"
  end

  test "range buttons press one and need a label" do
    assigns = %{items: @buttons}

    html = rendered_to_string(~H|<.range_buttons label="Range" items={@items} value="week" />|)
    assert attr_of(html, "button[aria-pressed=true]", "data-value") == "week"
    assert "bg-primary" in classes(html, "button[aria-pressed=true]")
    assert "rounded-md" in classes(html, "button[aria-pressed=true]")

    assert_raise ArgumentError, ~r/label/, fn ->
      rendered_to_string(~H|<.range_buttons items={@items} />|)
    end

    # An empty name is no name.
    assert_raise ArgumentError, ~r/label/, fn ->
      rendered_to_string(~H|<.range_buttons label="" items={@items} />|)
    end

    assert_raise ArgumentError, ~r/label/, fn ->
      rendered_to_string(~H|<.segmented_tabs items={@items} />|)
    end
  end

  test "the live dot says Live without text, in both languages" do
    assigns = %{}

    with_locale("en", fn ->
      html = rendered_to_string(~H|<.live_dot />|)
      assert html =~ ~s(<span class="sr-only">Live</span>)
      assert attr_of(html, "i", "aria-hidden") == "true"
      assert "motion-safe:animate-pulse" in classes(html, "i")
    end)

    with_locale("sw", fn ->
      assert rendered_to_string(~H|<.live_dot />|) =~ "Moja kwa moja"
    end)

    html = rendered_to_string(~H|<.live_dot>Online</.live_dot>|)
    refute html =~ "sr-only"
    assert html =~ "Online"
  end
end
