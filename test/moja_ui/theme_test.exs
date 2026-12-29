defmodule MojaUI.ThemeTest do
  use ExUnit.Case, async: true

  @css_path Path.expand("../../priv/registry/theme/moja_ui.css", __DIR__)

  # Every colour token (without the leading `--`). `radius` is separate: it is
  # a length, set once in `:root`, and the dark block does not repeat it.
  @colour_tokens ~w(
    background foreground card card-foreground popover popover-foreground
    primary primary-foreground secondary secondary-foreground muted
    muted-foreground accent accent-foreground destructive border input ring
    chart-1 chart-2 chart-3 chart-4 chart-5
    sidebar sidebar-foreground sidebar-primary sidebar-primary-foreground
    sidebar-accent sidebar-accent-foreground sidebar-border sidebar-ring
    success success-foreground warning warning-foreground info info-foreground
    link
  )

  setup_all do
    css = File.read!(@css_path)
    stripped = Regex.replace(~r{/\*.*?\*/}s, css, "")

    %{
      css: css,
      stripped: stripped,
      root: block!(stripped, ~r/^:root\s*\{/m),
      dark: block!(stripped, ~r/^\.dark,\s*\[data-theme="dark"\]\s*\{/m),
      theme: block!(stripped, ~r/@theme inline\s*\{/)
    }
  end

  # The text between the `{` that the pattern ends on and its matching `}`.
  defp block!(css, pattern) do
    [{start, len}] = Regex.run(pattern, css, return: :index)
    rest = binary_part(css, start + len, byte_size(css) - start - len)
    {body, _} = take_balanced(rest, 1, "")
    body
  end

  defp take_balanced(<<"{", r::binary>>, d, acc), do: take_balanced(r, d + 1, acc <> "{")
  defp take_balanced(<<"}", _::binary>>, 1, acc), do: {acc, ""}
  defp take_balanced(<<"}", r::binary>>, d, acc), do: take_balanced(r, d - 1, acc <> "}")
  defp take_balanced(<<c::utf8, r::binary>>, d, acc), do: take_balanced(r, d, acc <> <<c::utf8>>)

  # All `--name: value;` declarations of a block, in order.
  defp declarations(body) do
    Regex.scan(~r/(--[a-z0-9-]+)\s*:\s*([^;]+);/, body)
    |> Enum.map(fn [_, name, value] -> {name, String.trim(value)} end)
  end

  defp count(decls, name), do: Enum.count(decls, fn {n, _} -> n == name end)
  defp value(decls, name), do: decls |> Enum.find(fn {n, _} -> n == name end) |> elem(1)

  test "every colour token is defined once in :root", %{root: root} do
    decls = declarations(root)

    for token <- @colour_tokens do
      assert count(decls, "--" <> token) == 1, "--#{token} must be defined once in :root"
    end

    assert count(decls, "--radius") == 1
  end

  test "every colour token is defined once in the dark block", %{dark: dark} do
    decls = declarations(dark)

    for token <- @colour_tokens do
      assert count(decls, "--" <> token) == 1, "--#{token} must be defined once in the dark block"
    end
  end

  test "the dark block is keyed on .dark and [data-theme=dark], and the variant matches", %{
    css: css
  } do
    assert css =~ ~r/\.dark,\s*\[data-theme="dark"\]\s*\{/

    assert css =~
             "@custom-variant dark (&:where(.dark, .dark *, [data-theme=dark], [data-theme=dark] *));"
  end

  test "every --color-* in @theme inline points at a defined token", %{
    root: root,
    dark: dark,
    theme: theme
  } do
    defined = MapSet.new(declarations(root) ++ declarations(dark), fn {n, _} -> n end)

    colours =
      declarations(theme) |> Enum.filter(fn {n, _} -> String.starts_with?(n, "--color-") end)

    assert colours != []

    for {name, value} <- colours do
      assert [_, target] = Regex.run(~r/^var\((--[a-z0-9-]+)\)$/, value),
             "#{name} must be `var(--token)`, got #{value}"

      assert MapSet.member?(defined, target), "#{name} points at undefined #{target}"
      assert name == "--color-" <> String.replace_prefix(target, "--", "")
    end

    mapped = MapSet.new(colours, fn {n, _} -> String.replace_prefix(n, "--color-", "") end)

    for token <- @colour_tokens do
      assert MapSet.member?(mapped, token), "--color-#{token} is missing from @theme inline"
    end
  end

  test "the radius scale: 5, 8, 11.2, 14, 19.6 and 25.2 px as shipped, shadcn's at 0.625rem", %{
    root: root,
    theme: theme
  } do
    assert value(declarations(root), "--radius") == "0.875rem"
    decls = declarations(theme)

    resolve = fn
      "var(--radius)", radius_px ->
        radius_px

      "min(" <> rest, radius_px ->
        [_, factor, cap] = Regex.run(~r/^calc\(var\(--radius\) \* ([\d.]+)\), (\d+)px\)$/, rest)
        min(radius_px * String.to_float(factor), String.to_integer(cap))

      expr, radius_px ->
        [_, factor] = Regex.run(~r/^calc\(var\(--radius\) \* ([\d.]+)\)$/, expr)
        radius_px * String.to_float(factor)
    end

    scale = fn rem ->
      for name <- ~w(xs sm md lg xl 2xl),
          do: Float.round(resolve.(value(decls, "--radius-" <> name), rem * 16) / 1, 2)
    end

    assert scale.(0.875) == [5.0, 8.0, 11.2, 14.0, 19.6, 25.2]
    assert scale.(0.625) == [4.0, 6.0, 8.0, 10.0, 14.0, 18.0]

    # A badge is 22 px high: with the largest corners it must not become a pill.
    assert value(decls, "--radius-sm") == "min(calc(var(--radius) * 0.6), 8px)"
  end

  # Space and borders keep Tailwind's own values; the shadows are Calm's.
  test "space, borders and shadows come from the tokens", %{root: root, theme: theme} do
    root = declarations(root)
    theme = declarations(theme)

    for {utility, token, value} <- [
          {"--spacing", "--density", "0.25rem"},
          {"--default-border-width", "--border-width", "1px"},
          {"--shadow-xs", "--elevation-1", "0 0 0 0 transparent"},
          {"--shadow-sm", "--elevation-2", "0 1px 2px 0 rgb(0 0 0 / 0.03)"},
          {"--shadow-md", "--elevation-3", "0 6px 20px -8px rgb(0 0 0 / 0.1)"},
          {"--shadow-lg", "--elevation-4", "0 16px 40px -16px rgb(0 0 0 / 0.16)"}
        ] do
      assert value(theme, utility) == "var(#{token})"
      assert value(root, token) == value
    end

    assert value(root, "--font-body") == "initial"
    assert value(root, "--font-heading") == "initial"
    assert value(root, "--menu-backdrop") == "none"
  end

  test "every length of movement comes from --motion, which is 0 under reduced motion", %{
    root: root,
    stripped: stripped
  } do
    assert value(declarations(root), "--motion") == "1"

    for name <- ~w(fast base slow) do
      assert stripped =~ ~r/--motion-#{name}: calc\(\d+ms \* var\(--motion\)\);/
    end

    assert stripped =~ "--press: calc(1 - 0.03 * min(var(--motion), 1));"

    # `html:root` outranks a theme's own `:root`.
    assert stripped =~
             ~r/prefers-reduced-motion: reduce\)\s*\{\s*html:root\s*\{\s*--motion: 0;/
  end

  test "a menu is the popover by default, in both themes", %{root: root, dark: dark} do
    for block <- [root, dark], decls = declarations(block) do
      assert value(decls, "--menu") == "var(--popover)"
      assert value(decls, "--menu-accent") == "var(--accent)"
      assert value(decls, "--menu-destructive") == "var(--destructive)"
      assert value(decls, "--menu-border") == "var(--border)"
    end
  end

  test "the light ring and sidebar ring are oklch(0.556 0 0)", %{root: root} do
    decls = declarations(root)
    assert value(decls, "--ring") == "oklch(0.556 0 0)"
    assert value(decls, "--sidebar-ring") == "oklch(0.556 0 0)"
  end

  test "the light muted-foreground is oklch(0.54 0 0), 4.64:1 on --muted", %{
    root: root
  } do
    assert value(declarations(root), "--muted-foreground") == "oklch(0.54 0 0)"
  end

  test "each chart colour is at least 3:1 on the background and the card, in both themes", %{
    root: root,
    dark: dark
  } do
    for {theme, block} <- [light: root, dark: dark],
        decls = declarations(block),
        surface <- ~w(background card),
        n <- 1..5 do
      ratio = contrast(value(decls, "--chart-#{n}"), value(decls, "--" <> surface))

      assert ratio >= 3.0,
             "#{theme} --chart-#{n} is #{Float.round(ratio, 2)}:1 on --#{surface}"
    end
  end

  # The outline of an unchosen checkbox and radio, and the track of a switch that is
  # off (`bg-muted-foreground/80`, dark `/65`): WCAG 1.4.11.
  test "a control that is off is at least 3:1 on every surface, in both themes", %{
    root: root,
    dark: dark
  } do
    source = fn name -> File.read!("priv/registry/components/#{name}.ex") end
    for name <- ~w(checkbox radio_group), do: assert(source.(name) =~ "border-muted-foreground")
    assert source.("switch") =~ ~r/ bg-muted-foreground\/80 .* dark:bg-muted-foreground\/65 /s

    for {theme, block, alpha} <- [{"light", root, 0.8}, {"dark", dark, 0.65}],
        decls = declarations(block),
        surface <- ~w(background card popover muted accent) do
      behind = value(decls, "--" <> surface)
      grey = value(decls, "--muted-foreground")
      track = alpha * srgb(grey) + (1 - alpha) * srgb(behind)

      for {part, light} <- [outline: luminance(grey), track: linear(track)] do
        [low, high] = Enum.sort([light, luminance(behind)])
        ratio = (high + 0.05) / (low + 0.05)
        assert ratio >= 3.0, "#{theme} #{part} is #{Float.round(ratio, 2)}:1 on --#{surface}"
      end
    end
  end

  # A grey's sRGB channel (0..1), in which the browser lays one colour over another.
  defp srgb(grey) do
    case luminance(grey) do
      v when v <= 0.0031308 -> 12.92 * v
      v -> 1.055 * :math.pow(v, 1 / 2.4) - 0.055
    end
  end

  defp linear(v) when v <= 0.04045, do: v / 12.92
  defp linear(v), do: :math.pow((v + 0.055) / 1.055, 2.4)

  # The WCAG contrast of two opaque `oklch(l c h)` values.
  defp contrast(a, b) do
    [low, high] = Enum.sort([luminance(a), luminance(b)])
    (high + 0.05) / (low + 0.05)
  end

  defp luminance(oklch) do
    [l, c, h] =
      ~r/[\d.]+/ |> Regex.scan(oklch) |> Enum.map(fn [n] -> n |> Float.parse() |> elem(0) end)

    a = c * :math.cos(h * :math.pi() / 180)
    b = c * :math.sin(h * :math.pi() / 180)
    long = :math.pow(l + 0.3963377774 * a + 0.2158037573 * b, 3)
    medium = :math.pow(l - 0.1055613458 * a - 0.0638541728 * b, 3)
    short = :math.pow(l - 0.0894841775 * a - 1.291485548 * b, 3)
    clamp = fn x -> x |> max(0.0) |> min(1.0) end

    0.2126 * clamp.(4.0767416621 * long - 3.3077115913 * medium + 0.2309699292 * short) +
      0.7152 * clamp.(-1.2684380046 * long + 2.6097574011 * medium - 0.3413193965 * short) +
      0.0722 * clamp.(-0.0041960863 * long - 0.7034186147 * medium + 1.707614701 * short)
  end

  test "the focus recipe is one outline on :focus-visible, with no 50% ring", %{
    css: css,
    stripped: stripped
  } do
    refute css =~ "ring-ring/50"
    refute css =~ "outline-ring/50"
    refute stripped =~ "@apply border-border"

    assert stripped =~
             ~r/:focus-visible\s*\{\s*outline:\s*2px solid var\(--ring\);\s*outline-offset:\s*2px;\s*\}/

    assert stripped =~ ~r/\*\s*\{\s*border-color:\s*var\(--border\);\s*\}/
    assert stripped =~ "@apply bg-background text-foreground"
  end

  test "html has the page's colour too, over daisyUI's :root rule", %{stripped: stripped} do
    assert stripped =~ ~r/html:root\s*\{\s*background-color:\s*var\(--background\);\s*\}/
  end

  test "no hex colour in the file", %{stripped: stripped} do
    refute stripped =~ ~r/#[0-9a-fA-F]{3,8}\b/
  end
end
