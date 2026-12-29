defmodule MojaUIDocs.Components.EmptyTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Empty

  defp render_empty(media_variant \\ "default") do
    assigns = %{variant: media_variant}

    rendered_to_string(~H"""
    <Empty.empty id="e">
      <Empty.empty_header id="h">
        <Empty.empty_media id="m" variant={@variant}><svg id="i" /></Empty.empty_media>
        <Empty.empty_title id="t">No messages</Empty.empty_title>
        <Empty.empty_description id="d">New ones show up here.</Empty.empty_description>
      </Empty.empty_header>
      <Empty.empty_content id="c"><button>Write</button></Empty.empty_content>
    </Empty.empty>
    """)
  end

  test "every part has its slot and the shadcn classes" do
    html = render_empty()

    assert attr_of(html, "#e", "data-slot") == "empty"

    for class <- ~w(flex min-w-0 flex-1 flex-col items-center justify-center gap-6 rounded-lg
                    border-dashed p-6 text-center text-balance md:p-12) do
      assert class in classes(html, "#e"), "empty lacks #{class}"
    end

    assert attr_of(html, "#h", "data-slot") == "empty-header"
    assert "max-w-sm" in classes(html, "#h")
    assert "gap-2" in classes(html, "#h")

    assert attr_of(html, "#t", "data-slot") == "empty-title"
    assert "text-lg" in classes(html, "#t")
    assert "font-medium" in classes(html, "#t")
    assert "tracking-tight" in classes(html, "#t")

    assert attr_of(html, "#d", "data-slot") == "empty-description"
    assert "text-muted-foreground" in classes(html, "#d")
    assert "text-sm/relaxed" in classes(html, "#d")
    assert "[&>a]:underline" in classes(html, "#d")

    assert attr_of(html, "#c", "data-slot") == "empty-content"
    assert "max-w-sm" in classes(html, "#c")
    assert "gap-4" in classes(html, "#c")
    assert html =~ "Write"
  end

  test "the default media has no background, the icon variant is a size-10 muted tile" do
    html = render_empty("default")
    assert attr_of(html, "#m", "data-variant") == "default"
    assert "bg-transparent" in classes(html, "#m")
    refute "bg-muted" in classes(html, "#m")

    html = render_empty("icon")
    media = classes(html, "#m")
    assert attr_of(html, "#m", "data-variant") == "icon"
    assert "size-10" in media
    assert "rounded-lg" in media
    assert "bg-muted" in media
    assert "text-foreground" in media
    assert "[&_svg:not([class*='size-'])]:size-6" in media
    assert "mb-2" in media
  end

  test "an unknown media variant raises" do
    assigns = %{}

    assert_raise ArgumentError, ~r/"round".*variant/s, fn ->
      rendered_to_string(~H|<Empty.empty_media variant="round">x</Empty.empty_media>|)
    end
  end

  test "text passed through dgettext shows in English and in Kiswahili" do
    for {locale, title} <- [{"en", "No results found"}, {"sw", "Hakuna matokeo yaliyopatikana"}] do
      with_locale(locale, fn ->
        assigns = %{title: Gettext.dgettext(MojaUI.Host.Gettext, "examples", "No results found")}

        html =
          rendered_to_string(~H"""
          <Empty.empty_title id="t">{@title}</Empty.empty_title>
          """)

        assert html =~ title
      end)
    end
  end

  test "the caller's class wins on every part" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Empty.empty id="e" class="border p-2 rounded-xl">
        <Empty.empty_title id="t" class="text-base">x</Empty.empty_title>
      </Empty.empty>
      """)

    assert "border" in classes(html, "#e")
    assert "p-2" in classes(html, "#e")
    refute "p-6" in classes(html, "#e")
    assert "rounded-xl" in classes(html, "#e")
    refute "rounded-lg" in classes(html, "#e")
    assert "text-base" in classes(html, "#t")
    refute "text-lg" in classes(html, "#t")
  end

  test "the Kiswahili body file lists the attributes of every part" do
    sw = MojaUIDocs.SwDoc.load("empty")
    assert sw

    for {fun, attrs} <- [
          empty: ~w(class rest inner_block),
          empty_media: ~w(variant class rest inner_block),
          empty_description: ~w(class rest inner_block),
          empty_content: ~w(class rest inner_block)
        ],
        attr <- attrs do
      assert MojaUIDocs.SwDoc.attr_doc(sw, fun, attr), "empty.sw.md lacks #{fun} #{attr}"
    end
  end

  test "frame, size and movement are off until they are asked for" do
    assigns = %{}
    plain = rendered_to_string(~H|<Empty.empty id="e">x</Empty.empty>|)
    refute plain =~ "animate-enter"
    refute "border" in classes(plain, "#e")
    assert "p-6" in classes(plain, "#e")

    html =
      rendered_to_string(
        ~H|<Empty.empty id="e" variant="outline" size="sm" animate>x</Empty.empty>|
      )

    assert "border" in classes(html, "#e")
    assert "p-4" in classes(html, "#e") and "p-6" not in classes(html, "#e")
    # a wait that did not follow the switch would hold the text back with the movement off
    assert html =~ "animate-enter"

    for [wait] <- Regex.scan(~r/animation-delay:[^\]]+/, html),
        do: assert(wait =~ "var(--motion)")
  end

  test "the stack draws two tiles behind the icon, hidden from a screen reader" do
    assigns = %{}
    html = rendered_to_string(~H|<Empty.empty_media id="m" variant="stack">x</Empty.empty_media>|)
    tiles = html |> LazyHTML.from_fragment() |> LazyHTML.query("#m > [aria-hidden=true]")
    assert Enum.count(tiles) == 2
  end

  test "an unknown variant raises" do
    assigns = %{}

    assert_raise ArgumentError, ~r/variant "loud"/, fn ->
      rendered_to_string(~H|<Empty.empty variant="loud">x</Empty.empty>|)
    end
  end
end
