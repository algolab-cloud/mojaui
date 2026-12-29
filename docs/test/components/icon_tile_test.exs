defmodule MojaUIDocs.Components.IconTileTest do
  use MojaUIDocs.ComponentCase, async: true

  alias MojaUI.Components.{Icon, IconTile}

  defp tile(opts) do
    assigns = %{opts: Map.new(opts)}

    rendered_to_string(~H"""
    <IconTile.icon_tile id="t" {@opts}><Icon.icon name="bell" /></IconTile.icon_tile>
    """)
  end

  test "the default is a lined square of 40 px that sizes its icon" do
    html = tile([])
    assert attr_of(html, "#t", "data-slot") == "icon-tile"
    for c <- ~w(size-10 rounded-md border bg-background), do: assert(c in classes(html, "#t"))
    assert "[&_svg]:size-5" in classes(html, "#t")
    assert attr_of(html, "#t svg", "aria-hidden") == "true"
  end

  test "a tone colours the icon, and fills only a solid tile" do
    soft = classes(tile(variant: "soft", tone: "warning"), "#t")
    assert "text-warning" in soft
    refute "text-primary" in soft

    solid = classes(tile(variant: "solid", tone: "success"), "#t")
    assert "bg-success" in solid
    refute "bg-primary" in solid

    for tone <- ~w(warning info) do
      assert_raise ArgumentError, ~r/solid.*#{tone}/s, fn ->
        tile(variant: "solid", tone: tone)
      end
    end
  end

  test "the caller's class wins, and an unknown variant, size or tone raises" do
    classes = classes(tile(class: "size-9", size: "sm"), "#t")
    assert "size-9" in classes
    refute "size-8" in classes

    for opts <- [[variant: "loud"], [size: "huge"], [tone: "pink"]],
        do: assert_raise(ArgumentError, fn -> tile(opts) end)
  end

  test "the examples in English and in Kiswahili" do
    for {locale, text} <- [{"en", "Payment received"}, {"sw", "Malipo yamepokelewa"}] do
      with_locale(locale, fn ->
        assert render_component(MojaUI.Examples.IconTile.Rows, id: "e") =~ text
      end)
    end
  end
end
