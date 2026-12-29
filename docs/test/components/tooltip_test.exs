defmodule MojaUIDocs.Components.TooltipTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Tooltip

  defp render_tooltip(opts \\ []) do
    assigns = %{
      id: Keyword.get(opts, :id, "tip"),
      text: Keyword.get(opts, :text, "Add to library"),
      trigger: Keyword.get(opts, :trigger, "Hover"),
      tooltip: Keyword.get(opts, :tooltip, []),
      content: Keyword.get(opts, :content, [])
    }

    rendered_to_string(~H"""
    <Tooltip.tooltip id={@id} {@tooltip}>
      <Tooltip.tooltip_trigger>
        <button type="button">{@trigger}</button>
      </Tooltip.tooltip_trigger>
      <Tooltip.tooltip_content {@content}>{@text}</Tooltip.tooltip_content>
    </Tooltip.tooltip>
    """)
  end

  test "the content is hidden until UI SDK upgrades it, so it takes no room on the page" do
    assert attr_of(render_tooltip(), "ui-tooltip-content", "hidden") == ""
  end

  describe "the wrapper" do
    test "is a UI SDK root with phx-update=ignore and the element keeps the id" do
      html = render_tooltip()

      assert attr_of(html, "[data-moja-root]", "phx-update") == "ignore"
      assert attr_of(html, "[data-moja-root]", "data-moja-root") == "ignore"
      assert attr_of(html, "ui-tooltip", "id") == "tip"
      assert attr_of(html, "ui-tooltip", "data-moja-el") == ""
      assert "inline-flex" in classes(html, "[data-moja-root]")
    end

    test "its id is the tooltip's id plus a hash of the content" do
      id = attr_of(render_tooltip(), "[data-moja-root]", "id")
      assert id =~ ~r/^tip-[0-9a-z]+$/

      # The same content gives the same id, so an unrelated patch mounts nothing again.
      assert attr_of(render_tooltip(), "[data-moja-root]", "id") == id
    end

    test "a change of the text on the server changes the id, so LiveView mounts it again" do
      before = attr_of(render_tooltip(text: "Add to library"), "[data-moja-root]", "id")
      changed = attr_of(render_tooltip(text: "Remove from library"), "[data-moja-root]", "id")

      assert before != changed
      # The element's own id does not change: labels, MojaUI.JS and tests use it.
      assert attr_of(render_tooltip(text: "Remove from library"), "ui-tooltip", "id") == "tip"

      # A change of the trigger counts too.
      assert attr_of(render_tooltip(trigger: "Other"), "[data-moja-root]", "id") != before
    end

    test "the caller's class and attributes are kept, and the caller's class wins" do
      html = render_tooltip(tooltip: [class: "ms-4 inline-block", "data-testid": "t"])
      wrapper = classes(html, "[data-moja-root]")

      assert "ms-4" in wrapper
      assert "inline-block" in wrapper
      refute "inline-flex" in wrapper
      assert attr_of(html, "[data-moja-root]", "data-testid") == "t"
    end

    test "delay is 0 as shadcn's provider, and can be set" do
      assert attr_of(render_tooltip(), "ui-tooltip", "delay") == "0"
      assert attr_of(render_tooltip(tooltip: [delay: 700]), "ui-tooltip", "delay") == "700"
    end

    test "type is left to UI SDK unless given" do
      assert attr_of(render_tooltip(), "ui-tooltip", "type") == nil
      assert attr_of(render_tooltip(tooltip: [type: "label"]), "ui-tooltip", "type") == "label"

      assert attr_of(render_tooltip(tooltip: [type: "description"]), "ui-tooltip", "type") ==
               "description"
    end
  end

  describe "the trigger" do
    test "wraps the caller's own button, which stays a button" do
      html = render_tooltip()

      assert attr_of(html, "ui-tooltip-trigger > button", "type") == "button"
      assert html =~ "Hover"
    end
  end

  describe "the content" do
    test "has shadcn's bubble classes" do
      bubble = classes(render_tooltip(), "ui-tooltip-content")

      for class <-
            ~w(rounded-md bg-foreground text-background px-3 py-1.5 text-xs text-balance z-50 w-fit) do
        assert class in bubble, "the bubble has no #{class}: #{inspect(bubble)}"
      end

      refute Enum.any?(bubble, &String.starts_with?(&1, "rounded-[")), inspect(bubble)
      refute "rounded" in bubble
      refute Enum.any?(bubble, &String.starts_with?(&1, "ring-ring/"))
    end

    test "the arrow has shadcn's classes, with rounded-xs in place of rounded-[2px]" do
      html = render_tooltip()
      arrow = classes(html, "ui-tooltip-arrow")

      for class <- ~w(bg-foreground fill-foreground size-2.5 rotate-45 rounded-xs) do
        assert class in arrow, "the arrow has no #{class}: #{inspect(arrow)}"
      end

      refute Enum.any?(arrow, &String.contains?(&1, "rounded-[")), inspect(arrow)
      refute html =~ "rounded-["
    end

    test "side defaults to top and is passed on" do
      assert attr_of(render_tooltip(), "ui-tooltip-content", "side") == "top"

      for side <- ~w(top right bottom left) do
        html = render_tooltip(content: [side: side])
        assert attr_of(html, "ui-tooltip-content", "side") == side
      end
    end

    test "side_offset is 0 as shadcn's, and the gap adds the 10 px the arrow takes" do
      # Radix adds the arrow's measured height to sideOffset; UI SDK's side-offset is the whole gap.
      assert attr_of(render_tooltip(), "ui-tooltip-content", "side-offset") == "10"

      assert attr_of(
               render_tooltip(content: [side_offset: 4]),
               "ui-tooltip-content",
               "side-offset"
             ) ==
               "14"
    end

    test "the caller's class wins on the bubble" do
      html = render_tooltip(content: [class: "bg-primary max-w-xs"])
      bubble = classes(html, "ui-tooltip-content")

      assert "bg-primary" in bubble
      refute "bg-foreground" in bubble
      assert "max-w-xs" in bubble
    end

    test "carries the text the caller wrote" do
      html = render_tooltip(text: "Save your changes")
      assert html =~ "Save your changes"
    end
  end

  describe "examples read in both languages" do
    defp example(module) do
      render_component(module, id: "example", tick: 0)
    end

    test "basic, in English" do
      with_locale("en", fn ->
        html = example(MojaUI.Examples.Tooltip.Basic)

        assert html =~ "Hover here"
        assert html =~ "Add to library"
        assert attr_of(html, "ui-tooltip", "id") == "basic-tooltip"
        assert MojaUI.Examples.Tooltip.Basic.title() == "Basic tooltip"
      end)
    end

    test "basic, in Kiswahili" do
      with_locale("sw", fn ->
        html = example(MojaUI.Examples.Tooltip.Basic)

        assert html =~ "Elea hapa juu"
        assert html =~ "Ongeza kwenye maktaba"
        refute html =~ "Add to library"
        assert MojaUI.Examples.Tooltip.Basic.title() == "Kidokezo cha msingi"
      end)
    end

    test "sides has one tooltip for each side" do
      with_locale("en", fn ->
        html = example(MojaUI.Examples.Tooltip.Sides)

        for side <- ~w(top right bottom left) do
          assert attr_of(html, "#sides-#{side}", "id") == "sides-#{side}"
          assert html =~ ~s(side="#{side}")
        end
      end)

      with_locale("sw", fn ->
        html = example(MojaUI.Examples.Tooltip.Sides)

        for word <- ~w(Kushoto Juu Chini Kulia), do: assert(html =~ word)
      end)
    end

    test "icon_button names each button by its tooltip, and the label and the tooltip say the same" do
      with_locale("en", fn ->
        html = example(MojaUI.Examples.Tooltip.IconButton)

        assert attr_of(html, "#icon-button-plus", "type") == "label"
        assert attr_of(html, ~s(button[aria-label="Add item"]), "type") == "button"
        assert html =~ ~r/<ui-tooltip-content[^>]*>\s*Add item/
      end)

      with_locale("sw", fn ->
        html = example(MojaUI.Examples.Tooltip.IconButton)

        assert attr_of(html, ~s(button[aria-label="Ongeza kipengee"]), "type") == "button"
        assert html =~ ~r/<ui-tooltip-content[^>]*>\s*Ongeza kipengee/
        refute html =~ "Add item"
      end)
    end
  end

  test "the colours of a menu, another size, and no arrow" do
    assigns = %{}

    html =
      rendered_to_string(
        ~H|<Tooltip.tooltip_content variant="popover" size="lg" arrow={false}>x</Tooltip.tooltip_content>|
      )

    classes = classes(html, "ui-tooltip-content")
    assert "bg-popover" in classes and "bg-foreground" not in classes
    assert "text-sm" in classes and "text-xs" not in classes
    refute html =~ "ui-tooltip-arrow"
    # no arrow to make room for
    assert attr_of(html, "ui-tooltip-content", "side-offset") == "4"

    html =
      rendered_to_string(
        ~H|<Tooltip.tooltip_content variant="popover">x</Tooltip.tooltip_content>|
      )

    assert attr_of(html, "ui-tooltip-content", "side-offset") == "10"
    assert "bg-popover" in classes(html, "ui-tooltip-arrow")
    refute "bg-foreground" in classes(html, "ui-tooltip-arrow")
  end

  test "an unknown variant raises" do
    assigns = %{}

    assert_raise ArgumentError, ~r/variant "neon"/, fn ->
      rendered_to_string(~H|<Tooltip.tooltip_content variant="neon">x</Tooltip.tooltip_content>|)
    end
  end
end
