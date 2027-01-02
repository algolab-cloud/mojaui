defmodule MojaUIDocs.Components.IconTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Icon

  # The 32 names the card lists, plus circle-x (sonner), command, inbox, bell
  # and mail (M2-04), slash (breadcrumb), bold, italic, underline (M2-05),
  # circle-question-mark (M3-06), the eleven sidebar icons (M3-09) and
  # calculator, smile and user (M3-04), the eight of the media components, the
  # eighteen of the larger blocks and the twelve of the AI patterns (two of them
  # the same), written out here so this list and the
  # module's own list can disagree and fail.
  @builtin ~w(
    check chevron-down chevron-up chevron-left chevron-right chevrons-up-down
    chevrons-left chevrons-right x circle dot minus plus search loader-circle
    ellipsis calendar arrow-left arrow-right arrow-up arrow-down arrow-up-down
    info circle-alert triangle-alert circle-check panel-left eye eye-off copy
    grip-vertical external-link circle-x command inbox bell mail slash
    bold italic underline circle-question-mark
    layout-dashboard phone list-checks contact route users bot
    calculator credit-card scroll-text settings log-out
    smile user star
    strikethrough code highlighter link unlink list list-ordered list-todo quote undo-2 redo-2 table text-align-start text-align-center text-align-end heading-1 heading-2 heading-3 pilcrow square-code
    file-text file-spreadsheet image file-audio play pause download rotate-ccw rotate-ccw-square
    flip-horizontal-2 crop upload
    clock hand leaf utensils plane trophy lightbulb hash flag smile-plus
    house folder file send archive trash-2 columns-3 key-round lock
    palette globe life-buoy chart-column package reply sparkles building-2
    shopping-cart terminal file-code square circle-dashed
    thumbs-up thumbs-down pencil paperclip layers flask-conical text-wrap
  )

  @notices Path.expand("../../../THIRD_PARTY_NOTICES.md", __DIR__)

  defp render_icon(name, extra \\ []) do
    assigns = %{name: name, extra: extra}

    rendered_to_string(~H"""
    <Icon.icon name={@name} {@extra} />
    """)
  end

  test "the list has 128 distinct names" do
    assert length(@builtin) == 128
    assert @builtin == Enum.uniq(@builtin)
  end

  test "a built-in name renders an inline svg, hidden from assistive technology" do
    html = render_icon("check")

    assert attr_of(html, "svg", "aria-hidden") == "true"
    assert attr_of(html, "svg", "xmlns") == "http://www.w3.org/2000/svg"
    assert attr_of(html, "svg", "viewBox") == "0 0 24 24"
    assert attr_of(html, "svg", "fill") == "none"
    assert attr_of(html, "svg", "stroke") == "currentColor"
    assert attr_of(html, "svg", "stroke-width") == "2"
    assert attr_of(html, "svg", "stroke-linecap") == "round"
    assert attr_of(html, "svg", "stroke-linejoin") == "round"
    assert classes(html, "svg") == ["size-4", "shrink-0"]
    assert html =~ ~s(d="M20 6 9 17l-5-5")
    refute html =~ "<span"
  end

  test "every built-in name renders its own svg, with and without the lucide- prefix" do
    for name <- @builtin do
      html = render_icon(name)

      assert classes(html, "svg") == ["size-4", "shrink-0"], "#{name} did not render an svg"
      assert html =~ ~r/<(path|circle|rect|line)\b/, "#{name} has no shape"
      assert render_icon("lucide-" <> name) == html, "lucide-#{name} differs from #{name}"
    end

    # No two icons share a drawing.
    drawings = Enum.map(@builtin, &render_icon/1)
    assert drawings == Enum.uniq(drawings)
  end

  test "the drawings are Lucide's, spot-checked on four icons" do
    assert render_icon("chevron-down") =~ ~s(d="m6 9 6 6 6-6")
    assert render_icon("x") =~ ~s(d="M18 6 6 18")
    assert render_icon("x") =~ ~s(d="m6 6 12 12")
    assert render_icon("plus") =~ ~s(d="M5 12h14")
    assert render_icon("dot") =~ ~r/<circle[^>]* cx="12" cy="12" r="1"/
  end

  test "lucide-check equals check" do
    assert render_icon("lucide-check") == render_icon("check")
  end

  test "a host icon class renders an empty span carrying that class" do
    html = render_icon("hero-x-mark")

    assert classes(html, "span") == ["hero-x-mark", "size-4", "shrink-0"]
    assert attr_of(html, "span", "aria-hidden") == "true"
    refute html =~ "<svg"
  end

  test "a lucide- name that is not built in is a host class too" do
    html = render_icon("lucide-no-such-icon")

    assert classes(html, "span") == ["lucide-no-such-icon", "size-4", "shrink-0"]
    refute html =~ "<svg"
  end

  test "the caller's size replaces the default size, on the svg and on the span" do
    svg = render_icon("check", class: "size-6 text-primary")
    assert classes(svg, "svg") == ["shrink-0", "size-6", "text-primary"]

    span = render_icon("hero-x-mark", class: "size-6")
    assert classes(span, "span") == ["hero-x-mark", "shrink-0", "size-6"]
  end

  test "rest attributes are spread, and a caller can expose an icon" do
    html = render_icon("search", "data-role": "probe", "aria-hidden": "false", role: "img")

    assert attr_of(html, "svg", "data-role") == "probe"
    assert attr_of(html, "svg", "role") == "img"
    assert attr_of(html, "svg", "aria-hidden") == "false"
    # One aria-hidden, not two.
    assert length(Regex.scan(~r/aria-hidden=/, html)) == 1
  end

  test "the pinned Lucide version is the one THIRD_PARTY_NOTICES.md names" do
    version = Icon.lucide_version()

    assert version =~ ~r/^\d+\.\d+\.\d+$/
    assert File.read!(@notices) =~ "lucide-static` #{version}"
  end

  describe "the basic example" do
    alias MojaUI.Examples.Icon.Basic

    test "its title and text are English by default and Kiswahili on request" do
      with_locale("en", fn ->
        assert Basic.title() == "Built-in icons"
        assert render_component(Basic, id: "example") =~ "Default size"
      end)

      with_locale("sw", fn ->
        assert Basic.title() == "Aikoni zilizojengwa ndani"
        html = render_component(Basic, id: "example")
        assert html =~ "Ukubwa wa kawaida"
        refute html =~ "Default size"
      end)
    end

    test "it draws svg icons and no text of its own outside the translations" do
      html = with_locale("en", fn -> render_component(Basic, id: "example") end)

      assert length(Regex.scan(~r/<svg\b/, html)) >= 8
      assert html =~ "motion-safe:animate-spin"
    end
  end
end
