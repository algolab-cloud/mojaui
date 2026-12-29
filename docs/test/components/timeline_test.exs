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
      refute html =~ "<style"
      assert attr_of(html, "ol#t", "aria-label") == "Timeline"
      assert attr_of(html, "li#e1", "data-day") == "2026-12-22"
      assert attr_of(html, "time", "datetime") == "2026-12-22T09:05:00"
      assert html =~ "09:05"
      assert html =~ "Today"
      assert "rounded-full" in classes(html, "[data-slot=timeline-marker]")
    end)
  end

  test "each day has a key of its own, and moja_ui.css compares every digit of it" do
    key = &attr_of(render_at(&1), "li#e1", "data-day-key")

    assert key.(~N[2026-12-22 00:00:00]) == key.(~N[2026-12-22 23:59:00])

    # One step in each digit, so days that share all the others.
    days = [~D[2026-12-22] | Enum.map(0..9, &Date.add(~D[2026-12-22], 4 ** &1))]
    assert days |> Enum.map(key) |> Enum.uniq() |> length() == 11

    css = File.read!(Path.expand("../../../priv/registry/theme/moja_ui.css", __DIR__))

    for place <- ?a..?j, digit <- 0..3 do
      token = "[data-day-key~=#{<<place>>}#{digit}]"
      # Once for the heading, once for the line.
      assert length(String.split(css, "#{token} + #{token}")) == 3, token
    end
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

  test "it moves at first show only when asked" do
    for on <- [true, false] do
      assigns = %{on: on}

      html =
        rendered_to_string(~H"""
        <MojaUI.Components.Timeline.timeline_item id="x" at={~N[2026-12-22 10:15:00]} animate={@on}>
          A
        </MojaUI.Components.Timeline.timeline_item>
        """)

      assert html =~ "animate-enter" == on
    end
  end
end
