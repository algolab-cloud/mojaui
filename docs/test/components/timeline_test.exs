defmodule MojaUIDocs.Components.TimelineTest do
  use MojaUIDocs.ComponentCase, async: true
  import MojaUI.Components.Timeline

  defp render_at(at, today \\ ~D[2026-12-22]) do
    assigns = %{at: at, today: today}

    rendered_to_string(~H"""
    <.timeline id="t">
      <.timeline_item id="e1" at={@at} today={@today} icon="phone" title="Call">Text</.timeline_item>
    </.timeline>
    """)
  end

  test "the list and the item, with no script" do
    with_locale("en", fn ->
      html = render_at(~N[2026-12-22 09:05:00])
      refute html =~ "phx-hook"
      same_day = ~s([data-slot="timeline-item"][data-day="2026-12-22"])
      assert html =~ "#{same_day}+#{same_day}>[data-slot=timeline-day]{display:none}"
      assert attr_of(html, "ol#t", "aria-label") == "Timeline"
      assert attr_of(html, "li#e1", "data-day") == "2026-12-22"
      assert attr_of(html, "time", "datetime") == "2026-12-22T09:05:00"
      assert html =~ "09:05"
      assert html =~ "Today"
      assert "rounded-full" in classes(html, "[data-slot=timeline-marker]")
    end)
  end

  test "yesterday, an older day and a date with no time" do
    with_locale("en", fn ->
      assert render_at(~U[2026-12-21 23:59:00Z]) =~ "Yesterday"
      html = render_at(~D[2026-03-04])
      assert html =~ "4 March 2026"
      refute html =~ "<time"
    end)
  end

  test "Kiswahili" do
    with_locale("sw", fn ->
      assert render_at(~D[2026-12-22]) =~ "Leo"
      assert render_at(~D[2026-03-04]) =~ "4 Machi 2026"
      assert attr_of(render_at(~D[2026-12-22]), "ol", "aria-label") == "Matukio kwa mfuatano"
    end)
  end

  test "a time that is none of the three raises" do
    assert_raise ArgumentError, ~r/at to be/, fn -> render_at("today") end
  end
end
