defmodule MojaUIDocs.Components.MarkerTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Marker

  test "the default marker has the shadcn classes and data attributes" do
    assigns = %{}
    html = rendered_to_string(~H|<Marker.marker id="m">x</Marker.marker>|)
    classes = classes(html, "#m")

    assert attr_of(html, "#m", "data-slot") == "marker"
    assert attr_of(html, "#m", "data-variant") == "default"

    for class <- ~w(group/marker relative flex min-h-4 w-full items-center gap-2
                    text-start text-sm text-muted-foreground
                    [a]:underline [a]:underline-offset-3 [a]:hover:text-foreground) do
      assert class in classes, "marker lacks #{class}"
    end

    assert "[&_svg:not([class*='size-'])]:size-4" in classes
  end

  test "separator draws hairlines with logical margins, border draws a bottom line" do
    assigns = %{}
    html = rendered_to_string(~H|<Marker.marker id="s" variant="separator">x</Marker.marker>|)
    classes = classes(html, "#s")

    for class <- ~w(before:me-1 before:h-px before:min-w-0 before:flex-1 before:bg-border
                    after:ms-1 after:h-px after:min-w-0 after:flex-1 after:bg-border) do
      assert class in classes, "separator marker lacks #{class}"
    end

    html = rendered_to_string(~H|<Marker.marker id="b" variant="border">x</Marker.marker>|)
    assert "border-b" in classes(html, "#b")
    assert "pb-2" in classes(html, "#b")

    assert_raise ArgumentError, ~r/fancy/, fn ->
      rendered_to_string(~H|<Marker.marker variant="fancy">x</Marker.marker>|)
    end
  end

  test "navigate, patch and href render a link; type renders a button" do
    assigns = %{}

    html = rendered_to_string(~H|<Marker.marker id="l" href="#all">all</Marker.marker>|)
    assert attr_of(html, "a#l", "href") == "#all"
    assert attr_of(html, "a#l", "data-slot") == "marker"
    assert attr_of(html, "a#l", "data-variant") == "default"

    html = rendered_to_string(~H|<Marker.marker id="n" navigate="/all">all</Marker.marker>|)
    assert attr_of(html, "a#n", "data-phx-link") == "redirect"

    html = rendered_to_string(~H|<Marker.marker id="t" type="button">go</Marker.marker>|)
    assert attr_of(html, "button#t", "type") == "button"
    assert attr_of(html, "button#t", "data-slot") == "marker"

    assert_raise ArgumentError, ~r/type must be one of.*"dance"/s, fn ->
      rendered_to_string(~H|<Marker.marker type="dance">x</Marker.marker>|)
    end
  end

  test "marker_icon is decorative and sizes svgs" do
    assigns = %{}
    html = rendered_to_string(~H|<Marker.marker_icon id="i">x</Marker.marker_icon>|)
    assert attr_of(html, "#i", "data-slot") == "marker-icon"
    assert attr_of(html, "#i", "aria-hidden") == "true"
    assert "size-4" in classes(html, "#i")
    assert "shrink-0" in classes(html, "#i")
  end

  test "marker_content centres inside a separator variant" do
    assigns = %{}
    html = rendered_to_string(~H|<Marker.marker_content id="c">x</Marker.marker_content>|)
    assert attr_of(html, "#c", "data-slot") == "marker-content"

    for class <- ~w(min-w-0 wrap-break-word
                    group-data-[variant=separator]/marker:flex-none
                    group-data-[variant=separator]/marker:text-center) do
      assert class in classes(html, "#c"), "marker_content lacks #{class}"
    end
  end

  describe "shimmer" do
    test "moves over the text, and is off with reduced motion" do
      assigns = %{}

      html =
        rendered_to_string(~H|<Marker.marker_content id="c" shimmer>x</Marker.marker_content>|)

      for class <- ~w(animate-shimmer bg-clip-text text-transparent motion-reduce:animate-none
                      motion-reduce:bg-none motion-reduce:text-muted-foreground
                      rtl:[animation-direction:reverse]) do
        assert class in classes(html, "#c"), "shimmer lacks #{class}"
      end

      html = rendered_to_string(~H|<Marker.marker_content id="c">x</Marker.marker_content>|)
      refute "animate-shimmer" in classes(html, "#c")
      refute "text-transparent" in classes(html, "#c")
    end

    test "the theme file brings the keyframes" do
      css = File.read!(Path.expand("../../../priv/registry/theme/moja_ui.css", __DIR__))
      assert css =~ "--animate-shimmer: moja-shimmer"
      assert css =~ "@keyframes moja-shimmer"
    end

    test "the example says what happens, in English and Kiswahili" do
      render = fn -> render_component(MojaUI.Examples.Marker.Shimmer, id: "example") end
      assert with_locale("en", render) =~ "Reading 12 invoices…"
      assert with_locale("sw", render) =~ "Inasoma ankara 12…"
    end
  end
end
