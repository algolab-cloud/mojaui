defmodule MojaUIDocs.Components.ButtonGroupTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.ButtonGroup
  import MojaUI.Components.ButtonGroup
  import MojaUI.Components.Button

  test "a group is a role=group with a name, and merges the radii and borders of its children" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.button_group id="g" label="Message actions" class="mt-2">
        <.button variant="outline">Archive</.button>
        <.button variant="outline">Report</.button>
      </.button_group>
      """)

    assert attr_of(html, "#g", "role") == "group"
    assert attr_of(html, "#g", "aria-label") == "Message actions"
    assert attr_of(html, "#g", "data-slot") == "button-group"
    assert attr_of(html, "#g", "data-orientation") == "horizontal"

    classes = classes(html, "#g")

    for class <- [
          "flex",
          "w-fit",
          "items-stretch",
          "mt-2",
          "[&>*:not(:first-child)]:rounded-s-none",
          "[&>*:not(:first-child)]:border-s-0",
          "[&>*:not(:last-child)]:rounded-e-none",
          "[&>*]:focus-visible:z-10",
          "[&>input]:flex-1"
        ] do
      assert class in classes, "the group lacks #{class}"
    end
  end

  test "a group without a label has no aria-label" do
    assigns = %{}
    html = rendered_to_string(~H|<.button_group><.button>x</.button></.button_group>|)
    refute attr_of(html, "[role=group]", "aria-label")
  end

  test "vertical stacks the children and merges the top and bottom edges" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.button_group id="g" orientation="vertical"><.button>x</.button></.button_group>
      """)

    assert attr_of(html, "#g", "data-orientation") == "vertical"
    classes = classes(html, "#g")
    assert "flex-col" in classes
    assert "[&>*:not(:first-child)]:rounded-t-none" in classes
    assert "[&>*:not(:first-child)]:border-t-0" in classes
    assert "[&>*:not(:last-child)]:rounded-b-none" in classes
    refute "[&>*:not(:first-child)]:rounded-s-none" in classes
  end

  test "a dropdown menu child is merged through its wrapper" do
    classes = ButtonGroup.button_group_variants() |> String.split()

    assert "[&>[data-slot=dropdown-menu]:not(:first-child)_[data-slot=dropdown-menu-trigger]_button]:rounded-s-none" in classes

    assert "[&>[data-slot=dropdown-menu]:not(:first-child)_[data-slot=dropdown-menu-trigger]_button]:border-s-0" in classes

    assert "[&>[data-slot=dropdown-menu]:not(:last-child)_[data-slot=dropdown-menu-trigger]_button]:rounded-e-none" in classes
  end

  test "a group inside a group is spaced by a gap" do
    assert "has-[>[data-slot=button-group]]:gap-2" in String.split(
             ButtonGroup.button_group_variants()
           )
  end

  test "an unknown orientation raises with the allowed values" do
    assigns = %{}

    assert_raise ArgumentError, ~r/"diagonal".*orientation/s, fn ->
      rendered_to_string(~H|<.button_group orientation="diagonal">x</.button_group>|)
    end
  end

  test "the text part is a bordered, muted box" do
    assigns = %{}
    html = rendered_to_string(~H|<.button_group_text class="px-2">https://</.button_group_text>|)

    assert attr_of(html, "div", "data-slot") == "button-group-text"
    classes = classes(html, "div")

    for class <-
          ~w(flex items-center gap-2 rounded-md border bg-muted text-sm font-medium shadow-xs px-2),
        do: assert(class in classes)

    refute "px-4" in classes
    assert html =~ "https://"
  end

  test "the separator is a vertical line by default, and horizontal on request" do
    assigns = %{}
    html = rendered_to_string(~H|<.button_group_separator />|)

    assert attr_of(html, "[role=separator]", "aria-orientation") == "vertical"
    assert attr_of(html, "[role=separator]", "data-slot") == "button-group-separator"
    classes = classes(html, "[role=separator]")
    for class <- ~w(bg-input self-stretch relative), do: assert(class in classes)
    assert "data-[orientation=vertical]:w-px" in classes

    html = rendered_to_string(~H|<.button_group_separator orientation="horizontal" />|)
    assert attr_of(html, "[role=separator]", "aria-orientation") == "horizontal"
  end

  test "no class uses a physical direction, bare rounded or the half-opacity ring" do
    classes =
      ButtonGroup.button_group_variants(orientation: "horizontal") <>
        " " <> ButtonGroup.button_group_variants(orientation: "vertical")

    refute classes =~ "ring-ring/50"
    refute classes =~ ~r/(?<![\w-])(ml|mr|pl|pr|left|right)-/
    refute classes =~ "rounded-l-"
    refute classes =~ "rounded-r-"
    refute classes =~ "border-l-"
    refute classes =~ "border-r-"
  end

  describe "examples read in both languages" do
    defp example(module), do: render_component(module, id: "example", tick: 0)

    test "basic, in English" do
      with_locale("en", fn ->
        html = example(MojaUI.Examples.ButtonGroup.Basic)
        assert attr_of(html, "#group-basic", "aria-label") == "Message actions"
        assert html =~ "Archive"
      end)
    end

    test "basic, in Kiswahili" do
      with_locale("sw", fn ->
        html = example(MojaUI.Examples.ButtonGroup.Basic)
        assert attr_of(html, "#group-basic", "aria-label") == "Vitendo vya ujumbe"
        assert html =~ "Hifadhi kumbukumbu"
        refute html =~ "Archive"
      end)
    end

    test "the vertical example names its buttons" do
      with_locale("sw", fn ->
        html = example(MojaUI.Examples.ButtonGroup.Vertical)
        assert html =~ ~s(aria-label="Kuza")
        assert html =~ ~s(aria-label="Punguza")
      end)
    end
  end

  test "the Kiswahili body file lists the attributes of every part" do
    sw = MojaUIDocs.SwDoc.load("button_group")
    assert sw

    for {fun, attrs} <- [
          button_group: ~w(orientation label class rest),
          button_group_text: ~w(class rest),
          button_group_separator: ~w(orientation class rest)
        ],
        attr <- attrs do
      assert MojaUIDocs.SwDoc.attr_doc(sw, fun, attr), "button_group.sw.md lacks #{fun} #{attr}"
    end
  end
end
