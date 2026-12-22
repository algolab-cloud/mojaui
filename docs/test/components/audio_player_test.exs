defmodule MojaUIDocs.Components.AudioPlayerTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.AudioPlayer

  defp player(extra \\ []) do
    assigns = %{
      opts: Keyword.merge([id: "p", src: "/a.wav", label: "Note", duration: 65], extra)
    }

    rendered_to_string(~H"<AudioPlayer.audio_player {@opts} />")
  end

  test "the player is a named group with its controls" do
    html = player()

    assert attr_of(html, "#p", "role") == "group"
    assert attr_of(html, "#p", "aria-label") == "Note"
    assert attr_of(html, "#p-audio", "src") == "/a.wav"
    assert attr_of(html, "#p-position", "max") == "65"
    assert attr_of(html, "#p-speed", "aria-label")
    assert attr_of(html, "a[download]", "href") == "/a.wav"
    assert html =~ "0:00 / 1:05"
  end

  test "compact has no speed and no download" do
    html = player(compact: true)
    assert attr_of(html, "#p-speed", "aria-label") == nil
    assert attr_of(html, "a[download]", "href") == nil
  end

  test "with no source, loading or disabled the play button is off" do
    for opts <- [[src: nil], [loading: true], [disabled: true]] do
      assert attr_of(player(opts), "button[data-audio-toggle]", "disabled") != nil, inspect(opts)
    end

    assert attr_of(player(), "button[data-audio-toggle]", "disabled") == nil
    assert attr_of(player(loading: true), "#p", "aria-busy") == "true"
  end

  test "disabled dims each control once and not the name too" do
    html = player(disabled: true)

    refute "opacity-50" in classes(html, "#p")
    assert attr_of(html, "button[data-audio-retry]", "disabled") != nil
    assert attr_of(player(), "button[data-audio-retry]", "disabled") == nil
  end

  test "a server error replaces the track and offers a retry" do
    html = player(error: "Not ready", on_retry: "again")
    assert html =~ "Not ready"
    assert attr_of(html, ~s([data-slot="audio-server-error"] button), "phx-click") == "again"
    assert "hidden" in classes(html, ~s([data-slot="audio-track"]))
  end

  test "English and Kiswahili names" do
    with_locale("en", fn -> assert player() =~ ~s(aria-label="Play Note") end)

    with_locale("sw", fn ->
      assert player() =~ ~s(aria-label="Cheza Note")
      assert player() =~ ~s(aria-label="Kasi ya Note")
    end)
  end
end
