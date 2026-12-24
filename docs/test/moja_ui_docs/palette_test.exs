defmodule MojaUIDocs.PaletteTest do
  use ExUnit.Case, async: true

  alias MojaUIDocs.Palette

  test "26 palettes of eleven shades, each once" do
    palettes = Palette.all()
    assert length(palettes) == 26
    assert Enum.all?(palettes, &(length(&1.shades) == 11))
    classes = for %{shades: shades} <- palettes, %{class: class} <- shades, do: class
    assert classes == Enum.uniq(classes)
  end

  # The hex values that Tailwind 4 publishes.
  test "the forms worked out are the ones Tailwind publishes" do
    all =
      for %{shades: shades} <- Palette.all(), shade <- shades, into: %{}, do: {shade.class, shade}

    for {class, hex} <- [
          {"red-500", "#fb2c36"},
          {"blue-500", "#2b7fff"},
          {"teal-500", "#00bba7"},
          {"zinc-950", "#09090b"},
          {"neutral-100", "#f5f5f5"}
        ],
        do: assert(all[class].hex == hex)

    assert all["red-500"].rgb == "rgb(251 44 54)"
    assert all["neutral-500"].hsl == "hsl(0.0 0.0% 45.1%)"
  end
end
