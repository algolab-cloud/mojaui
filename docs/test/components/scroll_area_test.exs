defmodule MojaUIDocs.Components.ScrollAreaTest do
  use MojaUIDocs.ComponentCase, async: true

  import MojaUI.Components.ScrollArea

  defp render_area(opts \\ []) do
    assigns = %{orientation: opts[:orientation], label: opts[:label]}

    rendered_to_string(~H"""
    <.scroll_area orientation={@orientation} label={@label} class="h-72 w-48 rounded-md border">
      tags
    </.scroll_area>
    """)
  end

  test "the region is focusable and named, and keeps the caller's size classes" do
    with_locale("en", fn ->
      html = render_area()

      assert attr_of(html, "div", "role") == "region"
      assert attr_of(html, "div", "tabindex") == "0"
      assert attr_of(html, "div", "aria-label") == "Scrollable region"
      assert attr_of(html, "div", "data-slot") == "scroll-area"

      classes = classes(html, "div")

      for class <- ~w(h-72 w-48 rounded-md border overflow-y-auto overflow-x-hidden),
          do: assert(class in classes)
    end)
  end

  test "the default name is Kiswahili in sw" do
    with_locale("sw", fn ->
      html = render_area()
      assert attr_of(html, "div", "aria-label") == "Eneo linaloweza kusogezwa"
    end)
  end

  test "a label replaces the default name" do
    html = render_area(label: "Release tags")
    assert attr_of(html, "div", "aria-label") == "Release tags"
  end

  test "each orientation scrolls its own axis" do
    vertical = classes(render_area(orientation: "vertical"), "div")
    assert "overflow-y-auto" in vertical and "overflow-x-hidden" in vertical

    horizontal = classes(render_area(orientation: "horizontal"), "div")
    assert "overflow-x-auto" in horizontal and "overflow-y-hidden" in horizontal

    both = classes(render_area(orientation: "both"), "div")
    assert "overflow-auto" in both

    assert attr_of(render_area(orientation: "horizontal"), "div", "data-orientation") ==
             "horizontal"
  end

  test "the scrollbar is the standard thin one in the theme colours" do
    classes = classes(render_area(), "div")

    assert "[scrollbar-width:thin]" in classes
    assert "[scrollbar-color:var(--border)_transparent]" in classes
  end

  test "an unknown orientation raises with the allowed values" do
    assert_raise ArgumentError, ~r/"diagonal".*orientation/s, fn ->
      render_area(orientation: "diagonal")
    end
  end

  describe "examples read in both languages" do
    defp example(module), do: render_component(module, id: "example", tick: 0)

    test "tags, in English" do
      with_locale("en", fn ->
        html = example(MojaUI.Examples.ScrollArea.Tags)
        assert html =~ "v1.2.0-beta.50"
        assert html =~ "v1.2.0-beta.1<"
        assert attr_of(html, "#scroll-tags", "aria-label") == "Release tags"
      end)
    end

    test "tags, in Kiswahili" do
      with_locale("sw", fn ->
        html = example(MojaUI.Examples.ScrollArea.Tags)
        assert attr_of(html, "#scroll-tags", "aria-label") == "Lebo za toleo"
      end)
    end

    test "images are a horizontal region of captioned tiles" do
      with_locale("en", fn ->
        html = example(MojaUI.Examples.ScrollArea.Images)
        assert attr_of(html, "#scroll-images", "data-orientation") == "horizontal"
        assert html =~ "Harbour"
      end)
    end
  end

  test "the Kiswahili body file lists the attributes" do
    sw = MojaUIDocs.SwDoc.load("scroll_area")
    assert sw

    for attr <- ~w(orientation label class rest) do
      assert MojaUIDocs.SwDoc.attr_doc(sw, :scroll_area, attr), "scroll_area.sw.md lacks #{attr}"
    end
  end

  test "the shade follows the axis and is off until it is asked for" do
    assigns = %{}
    refute rendered_to_string(~H|<.scroll_area>x</.scroll_area>|) =~ "gradient"

    for {orientation, layers} <- [{"vertical", 4}, {"horizontal", 4}, {"both", 8}] do
      assigns = %{orientation: orientation}

      html =
        rendered_to_string(
          ~H|<.scroll_area id="r" edges="shadow" orientation={@orientation}>x</.scroll_area>|
        )

      count = fn property ->
        class =
          Enum.find(classes(html, "#r"), &String.starts_with?(&1, "[background-#{property}:"))

        if property == "image",
          do: length(String.split(class, "linear-gradient(")) - 1,
          else: length(String.split(class, ","))
      end

      # every layer has its place, size and attachment
      for property <- ~w(image position size attachment), do: assert(count.(property) == layers)
    end
  end

  test "the bar can be hidden, and the region stays a stop for the keyboard" do
    assigns = %{}

    html =
      rendered_to_string(~H|<.scroll_area id="r" scrollbar="none">x</.scroll_area>|)

    assert "[scrollbar-width:none]" in classes(html, "#r")
    refute "[scrollbar-width:thin]" in classes(html, "#r")
    assert attr_of(html, "#r", "tabindex") == "0"
  end
end
