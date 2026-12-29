defmodule MojaUIDocs.Components.CarouselTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Carousel

  defp render_carousel(opts \\ []) do
    assigns = %{
      carousel: Keyword.get(opts, :carousel, []),
      item: Keyword.get(opts, :item, []),
      previous: Keyword.get(opts, :previous, []),
      next: Keyword.get(opts, :next, [])
    }

    rendered_to_string(~H"""
    <Carousel.carousel id="photos" {@carousel}>
      <Carousel.carousel_content class="h-[200px]">
        <Carousel.carousel_item {@item}>One</Carousel.carousel_item>
        <Carousel.carousel_item>Two</Carousel.carousel_item>
      </Carousel.carousel_content>
      <Carousel.carousel_previous {@previous} />
      <Carousel.carousel_next {@next} />
    </Carousel.carousel>
    """)
  end

  describe "options" do
    test "value, align, loop, autoplay and per_view reach the root" do
      plain = render_carousel()
      assert "[--per-view:1]" in classes(plain, "#photos")

      for name <- ~w(data-value data-loop data-autoplay),
          do: assert(attr_of(plain, "#photos", name) == nil)

      html =
        render_carousel(
          carousel: [value: 0, align: "center", loop: true, autoplay: 5000, per_view: 3]
        )

      for {name, value} <- [
            {"data-value", "0"},
            {"data-align", "center"},
            {"data-loop", "true"},
            {"data-autoplay", "5000"}
          ],
          do: assert(attr_of(html, "#photos", name) == value, name)

      assert "[--per-view:3]" in classes(html, "#photos")
      refute "[--per-view:1]" in classes(html, "#photos")

      assert "basis-[calc(100%/var(--per-view))]" in classes(html, "[data-slot=carousel-item]")
      own = render_carousel(item: [class: "basis-1/2"])
      refute "basis-[calc(100%/var(--per-view))]" in classes(own, "[data-slot=carousel-item]")
    end

    test "the play button says what it does, in both languages" do
      assigns = %{}

      for {locale, stop, play} <- [
            {"en", "Stop the slides", "Play the slides"},
            {"sw", "Simamisha slaidi", "Endesha slaidi"}
          ] do
        with_locale(locale, fn ->
          html = rendered_to_string(~H"<Carousel.carousel_play />")
          assert html =~ stop
          assert html =~ play
        end)
      end
    end

    test "the new examples in both languages" do
      for {module, en, sw} <- [
            {MojaUI.Examples.Carousel.Start, "Back to the first", "Rudi ya kwanza"},
            {MojaUI.Examples.Carousel.Autoplay, "Stop the slides", "Simamisha slaidi"},
            {MojaUI.Examples.Carousel.Loop, "Photos in a circle", "Picha zinazozunguka"}
          ],
          {locale, text} <- [{"en", en}, {"sw", sw}] do
        with_locale(locale, fn -> assert render_component(module, id: "e") =~ text end)
      end
    end
  end

  describe "the root" do
    test "is the APG carousel region with a colocated hook and its id" do
      html = render_carousel(carousel: [label: "Photos"])

      assert attr_of(html, "[data-slot=carousel]", "id") == "photos"
      assert attr_of(html, "[data-slot=carousel]", "role") == "region"
      assert attr_of(html, "[data-slot=carousel]", "aria-roledescription") == "carousel"
      assert attr_of(html, "[data-slot=carousel]", "aria-label") == "Photos"

      assert attr_of(html, "[data-slot=carousel]", "phx-hook") ==
               "MojaUI.Components.Carousel.Carousel"

      assert "relative" in classes(html, "[data-slot=carousel]")
    end

    test "is horizontal unless told otherwise" do
      assert attr_of(render_carousel(), "[data-slot=carousel]", "data-orientation") ==
               "horizontal"

      html = render_carousel(carousel: [orientation: "vertical"])
      assert attr_of(html, "[data-slot=carousel]", "data-orientation") == "vertical"
    end

    test "keeps the caller's class (which wins), dir and attributes" do
      html =
        render_carousel(
          carousel: [class: "mx-12 [--carousel-gap:0.25rem]", dir: "rtl", "data-testid": "c"]
        )

      root = classes(html, "[data-slot=carousel]")
      assert "mx-12" in root
      assert "[--carousel-gap:0.25rem]" in root
      refute "[--carousel-gap:1rem]" in root
      assert attr_of(html, "[data-slot=carousel]", "dir") == "rtl"
      assert attr_of(html, "[data-slot=carousel]", "data-testid") == "c"
    end

    test "carries the slide label template in the page's language" do
      en = with_locale("en", fn -> render_carousel() end)
      sw = with_locale("sw", fn -> render_carousel() end)

      assert attr_of(en, "[data-slot=carousel]", "data-slide-label") == "{index} of {total}"
      assert attr_of(sw, "[data-slot=carousel]", "data-slide-label") == "{index} kati ya {total}"
    end
  end

  describe "on_change" do
    test "is a push to the event, with the target when given" do
      html = render_carousel(carousel: [on_change: "moved"])
      assert attr_of(html, "[data-slot=carousel]", "data-on-change") =~ ~s("moved")

      html = render_carousel(carousel: [on_change: "moved", target: "#panel"])
      assert attr_of(html, "[data-slot=carousel]", "data-on-change") =~ "#panel"
    end

    test "takes a %JS{} as it is" do
      assigns = %{}

      html =
        rendered_to_string(~H"""
        <Carousel.carousel
          id="photos"
          on_change={Phoenix.LiveView.JS.push("moved", value: %{from: "hook"})}
        >
          <Carousel.carousel_content>
            <Carousel.carousel_item>One</Carousel.carousel_item>
          </Carousel.carousel_content>
        </Carousel.carousel>
        """)

      assert attr_of(html, "[data-slot=carousel]", "data-on-change") =~ "moved"
      assert attr_of(html, "[data-slot=carousel]", "data-on-change") =~ "hook"
    end

    test "of another type raises" do
      assert_raise ArgumentError, ~r/on_change as an event name or a %JS\{\}/, fn ->
        render_carousel(carousel: [on_change: 3])
      end
    end

    test "there is no data-on-change when none is given" do
      assert attr_of(render_carousel(), "[data-slot=carousel]", "data-on-change") == nil
    end
  end

  describe "the slides" do
    test "are groups described as slides, with the shadcn sizes and snapping" do
      html = render_carousel()

      assert attr_of(html, "[data-slot=carousel-item]", "role") == "group"
      assert attr_of(html, "[data-slot=carousel-item]", "aria-roledescription") == "slide"

      item = classes(html, "[data-slot=carousel-item]")
      assert "min-w-0" in item
      assert "shrink-0" in item
      assert "grow-0" in item
      assert "basis-[calc(100%/var(--per-view))]" in item
      assert "snap-start" in item
    end

    test "have no label of their own on the server: the hook writes \"1 of 5\"" do
      html = render_carousel()
      assert attr_of(html, "[data-slot=carousel-item]", "aria-label") == nil
      assert attr_of(html, "[data-slot=carousel-item]", "data-labelled") == nil
    end

    test "a slide's own label is kept and marked, and the caller's class wins" do
      html = render_carousel(item: [label: "Cover", class: "basis-1/2"])

      assert attr_of(html, "[data-slot=carousel-item]", "aria-label") == "Cover"
      assert attr_of(html, "[data-slot=carousel-item]", "data-labelled") == ""

      item = classes(html, "[data-slot=carousel-item]")
      assert "basis-1/2" in item
      refute "basis-full" in item
    end

    test "the scrolling row scrolls on one axis, snaps, and is a tab stop" do
      html = render_carousel()

      assert attr_of(html, "[data-slot=carousel-content]", "tabindex") == "0"
      row = classes(html, "[data-slot=carousel-content]")

      assert "group-data-[orientation=horizontal]/carousel:snap-x" in row
      assert "group-data-[orientation=horizontal]/carousel:snap-mandatory" in row
      assert "group-data-[orientation=horizontal]/carousel:overflow-x-auto" in row
      assert "group-data-[orientation=vertical]/carousel:overflow-y-auto" in row
    end

    test "the inner row takes the caller's class" do
      html = render_carousel()
      assert "h-[200px]" in classes(html, "[data-slot=carousel-content] > div")
      assert "flex" in classes(html, "[data-slot=carousel-content] > div")
    end
  end

  describe "the buttons" do
    test "previous starts disabled, next does not, both are outline buttons from the shadcn item" do
      html = render_carousel()

      assert attr_of(html, "[data-slot=carousel-previous]", "disabled") == ""
      assert attr_of(html, "[data-slot=carousel-next]", "disabled") == nil
      assert attr_of(html, "[data-slot=carousel-previous]", "type") == "button"

      for slot <- ~w(carousel-previous carousel-next) do
        button = classes(html, "[data-slot=#{slot}]")
        assert "size-8" in button
        assert "rounded-full" in button
        assert "absolute" in button
        assert "border" in button
        assert "bg-background" in button
        refute "size-9" in button
      end
    end

    test "sit outside the slides, at the start and the end, with logical positions" do
      html = render_carousel()

      previous = classes(html, "[data-slot=carousel-previous]")
      assert "group-data-[orientation=horizontal]/carousel:-start-12" in previous
      assert "group-data-[orientation=horizontal]/carousel:top-1/2" in previous
      assert "group-data-[orientation=vertical]/carousel:-top-12" in previous
      assert "group-data-[orientation=vertical]/carousel:rotate-90" in previous

      next = classes(html, "[data-slot=carousel-next]")
      assert "group-data-[orientation=horizontal]/carousel:-end-12" in next
      assert "group-data-[orientation=vertical]/carousel:-bottom-12" in next

      refute Enum.any?(previous ++ next, &String.contains?(&1, "left-"))
      refute Enum.any?(previous ++ next, &String.contains?(&1, "right-"))
    end

    test "draw the Lucide arrows, hidden from assistive technology" do
      html = render_carousel()

      assert attr_of(html, "[data-slot=carousel-previous] svg", "aria-hidden") == "true"
      assert html =~ ~s(d="m12 19-7-7 7-7")
      assert html =~ ~s(d="m12 5 7 7-7 7")
    end

    test "are named in the page's language (en and sw)" do
      en = with_locale("en", fn -> render_carousel() end)
      sw = with_locale("sw", fn -> render_carousel() end)

      assert en =~ "Previous slide"
      assert en =~ "Next slide"
      assert sw =~ "Slaidi iliyotangulia"
      assert sw =~ "Slaidi inayofuata"
      refute sw =~ "Previous slide"
    end

    test "take a label, a class and attributes from the caller" do
      html =
        render_carousel(
          previous: [label: "Back", class: "ms-2", "data-testid": "p"],
          next: [label: "Forward"]
        )

      assert html =~ "Back"
      assert html =~ "Forward"
      assert "ms-2" in classes(html, "[data-slot=carousel-previous]")
      assert attr_of(html, "[data-slot=carousel-previous]", "data-testid") == "p"
    end
  end

  test "no class carries a focus ring other than the shared outline" do
    html = render_carousel()
    refute html =~ "ring-ring"
    refute html =~ "outline-none"
  end

  test "the hook is colocated: no global hook name" do
    source = File.read!(Path.expand("../../../priv/registry/components/carousel.ex", __DIR__))
    assert source =~ ~s(phx-hook=".Carousel")
    refute source =~ ~r/phx-hook="[A-Z]/
  end

  test "dots: one for each place, named in both languages, the first one marked" do
    assigns = %{}
    html = fn -> rendered_to_string(~H|<Carousel.carousel_dots count={3} />|) end

    dots = html.() |> LazyHTML.from_fragment() |> LazyHTML.query("button")
    assert LazyHTML.attribute(dots, "data-carousel-go") == ["0", "1", "2"]
    assert LazyHTML.attribute(dots, "aria-current") == ["true"]

    with_locale("en", fn ->
      assert attr_of(html.(), "[data-carousel-go='2']", "aria-label") == "Go to slide 3"
      assert attr_of(html.(), "[role=group]", "aria-label") == "Choose a slide"
    end)

    with_locale("sw", fn ->
      assert attr_of(html.(), "[data-carousel-go='2']", "aria-label") == "Nenda kwenye slaidi 3"
      assert attr_of(html.(), "[role=group]", "aria-label") == "Chagua slaidi"
    end)
  end

  test "a small picture goes to its slide, and its name can be changed" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<Carousel.carousel_thumbnail index={1} label="The harbour">x</Carousel.carousel_thumbnail>|
      )

    assert attr_of(html, "button", "data-carousel-go") == "1"
    assert attr_of(html, "button", "aria-label") == "The harbour"
    refute attr_of(html, "button", "aria-current")
  end

  test "an effect is off by default, and an unknown one raises" do
    assigns = %{}
    plain = rendered_to_string(~H|<Carousel.carousel id="c">x</Carousel.carousel>|)
    refute attr_of(plain, "#c", "data-effect")
    refute Enum.any?(classes(plain, "#c"), &(&1 =~ "opacity"))

    html = rendered_to_string(~H|<Carousel.carousel id="c" effect="scale">x</Carousel.carousel>|)
    assert attr_of(html, "#c", "data-effect") == "scale"
    assert Enum.any?(classes(html, "#c"), &(&1 =~ "scale-90"))

    assert_raise ArgumentError, ~r/"spin"/, fn ->
      rendered_to_string(~H|<Carousel.carousel id="c" effect="spin">x</Carousel.carousel>|)
    end
  end
end
