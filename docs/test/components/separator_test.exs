defmodule MojaUIDocs.Components.SeparatorTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Separator

  test "the default separator is horizontal and decorative: role none, no orientation" do
    assigns = %{}
    html = rendered_to_string(~H|<Separator.separator id="s1" />|)
    classes = classes(html, "#s1")

    assert attr_of(html, "#s1", "role") == "none"
    refute attr_of(html, "#s1", "aria-orientation")
    assert attr_of(html, "#s1", "data-slot") == "separator"
    assert attr_of(html, "#s1", "data-orientation") == "horizontal"
    assert "shrink-0" in classes
    assert "bg-border" in classes
    assert "data-[orientation=horizontal]:h-px" in classes
    assert "data-[orientation=horizontal]:w-full" in classes
    refute "data-[orientation=vertical]:w-px" in classes
  end

  test "a vertical separator carries its orientation in data-orientation" do
    assigns = %{}
    html = rendered_to_string(~H|<Separator.separator id="s1" orientation="vertical" />|)

    assert attr_of(html, "#s1", "data-orientation") == "vertical"
    assert attr_of(html, "#s1", "role") == "none"
    assert "data-[orientation=vertical]:h-full" in classes(html, "#s1")
    assert "data-[orientation=vertical]:w-px" in classes(html, "#s1")
    refute "data-[orientation=horizontal]:h-px" in classes(html, "#s1")
  end

  test "not decorative: role separator with aria-orientation, in both directions" do
    assigns = %{}

    html = rendered_to_string(~H|<Separator.separator id="s1" decorative={false} />|)
    assert attr_of(html, "#s1", "role") == "separator"
    assert attr_of(html, "#s1", "aria-orientation") == "horizontal"

    html =
      rendered_to_string(
        ~H|<Separator.separator id="s1" decorative={false} orientation="vertical" />|
      )

    assert attr_of(html, "#s1", "role") == "separator"
    assert attr_of(html, "#s1", "aria-orientation") == "vertical"
  end

  test "an unknown orientation raises with the allowed values" do
    assigns = %{}

    assert_raise ArgumentError, ~r/"diagonal".*orientation/s, fn ->
      rendered_to_string(~H|<Separator.separator orientation="diagonal" />|)
    end
  end

  test "the caller's class wins and the rest is spread" do
    assigns = %{}

    html =
      rendered_to_string(~H|<Separator.separator id="s1" class="my-4 bg-primary" data-x="y" />|)

    classes = classes(html, "#s1")
    assert "my-4" in classes
    assert "bg-primary" in classes
    refute "bg-border" in classes
    assert attr_of(html, "#s1", "data-x") == "y"
  end

  test "it has no text of its own, in English or in Kiswahili" do
    for locale <- ~w(en sw) do
      with_locale(locale, fn ->
        assigns = %{}
        html = rendered_to_string(~H|<Separator.separator decorative={false} />|)
        refute html =~ "sr-only"
        refute html =~ "aria-label"
      end)
    end
  end

  test "the Kiswahili body file lists the attributes of the component" do
    sw = MojaUIDocs.SwDoc.load("separator")
    assert sw

    for attr <- ~w(orientation decorative class rest) do
      assert MojaUIDocs.SwDoc.attr_doc(sw, :separator, attr), "separator.sw.md lacks #{attr}"
    end
  end

  test "the variants change the line and keep its size" do
    for {variant, orientation, class} <- [
          {"dashed", "horizontal", "border-dashed"},
          {"dotted", "vertical", "border-s"},
          {"fade", "horizontal", "bg-linear-to-r"},
          {"fade", "vertical", "bg-linear-to-b"}
        ] do
      assigns = %{variant: variant, orientation: orientation}

      html =
        rendered_to_string(
          ~H|<Separator.separator id="s" variant={@variant} orientation={@orientation} />|
        )

      assert class in classes(html, "#s")
      # the fill of the plain line would show through the gaps
      refute "bg-border" in classes(html, "#s")
    end
  end

  test "words in the line are read, and the lines beside them are not" do
    lines = fn html ->
      html
      |> LazyHTML.from_fragment()
      |> LazyHTML.query("#s > [aria-hidden=true]")
      |> Enum.count()
    end

    for {align, count} <- [{"center", 2}, {"start", 1}, {"end", 1}] do
      assigns = %{align: align}

      html =
        rendered_to_string(
          ~H|<Separator.separator id="s" align={@align}>or</Separator.separator>|
        )

      assert lines.(html) == count
      # a separator hides what is in it, and these words are content
      refute attr_of(html, "#s", "role")
      assert html =~ ~r/data-slot="separator-label"[^>]*>or</
    end
  end

  test "words in a vertical line, and an unknown variant, raise" do
    assigns = %{}

    assert_raise ArgumentError, ~r/horizontal/, fn ->
      rendered_to_string(~H|<Separator.separator orientation="vertical">or</Separator.separator>|)
    end

    assert_raise ArgumentError, ~r/"wavy"/, fn ->
      rendered_to_string(~H|<Separator.separator variant="wavy" />|)
    end
  end
end
