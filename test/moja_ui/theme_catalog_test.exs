defmodule MojaUI.ThemeCatalogTest do
  use ExUnit.Case, async: true

  alias MojaUI.Theme
  alias MojaUI.Theme.{Catalog, Color, Contrast}

  # What decides a colour: base, accent, chart set, menu and menu accent. A chart colour lies
  # only on the base's surfaces, so base x charts and base x accent x menus are every pair there is.
  test "every base, accent and menu together passes: text 4.5:1, shapes 3:1" do
    combinations =
      for base <- Theme.options(:base),
          accent <- Theme.options(:accent),
          menu <- Theme.options(:menu),
          menu_accent <- Theme.options(:menu_accent),
          do: %Theme{base: base, accent: accent, menu: menu, menu_accent: menu_accent}

    assert length(combinations) == 8 * 18 * 4 * 2
    assert failures(combinations) == []
  end

  test "every chart set passes 3:1 on every base" do
    sets =
      for b <- Theme.options(:base), c <- Theme.options(:charts), do: %Theme{base: b, charts: c}

    assert length(sets) == 8 * 18
    assert failures(sets) == []
  end

  test "Calm draws fainter lines, and still passes on every base, accent and menu" do
    calm =
      for b <- Theme.options(:base), a <- Theme.options(:accent), m <- Theme.options(:menu) do
        %Theme{style: "calm", base: b, accent: a, menu: m}
      end

    assert failures(calm) == []

    values = Theme.values(hd(calm))
    assert values.light["border"] == "oklch(0.145 0 0 / 8%)"
    assert values.dark["sidebar-border"] == "oklch(1 0 0 / 7%)"

    # Codes hold positions: a new style goes to the end.
    assert Theme.options(:style) ==
             ~w(standard compact roomy flat raised outlined sharp round calm)
  end

  defp failures(themes) do
    themes
    |> Task.async_stream(
      fn theme -> for f <- Contrast.failures(theme), do: {Theme.encode(theme), f} end,
      timeout: 60_000
    )
    |> Enum.flat_map(fn {:ok, found} -> found end)
  end

  # docs/decisions/M4-05-chart-palette.md: 8 under simulated colour blindness, 15 in normal
  # sight, over all ten pairs. Machado, Oliveira and Fernandes 2009, full strength.
  @sight %{
    protan: [
      {0.152286, 1.052583, -0.204868},
      {0.114503, 0.786281, 0.099216},
      {-0.003882, -0.048116, 1.051998}
    ],
    deutan: [
      {0.367322, 0.860646, -0.227968},
      {0.280085, 0.672501, 0.047413},
      {-0.01182, 0.04294, 0.968881}
    ],
    tritan: [
      {1.255528, -0.076749, -0.178779},
      {-0.078411, 0.930809, 0.147602},
      {0.004733, 0.691367, 0.3039}
    ]
  }

  test "the five colours of every chart set stay apart, for colour-blind readers too" do
    for set <- Theme.options(:charts), mode <- [:light, :dark] do
      colours = set |> Catalog.charts(mode) |> Enum.map(&Color.parse!/1)
      assert closest(colours) >= 15, "#{set} #{mode} in normal sight"

      for {name, matrix} <- @sight do
        assert closest(Enum.map(colours, &seen(&1, matrix))) >= 8, "#{set} #{mode} #{name}"
      end
    end
  end

  defp closest(colours) do
    indexed = Enum.with_index(colours)
    Enum.min(for {a, i} <- indexed, {b, j} <- indexed, i < j, do: Color.distance(a, b))
  end

  defp seen({r, g, b, a}, matrix) do
    [r, g, b] = Enum.map([r, g, b], &decode/1)
    [r, g, b] = for {x, y, z} <- matrix, do: encode(x * r + y * g + z * b)
    {r, g, b, a}
  end

  defp decode(v) when v <= 0.04045, do: v / 12.92
  defp decode(v), do: :math.pow((v + 0.055) / 1.055, 2.4)

  defp encode(v) do
    case v |> max(0.0) |> min(1.0) do
      v when v <= 0.0031308 -> 12.92 * v
      v -> 1.055 * :math.pow(v, 1 / 2.4) - 0.055
    end
  end

  test "every font names its package, weights and stack; the system's names nothing" do
    assert Catalog.font_stack("system") == "initial"

    for id <- Theme.options(:font) -- ["system"] do
      font = Catalog.font(id)
      assert font.weights =~ ~r/^\d+ \d+$/
      assert font.version =~ ~r/^\d+\.\d+\.\d+$/
      assert Catalog.font_stack(id) =~ ~s("#{font.name}", )
    end
  end
end
