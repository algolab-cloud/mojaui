defmodule MojaUIDocs.Components.AspectRatioTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.AspectRatio

  test "the ratio is the CSS aspect-ratio of a block as wide as its parent" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <AspectRatio.aspect_ratio id="r" ratio="16/9"><span>x</span></AspectRatio.aspect_ratio>
      """)

    assert attr_of(html, "#r", "style") == "aspect-ratio: 16/9"
    assert attr_of(html, "#r", "data-slot") == "aspect-ratio"
    assert "w-full" in classes(html, "#r")
    assert "relative" in classes(html, "#r")
    assert html =~ ~r/<span[^>]*>x<\/span>/
  end

  test "16/9 is the default" do
    assigns = %{}
    html = rendered_to_string(~H|<AspectRatio.aspect_ratio id="r">x</AspectRatio.aspect_ratio>|)
    assert attr_of(html, "#r", "style") == "aspect-ratio: 16/9"
  end

  test "a width and height, or one number, as a string or a number" do
    for {ratio, css} <- [
          {"1/1", "1/1"},
          {"4 / 3", "4 / 3"},
          {"1.5", "1.5"},
          {"2.35/1", "2.35/1"},
          {1.5, "1.5"},
          {2, "2"}
        ] do
      assigns = %{ratio: ratio}

      html =
        rendered_to_string(
          ~H|<AspectRatio.aspect_ratio id="r" ratio={@ratio}>x</AspectRatio.aspect_ratio>|
        )

      assert attr_of(html, "#r", "style") == "aspect-ratio: #{css}"
    end
  end

  test "anything that is not a ratio raises, so nothing reaches the style attribute" do
    for ratio <- ["", "wide", "16:9", "16/0", "0", "1; background: red", "16/9/2", "-1", 0, -2] do
      assigns = %{ratio: ratio}

      assert_raise ArgumentError, ~r/is not a ratio/, fn ->
        rendered_to_string(
          ~H|<AspectRatio.aspect_ratio ratio={@ratio}>x</AspectRatio.aspect_ratio>|
        )
      end
    end
  end

  test "the caller's class and attributes are kept, and the class wins" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <AspectRatio.aspect_ratio id="r" class="w-1/2 rounded-lg" data-testid="box">
        x
      </AspectRatio.aspect_ratio>
      """)

    assert "w-1/2" in classes(html, "#r")
    refute "w-full" in classes(html, "#r")
    assert "rounded-lg" in classes(html, "#r")
    assert attr_of(html, "#r", "data-testid") == "box"
  end

  test "the Kiswahili body file lists the attributes" do
    sw = MojaUIDocs.SwDoc.load("aspect_ratio")
    assert sw

    for attr <- ~w(ratio class rest inner_block) do
      assert MojaUIDocs.SwDoc.attr_doc(sw, :aspect_ratio, attr),
             "aspect_ratio.sw.md lacks #{attr}"
    end
  end
end
