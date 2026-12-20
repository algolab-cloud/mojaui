defmodule MojaUIDocs.Components.BubbleTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Bubble

  test "the default bubble has the shadcn classes and data attributes" do
    assigns = %{}
    html = rendered_to_string(~H|<Bubble.bubble id="b">x</Bubble.bubble>|)
    classes = classes(html, "#b")

    assert attr_of(html, "#b", "data-slot") == "bubble"
    assert attr_of(html, "#b", "data-variant") == "default"
    assert attr_of(html, "#b", "data-align") == "start"

    for class <- ~w(group/bubble relative flex w-fit min-w-0 flex-col gap-1
                    group-data-[align=end]/message:self-end data-[align=end]:self-end
                    data-[variant=ghost]:max-w-full
                    *:data-[slot=bubble-content]:bg-primary
                    *:data-[slot=bubble-content]:text-primary-foreground) do
      assert class in classes, "bubble lacks #{class}"
    end

    assert "max-w-[80%]" in classes
  end

  test "every variant sets its own content colouring" do
    for {variant, marker} <- [
          {"default", "*:data-[slot=bubble-content]:bg-primary"},
          {"secondary", "*:data-[slot=bubble-content]:bg-secondary"},
          {"muted", "*:data-[slot=bubble-content]:bg-muted"},
          {"tinted", "*:data-[slot=bubble-content]:text-foreground"},
          {"outline", "*:data-[slot=bubble-content]:bg-background"},
          {"ghost", "*:data-[slot=bubble-content]:bg-transparent"},
          {"destructive",
           "*:data-[slot=bubble-content]:text-[color-mix(in_oklab,var(--destructive)_80%,var(--foreground))]"}
        ] do
      assigns = %{variant: variant}

      html =
        rendered_to_string(~H|<Bubble.bubble id="b" variant={@variant}>x</Bubble.bubble>|)

      assert attr_of(html, "#b", "data-variant") == variant
      assert marker in classes(html, "#b"), "#{variant} lacks #{marker}"
    end
  end

  test "align=end pins the bubble and an unknown variant raises" do
    assigns = %{}
    html = rendered_to_string(~H|<Bubble.bubble id="b" align="end">x</Bubble.bubble>|)
    assert attr_of(html, "#b", "data-align") == "end"

    assert_raise ArgumentError, ~r/"glowing".*variant/s, fn ->
      rendered_to_string(~H|<Bubble.bubble variant="glowing">x</Bubble.bubble>|)
    end
  end

  test "bubble_content renders a div, a link, or a button" do
    assigns = %{}

    html =
      rendered_to_string(~H|<Bubble.bubble_content id="c">hi</Bubble.bubble_content>|)

    assert attr_of(html, "#c", "data-slot") == "bubble-content"
    assert attr_of(html, "div#c", "data-slot") == "bubble-content"

    for class <- ~w(w-fit max-w-full min-w-0 overflow-hidden rounded-xl border
                    border-transparent px-3 py-2 text-sm leading-relaxed
                    wrap-break-word group-data-[align=end]/bubble:self-end) do
      assert class in classes(html, "#c"), "bubble_content lacks #{class}"
    end

    html =
      rendered_to_string(~H|<Bubble.bubble_content id="l" href="#doc">go</Bubble.bubble_content>|)

    assert attr_of(html, "a#l", "href") == "#doc"
    assert attr_of(html, "a#l", "data-slot") == "bubble-content"

    html =
      rendered_to_string(
        ~H|<Bubble.bubble_content id="t" type="button">go</Bubble.bubble_content>|
      )

    assert attr_of(html, "button#t", "type") == "button"
    assert attr_of(html, "button#t", "data-slot") == "bubble-content"
  end

  test "an unknown bubble_content type raises" do
    assigns = %{}

    assert_raise ArgumentError, ~r/type must be one of.*"dance"/s, fn ->
      rendered_to_string(~H|<Bubble.bubble_content type="dance">x</Bubble.bubble_content>|)
    end
  end

  test "bubble_reactions pins to a corner and drops padding for buttons" do
    assigns = %{}
    html = rendered_to_string(~H|<Bubble.bubble_reactions id="r">x</Bubble.bubble_reactions>|)
    classes = classes(html, "#r")

    assert attr_of(html, "#r", "data-slot") == "bubble-reactions"
    assert attr_of(html, "#r", "data-side") == "bottom"
    assert attr_of(html, "#r", "data-align") == "end"

    for class <- ~w(absolute z-10 flex w-fit shrink-0 items-center justify-center gap-1
                    rounded-full bg-muted px-1.5 py-0.5 text-sm ring-3 ring-card
                    has-[button]:p-0 bottom-0 translate-y-3/4 end-3) do
      assert class in classes, "bubble_reactions lacks #{class}"
    end

    assigns = %{side: "top", align: "start"}

    html =
      rendered_to_string(
        ~H|<Bubble.bubble_reactions id="r2" side={@side} align={@align}>x</Bubble.bubble_reactions>|
      )

    assert "top-0" in classes(html, "#r2")
    assert "-translate-y-3/4" in classes(html, "#r2")
    assert "start-3" in classes(html, "#r2")
  end

  test "bubble_group is a plain run container" do
    assigns = %{}
    html = rendered_to_string(~H|<Bubble.bubble_group id="g">x</Bubble.bubble_group>|)
    assert attr_of(html, "#g", "data-slot") == "bubble-group"

    for class <- ~w(flex min-w-0 flex-col gap-2) do
      assert class in classes(html, "#g"), "bubble_group lacks #{class}"
    end
  end
end
