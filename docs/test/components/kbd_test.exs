defmodule MojaUIDocs.Components.KbdTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.Kbd

  test "a key is a kbd with the shadcn classes" do
    assigns = %{}
    html = rendered_to_string(~H|<Kbd.kbd id="k">Esc</Kbd.kbd>|)
    classes = classes(html, "kbd")

    assert attr_of(html, "kbd", "data-slot") == "kbd"
    assert html =~ "Esc"

    for class <- ~w(inline-flex h-5 min-w-5 w-fit items-center justify-center gap-1 rounded-xs
                    bg-muted px-1 font-sans text-xs font-medium text-muted-foreground
                    select-none pointer-events-none) do
      assert class in classes, "kbd lacks #{class}"
    end

    assert "[&_svg:not([class*='size-'])]:size-3" in classes
  end

  test "inside a tooltip it takes the tooltip's colours" do
    assigns = %{}
    html = rendered_to_string(~H|<Kbd.kbd>K</Kbd.kbd>|)
    classes = classes(html, "kbd")

    assert "[[data-slot=tooltip-content]_&]:bg-background/20" in classes
    assert "[[data-slot=tooltip-content]_&]:text-background" in classes
    assert "dark:[[data-slot=tooltip-content]_&]:bg-background/10" in classes
  end

  test "a group is a kbd that holds keys" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Kbd.kbd_group id="g">
        <Kbd.kbd>Ctrl</Kbd.kbd><Kbd.kbd>K</Kbd.kbd>
      </Kbd.kbd_group>
      """)

    assert attr_of(html, "#g", "data-slot") == "kbd-group"
    assert Enum.sort(classes(html, "#g")) == Enum.sort(~w(inline-flex items-center gap-1))
    assert html =~ "Ctrl"
    assert html =~ "K"
    assert length(Regex.scan(~r/<kbd /, html)) == 3
  end

  test "label is spoken in place of an icon, and hidden from sight" do
    assigns = %{}

    html =
      rendered_to_string(~H"""
      <Kbd.kbd label="Command"><span data-icon>⌘</span></Kbd.kbd>
      """)

    assert html =~ ~s(<span class="sr-only">Command</span>)
    assert html =~ "⌘"
  end

  test "no label, no hidden text" do
    assigns = %{}
    html = rendered_to_string(~H|<Kbd.kbd>K</Kbd.kbd>|)
    refute html =~ "sr-only"
  end

  test "the caller's class wins" do
    assigns = %{}
    html = rendered_to_string(~H|<Kbd.kbd class="h-6 bg-accent">K</Kbd.kbd>|)
    classes = classes(html, "kbd")
    assert "h-6" in classes
    refute "h-5" in classes
    assert "bg-accent" in classes
    refute "bg-muted" in classes
  end

  test "the Kiswahili body file lists the attributes" do
    sw = MojaUIDocs.SwDoc.load("kbd")
    assert sw

    for {fun, attrs} <- [
          kbd: ~w(label class rest inner_block),
          kbd_group: ~w(class rest inner_block)
        ],
        attr <- attrs do
      assert MojaUIDocs.SwDoc.attr_doc(sw, fun, attr), "kbd.sw.md lacks #{fun} #{attr}"
    end
  end

  test "size and variant replace the base classes; pressed marks the key" do
    assigns = %{}

    html =
      rendered_to_string(~H|<Kbd.kbd id="k" variant="raised" size="lg" pressed>K</Kbd.kbd>|)

    classes = classes(html, "#k")
    assert "h-7" in classes and "h-5" not in classes
    assert "translate-y-px" in classes
    assert "border-b" in classes and "border-b-2" not in classes
    assert attr_of(html, "#k", "data-pressed") == ""

    plain = rendered_to_string(~H|<Kbd.kbd id="k">K</Kbd.kbd>|)
    assert "h-5" in classes(plain, "#k")
    refute attr_of(plain, "#k", "data-pressed")
    refute plain =~ "border"
  end

  test "an unknown size raises" do
    assigns = %{}

    assert_raise ArgumentError, ~r/size "xl"/, fn ->
      rendered_to_string(~H|<Kbd.kbd size="xl">K</Kbd.kbd>|)
    end
  end
end
