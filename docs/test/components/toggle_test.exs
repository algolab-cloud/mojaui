defmodule MojaUIDocs.Components.ToggleTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Toggle
  import MojaUI.Components.Toggle
  import MojaUI.Components.Icon

  test "the default toggle is a button with aria-pressed and the shadcn shape" do
    assigns = %{}
    html = rendered_to_string(~H|<.toggle id="t" label="Bold"><.icon name="bold" /></.toggle>|)

    assert attr_of(html, "#t", "type") == "button"
    assert attr_of(html, "#t", "aria-pressed") == "false"
    assert attr_of(html, "#t", "aria-label") == "Bold"
    assert attr_of(html, "#t", "data-slot") == "toggle"
    assert attr_of(html, "#t", "data-variant") == "default"
    assert attr_of(html, "#t", "data-size") == "default"

    classes = classes(html, "#t")

    for class <- ~w(h-9 min-w-9 px-2 rounded-md text-sm font-medium bg-transparent
                    hover:bg-muted aria-pressed:bg-accent aria-pressed:text-accent-foreground) do
      assert class in classes, "the toggle lacks #{class}"
    end
  end

  test "pressed sets aria-pressed to true" do
    assigns = %{}
    html = rendered_to_string(~H|<.toggle id="t" pressed>Bold</.toggle>|)
    assert attr_of(html, "#t", "aria-pressed") == "true"
  end

  test "sizes and variants follow shadcn" do
    for {size, height, min} <- [
          {"sm", "h-8", "min-w-8"},
          {"default", "h-9", "min-w-9"},
          {"lg", "h-10", "min-w-10"}
        ] do
      assigns = %{size: size}
      html = rendered_to_string(~H|<.toggle id="t" size={@size}>Bold</.toggle>|)
      assert height in classes(html, "#t")
      assert min in classes(html, "#t")
    end

    assigns = %{}
    html = rendered_to_string(~H|<.toggle id="t" variant="outline">Bold</.toggle>|)

    for class <- ~w(border border-input shadow-xs hover:bg-accent),
        do: assert(class in classes(html, "#t"))
  end

  test "an unknown variant or size raises with the allowed values" do
    assigns = %{}

    assert_raise ArgumentError, ~r/"loud".*variant/s, fn ->
      rendered_to_string(~H|<.toggle variant="loud">x</.toggle>|)
    end

    assert_raise ArgumentError, ~r/"huge".*size/s, fn ->
      rendered_to_string(~H|<.toggle size="huge">x</.toggle>|)
    end
  end

  test "disabled sets the attribute" do
    assigns = %{}
    html = rendered_to_string(~H|<.toggle id="t" disabled>Bold</.toggle>|)
    assert attr_of(html, "#t", "disabled") == ""
  end

  test "without on_change the browser owns the state: a JS flip and an ignored attribute" do
    assigns = %{}
    html = rendered_to_string(~H|<.toggle id="t">Bold</.toggle>|)

    assert attr_of(html, "#t", "phx-click") =~ "toggle_attr"
    assert attr_of(html, "#t", "phx-click") =~ "aria-pressed"
    assert attr_of(html, "#t", "phx-mounted") =~ "ignore_attrs"
    refute attr_of(html, "#t", "phx-value-pressed")
  end

  test "with on_change the server owns the state and the click pushes the new one" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <.toggle id="t" value="bold" on_change="format" target="#panel">Bold</.toggle>
      """)

    assert attr_of(html, "#t", "phx-click") == "format"
    assert attr_of(html, "#t", "phx-target") == "#panel"
    assert attr_of(html, "#t", "value") == "bold"
    refute attr_of(html, "#t", "phx-value-value")
    assert attr_of(html, "#t", "phx-value-pressed") == "true"
    refute attr_of(html, "#t", "phx-mounted")

    html =
      rendered_to_string(~H"""
      <.toggle id="t" value="bold" on_change="format" pressed>Bold</.toggle>
      """)

    assert attr_of(html, "#t", "aria-pressed") == "true"
    assert attr_of(html, "#t", "phx-value-pressed") == "false"
  end

  test "a toggle with only an icon and no label raises, naming label" do
    assigns = %{}

    error =
      assert_raise ArgumentError, fn ->
        rendered_to_string(~H|<.toggle id="t"><.icon name="bold" /></.toggle>|)
      end

    assert error.message =~ "label"

    assert_raise ArgumentError, ~r/label/, fn ->
      rendered_to_string(~H|<.toggle id="t" label=""><.icon name="bold" /></.toggle>|)
    end
  end

  test "visible text, or a label, is enough" do
    assigns = %{}

    html = rendered_to_string(~H|<.toggle id="t"><.icon name="bold" />Bold</.toggle>|)
    refute attr_of(html, "#t", "aria-label")

    html = rendered_to_string(~H|<.toggle id="t" label="Bold"><.icon name="bold" /></.toggle>|)
    assert attr_of(html, "#t", "aria-label") == "Bold"
  end

  test "toggle_variants/1 returns the classes of the component" do
    assert Toggle.toggle_variants() =~ "h-9"
    assert Toggle.toggle_variants(variant: "outline", size: "lg") =~ "h-10"
    assert Toggle.toggle_variants(variant: "outline") =~ "border-input"
    assert_raise ArgumentError, ~r/variant/, fn -> Toggle.toggle_variants(variant: "loud") end
  end

  test "no class uses the half-opacity ring, the old focus classes or a physical direction" do
    classes = Toggle.toggle_variants()

    refute classes =~ "ring-ring/50"
    refute classes =~ "outline-none"
    refute classes =~ "focus-visible:ring"
    refute classes =~ "focus-visible:border-ring"
    refute classes =~ ~r/(?<![\w-])(ml|mr|pl|pr|left|right)-/
  end

  describe "examples read in both languages" do
    defp example(module), do: render_component(module, id: "example", tick: 0)

    test "icons, in English" do
      with_locale("en", fn ->
        html = example(MojaUI.Examples.Toggle.Icon)
        assert attr_of(html, "#toggle-bold", "aria-label") == "Bold"
        assert attr_of(html, "#toggle-italic", "aria-pressed") == "true"
      end)
    end

    test "icons, in Kiswahili" do
      with_locale("sw", fn ->
        html = example(MojaUI.Examples.Toggle.Icon)
        assert attr_of(html, "#toggle-bold", "aria-label") == "Nzito"
        assert attr_of(html, "#toggle-underline", "aria-label") == "Mstari chini"
        refute html =~ "Bold"
      end)
    end

    test "the server-set example follows the server's state" do
      with_locale("en", fn ->
        html = example(MojaUI.Examples.Toggle.ServerSet)
        assert attr_of(html, "#toggle-server", "aria-pressed") == "false"
        assert html =~ "The server sees the toggle not pressed."
      end)
    end
  end

  test "the Kiswahili body file lists the attributes" do
    sw = MojaUIDocs.SwDoc.load("toggle")
    assert sw

    for attr <- ~w(pressed value on_change target variant size disabled label id class rest) do
      assert MojaUIDocs.SwDoc.attr_doc(sw, :toggle, attr), "toggle.sw.md lacks #{attr}"
    end
  end
end
