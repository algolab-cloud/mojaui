defmodule MojaUIDocs.Components.EmojiPickerTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.EmojiPicker

  alias Phoenix.LiveView.JS

  defp picker(extra) do
    assigns = %{extra: Keyword.merge([id: "e"], extra)}

    rendered_to_string(~H"""
    <.emoji_picker {@extra} />
    """)
  end

  defp reactions(extra) do
    assigns = %{extra: Keyword.merge([id: "r"], extra)}

    rendered_to_string(~H"""
    <.emoji_reactions {@extra} />
    """)
  end

  defp groups(html), do: Regex.scan(~r/data-group="(\w+)"/, html, capture: :all_but_first)

  test "the groups are in the order that is asked for, after those used last" do
    assert groups(picker(groups: ~w(food flags))) == [["recent"], ["food"], ["flags"]]
    assert groups(picker(groups: ~w(food), recent: 0)) == [["food"]]
    assert groups(picker(tabs: "none")) == []
    assert groups(picker(emojis: ~w(👍 👎))) == []
  end

  test "parts that are not wanted are not there" do
    html = picker(search: false, tones: false, preview: false)
    refute html =~ "data-search"
    refute html =~ "data-tone-open"
    refute html =~ "data-preview-name"
    assert picker([]) =~ "data-preview-name"
  end

  test "it is a field of a form with a name, or with a form field" do
    html = picker(name: "mood", value: "🙂")
    assert attr_of(html, "[data-field]", "name") == "mood"
    assert attr_of(html, "[data-field]", "value") == "🙂"
    refute picker([]) =~ "data-field="

    field = Phoenix.Component.to_form(%{"mood" => "🙂"}, as: :day)[:mood]
    assigns = %{field: field}
    html = rendered_to_string(~H"<.emoji_picker field={@field} />")
    assert attr_of(html, "#day_mood", "data-value") == "🙂"
    assert attr_of(html, "[data-field]", "name") == "day[mood]"
  end

  test "without an id it says what is missing" do
    assert_raise ArgumentError, ~r/needs an `id`/, fn -> picker(id: nil) end
  end

  test "your own pictures go to the browser with the words that find them" do
    html = picker(custom: [%{id: :ship, label: "Ship it", src: "/s.svg", words: ~w(boat)}])
    assert [["recent"], ["custom"] | _] = groups(html)

    assert [%{"id" => "ship", "label" => "Ship it", "src" => "/s.svg", "words" => ["boat"]}] =
             html |> attr_of("#e", "data-custom") |> Jason.decode!()
  end

  test "the event of a button has the id of the button, and closes it" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.emoji_button id="b" on_select="react" target="#here" />
      """)

    assert [["push", push], ["dispatch", close]] =
             html |> attr_of("#b-picker", "data-on-select") |> Jason.decode!()

    assert %{"event" => "react", "value" => %{"id" => "b"}, "target" => "#here"} = push
    assert close["event"] == "moja:close"
    assert attr_of(html, "#b-trigger-button", "aria-label") == "Choose an emoji"

    html = rendered_to_string(~H|<.emoji_button id="b" into="#text" keep_open value="🌱" />|)
    assert html |> attr_of("#b-picker", "data-on-select") |> Jason.decode!() == []
    assert html =~ ~r/>\s*🌱\s*</
  end

  test "a reaction says what it is, how many, and whether it is yours" do
    html =
      reactions(
        on_toggle: "react",
        reactions: [
          %{emoji: "👍", count: 1, mine: true, names: "Amina"},
          %{emoji: "🎉", count: 2},
          %{emoji: "😢", count: 0}
        ]
      )

    assert [yours, other] = Regex.scan(~r/<button[^>]*data-slot="emoji-reaction"[^>]*>/s, html)
    assert hd(yours) =~ ~s(aria-label="👍, 1 person")
    assert hd(yours) =~ ~s(aria-pressed="true")
    assert hd(yours) =~ ~s(title="Amina")
    assert hd(other) =~ ~s(aria-label="🎉, 2 people")
    assert hd(other) =~ ~s(aria-pressed="false")
    assert html =~ "r-add"
  end

  test "the emoji goes with the event, also beside your own values" do
    html =
      reactions(
        on_toggle: JS.push("react", value: %{message: 7}),
        reactions: [%{emoji: "👍", count: 1}]
      )

    assert [["push", %{"event" => "react", "value" => %{"message" => 7, "emoji" => "👍"}}]] =
             html |> attr_of("[data-slot=emoji-reaction]", "phx-click") |> Jason.decode!()
  end

  test "without an event they only show" do
    html = reactions(reactions: [%{emoji: "👍", count: 3}])
    assert html =~ "disabled"
    refute html =~ "aria-pressed"
    refute html =~ "r-add"
  end
end
