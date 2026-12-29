defmodule MojaUI.Theme do
  @moduledoc """
  A theme: a few choices, the token values they stand for, and the short preset
  code that carries them.

      {:ok, theme} = MojaUI.Theme.decode("…")
      MojaUI.Theme.values(theme).light["primary"]

  The docs site's theme builder makes the code; `mix moja_ui.init --preset CODE`
  and `mix moja_ui.theme CODE` read it. This module is the only place that
  knows the format.

  ## The code

  The first character is the version: `a`, or `b` for a theme whose movement is not
  the standard one, which older versions cannot read. The rest is one number in base 62: the
  position of each choice (`MojaUI.Theme.Catalog`), then own colours, each a
  token, a mode and an RGB value, then twelve bits of checksum. A mistyped code
  is refused, not read as another theme.
  """

  import Bitwise

  alias MojaUI.Theme.{Catalog, Color}

  @fields ~w(style base accent charts heading font radius menu menu_accent motion)a

  # Bits per choice, wider than today's lists: a list may grow without a new version.
  @widths [
    style: 4,
    base: 4,
    accent: 5,
    charts: 5,
    heading: 5,
    font: 5,
    radius: 3,
    menu: 3,
    menu_accent: 2
  ]

  # Version `b` has the movement after them.
  @motion_width [motion: 2]

  # The tokens a person may give a colour of their own. Append-only, as the catalogue.
  @colour_tokens ~w(
    background foreground card card-foreground popover popover-foreground
    primary primary-foreground secondary secondary-foreground
    muted muted-foreground accent accent-foreground destructive
    border input ring chart-1 chart-2 chart-3 chart-4 chart-5
    sidebar sidebar-foreground sidebar-primary sidebar-primary-foreground
    sidebar-accent sidebar-accent-foreground sidebar-border sidebar-ring
    success success-foreground warning warning-foreground info info-foreground link
  )

  @versions ~w(a b)
  @alphabet ~c"0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
  @max_length 480

  defstruct style: "calm",
            base: "neutral",
            accent: "base",
            charts: "standard",
            heading: "same",
            font: "system",
            radius: "style",
            menu: "solid",
            menu_accent: "subtle",
            motion: "standard",
            # {mode, token} => "#rrggbb"
            own: %{}

  @type mode :: :light | :dark
  @type t :: %__MODULE__{own: %{{mode(), String.t()} => String.t()}}

  @doc "The fields with ready-made choices, in the order a person meets them."
  @spec fields() :: [atom()]
  def fields, do: @fields

  @doc "The choices of a field, in the order codes count them. The look as shipped is `%MojaUI.Theme{}`."
  @spec options(atom()) :: [String.t()]
  defdelegate options(field), to: Catalog

  @doc "The tokens that may have a colour of one's own."
  @spec colour_tokens() :: [String.t()]
  def colour_tokens, do: @colour_tokens

  @doc "Sets one choice. An unknown value is `:error`."
  @spec put(t(), atom(), String.t()) :: {:ok, t()} | :error
  def put(%__MODULE__{} = theme, field, value) when field in @fields do
    if value in Catalog.options(field), do: {:ok, Map.put(theme, field, value)}, else: :error
  end

  @doc """
  Gives a token a colour of its own in one mode, from hex or `oklch()`. An
  `oklch()` outside sRGB is clipped, and any alpha is dropped.
  """
  @spec put_own(t(), mode(), String.t(), String.t()) :: {:ok, t()} | :error
  def put_own(%__MODULE__{} = theme, mode, token, text)
      when mode in [:light, :dark] and token in @colour_tokens do
    with {:ok, colour} <- Color.parse(text),
         do: {:ok, %{theme | own: Map.put(theme.own, {mode, token}, Color.to_hex(colour))}}
  end

  @doc "Takes a token's own colour away again."
  @spec drop_own(t(), mode(), String.t()) :: t()
  def drop_own(%__MODULE__{} = theme, mode, token),
    do: %{theme | own: Map.delete(theme.own, {mode, token})}

  @doc "A theme by chance. Fields in `locked`, and own colours if `:own` is, stay."
  @spec shuffle(t(), [atom()]) :: t()
  def shuffle(%__MODULE__{} = theme, locked \\ []) do
    theme = if :own in locked, do: theme, else: %{theme | own: %{}}

    Enum.reduce(@fields -- locked, theme, fn field, acc ->
      Map.put(acc, field, field |> Catalog.options() |> Enum.random())
    end)
  end

  ## The code

  @doc "The preset code of a theme. The same theme always has the same code."
  @spec encode(t()) :: String.t()
  def encode(%__MODULE__{} = theme) do
    version = if theme.motion == "standard", do: "a", else: "b"

    choices =
      for {field, width} <- widths(version), into: <<>> do
        index = Enum.find_index(Catalog.options(field), &(&1 == Map.fetch!(theme, field)))
        <<index::size(width)>>
      end

    own =
      for {{mode, token}, "#" <> hex} <- Enum.sort(theme.own), into: <<>> do
        index = Enum.find_index(@colour_tokens, &(&1 == token))
        <<if(mode == :light, do: 0, else: 1)::1, index::6, String.to_integer(hex, 16)::24>>
      end

    body = <<choices::bitstring, own::bitstring>>
    # The 1 in front keeps leading zeros.
    version <> base62(integer(<<1::1, body::bitstring, checksum(body)::12>>))
  end

  @doc "The theme of a preset code, or why there is none."
  @spec decode(term()) :: {:ok, t()} | {:error, :invalid | :version}
  def decode(<<version::binary-size(1), code::binary>>)
      when version in @versions and byte_size(code) in 1..@max_length do
    with {:ok, number} <- from_base62(code),
         {:ok, body} <- open(number, widths(version)),
         {:ok, theme} <- read(body, widths(version)),
         # One theme, one code: a second spelling is not a code.
         true <- encode(theme) == version <> code do
      {:ok, theme}
    else
      _ -> {:error, :invalid}
    end
  end

  # The next versions start with another letter. A plain word is no code at all.
  def decode(<<first, rest::binary>>)
      when first in ?c..?z and byte_size(rest) in 6..@max_length do
    if rest =~ ~r/\A[0-9A-Za-z]*[0-9A-Z][0-9A-Za-z]*\z/,
      do: {:error, :version},
      else: {:error, :invalid}
  end

  def decode(_), do: {:error, :invalid}

  defp widths("a"), do: @widths
  defp widths("b"), do: @widths ++ @motion_width

  defp open(number, widths) do
    size = number |> Integer.digits(2) |> length()
    choices = widths |> Keyword.values() |> Enum.sum()
    body = size - 1 - 12

    if body >= choices and rem(body - choices, 31) == 0 do
      <<1::1, content::bitstring-size(^body), sum::12>> = <<number::size(size)>>
      if sum == checksum(content), do: {:ok, content}, else: :error
    else
      :error
    end
  end

  defp read(body, widths) do
    {rest, theme} =
      Enum.reduce(widths, {body, %__MODULE__{}}, fn {field, width}, {bits, theme} ->
        <<index::size(^width), rest::bitstring>> = bits
        {rest, theme && take(theme, field, Enum.at(Catalog.options(field), index))}
      end)

    own =
      for <<mode::1, index::6, rgb::24 <- rest>> do
        {{if(mode == 0, do: :light, else: :dark), Enum.at(@colour_tokens, index)},
         "#" <> (<<rgb::24>> |> Base.encode16(case: :lower))}
      end

    if theme && Enum.all?(own, fn {{_, token}, _} -> token end),
      do: {:ok, %{theme | own: Map.new(own)}},
      else: :error
  end

  defp take(_theme, _field, nil), do: nil
  defp take(theme, field, value), do: Map.put(theme, field, value)

  defp checksum(bits),
    do: bits |> integer() |> :binary.encode_unsigned() |> :erlang.crc32() &&& 0xFFF

  defp integer(bits) do
    size = bit_size(bits)
    <<number::size(^size)>> = bits
    number
  end

  defp base62(number),
    do: number |> Integer.digits(62) |> Enum.map(&Enum.at(@alphabet, &1)) |> to_string()

  defp from_base62(text) do
    text
    |> String.to_charlist()
    |> Enum.reduce_while({:ok, 0}, fn char, {:ok, acc} ->
      case Enum.find_index(@alphabet, &(&1 == char)) do
        nil -> {:halt, :error}
        digit -> {:cont, {:ok, acc * 62 + digit}}
      end
    end)
  end

  ## Values

  @doc """
  The value of every token the theme sets: `%{shared: …, light: …, dark: …}`, each
  `%{token => css}`. `shared` are the tokens of `:root` that dark mode does not repeat.
  """
  @spec values(t()) :: %{shared: map(), light: map(), dark: map()}
  def values(%__MODULE__{} = theme) do
    %{shared: shared(theme), light: colours(theme, :light), dark: colours(theme, :dark)}
  end

  defp shared(theme) do
    style = Catalog.style(theme.style)

    elevations =
      style.elevations
      |> Enum.with_index(1)
      |> Map.new(fn {value, i} -> {"elevation-#{i}", value} end)

    Map.merge(elevations, %{
      "radius" => Catalog.radius(theme.radius) || style.radius,
      "density" => style.density,
      "border-width" => style.border,
      "motion" => Catalog.motion(theme.motion),
      "font-body" => Catalog.font_stack(theme.font),
      "font-heading" =>
        if(theme.heading == "same",
          do: "initial",
          else: heading_stack(theme.heading, theme.font)
        ),
      "menu-backdrop" =>
        if(theme.menu in ~w(translucent inverted-translucent),
          do: "blur(16px) saturate(1.4)",
          else: "none"
        )
    })
  end

  # The system's font for headings over another text font has to be named: `initial`
  # would take the text's.
  defp heading_stack("system", font) when font != "system",
    do: "ui-sans-serif, system-ui, sans-serif"

  defp heading_stack(heading, _font), do: Catalog.font_stack(heading)

  defp colours(theme, mode) do
    theme.base
    |> Catalog.greys(mode)
    |> Map.merge(status(mode))
    |> Map.merge(lines(theme, mode))
    |> Map.merge(accent(theme, mode))
    |> Map.merge(charts(theme, mode))
    |> Map.merge(for {{^mode, token}, hex} <- theme.own, into: %{}, do: {token, hex})
    |> Map.merge(menu(theme, mode))
  end

  # A style may draw its lines fainter than the base does.
  defp lines(theme, mode) do
    case Catalog.style(theme.style) do
      %{lines: %{^mode => {border, input}}} ->
        %{"border" => border, "input" => input, "sidebar-border" => border}

      _ ->
        %{}
    end
  end

  defp status(:light) do
    %{
      "destructive" => "oklch(0.577 0.245 27.325)",
      "success" => "oklch(0.527 0.154 150.069)",
      "success-foreground" => "oklch(0.985 0 0)",
      "warning" => "oklch(0.555 0.163 48.998)",
      "warning-foreground" => "oklch(0.985 0 0)",
      "info" => "oklch(0.546 0.245 262.881)",
      "info-foreground" => "oklch(0.985 0 0)",
      "link" => "var(--primary)"
    }
  end

  defp status(:dark) do
    %{
      "destructive" => "oklch(0.704 0.191 22.216)",
      "border" => "oklch(1 0 0 / 10%)",
      "input" => "oklch(1 0 0 / 15%)",
      "sidebar-primary" => "oklch(0.488 0.243 264.376)",
      "sidebar-border" => "oklch(1 0 0 / 10%)",
      "success" => "oklch(0.723 0.219 149.579)",
      "success-foreground" => "oklch(0.145 0 0)",
      "warning" => "oklch(0.828 0.189 84.429)",
      "warning-foreground" => "oklch(0.145 0 0)",
      "info" => "oklch(0.707 0.165 254.624)",
      "info-foreground" => "oklch(0.145 0 0)",
      "link" => "var(--primary)"
    }
  end

  defp accent(%{accent: id}, mode) do
    case {Catalog.accent(id), mode} do
      {nil, _} -> %{}
      {{light, _, _}, :light} -> on("oklch(0.985 0 0)", light)
      {{_, dark, text}, :dark} -> on(text, dark)
    end
  end

  defp on(text, colour) do
    %{
      "primary" => colour,
      "primary-foreground" => text,
      "ring" => colour,
      "sidebar-primary" => colour,
      "sidebar-primary-foreground" => text,
      "sidebar-ring" => colour
    }
  end

  defp charts(%{charts: id}, mode) do
    id
    |> Catalog.charts(mode)
    |> Enum.with_index(1)
    |> Map.new(fn {v, i} -> {"chart-#{i}", v} end)
  end

  # A menu takes the popover's colours, or the other mode's. Behind a translucent one may be
  # anything, so its quiet and red texts are stronger: they read over black and over white.
  defp menu(theme, mode) do
    inverted? = theme.menu in ~w(inverted inverted-translucent)
    clear? = theme.menu in ~w(translucent inverted-translucent)
    shade = if inverted?, do: other(mode), else: mode

    plain =
      if inverted? do
        greys = Catalog.greys(theme.base, shade)

        %{
          "menu" => greys["popover"],
          "menu-foreground" => greys["popover-foreground"],
          "menu-muted-foreground" => greys["muted-foreground"],
          "menu-accent" => greys["accent"],
          "menu-accent-foreground" => greys["accent-foreground"],
          "menu-accent-muted" => greys["muted-foreground"],
          "menu-destructive" => status(shade)["destructive"],
          "menu-border" => Map.get(greys, "border", status(shade)["border"])
        }
      else
        %{
          "menu" => "var(--popover)",
          "menu-foreground" => "var(--popover-foreground)",
          "menu-muted-foreground" => "var(--muted-foreground)",
          "menu-accent" => "var(--accent)",
          "menu-accent-foreground" => "var(--accent-foreground)",
          "menu-accent-muted" => "var(--muted-foreground)",
          "menu-destructive" => "var(--destructive)",
          "menu-border" => "var(--border)"
        }
      end

    plain
    |> Map.merge(if clear?, do: clear(theme, shade), else: %{})
    |> Map.merge(if theme.menu_accent == "bold", do: bold(theme, shade, inverted?), else: %{})
  end

  defp clear(theme, :light) do
    %{
      "menu" => with_alpha(Catalog.grey(theme.base, 1, 0), 86),
      "menu-muted-foreground" => Catalog.grey(theme.base, 0.43, 0.014),
      "menu-destructive" => "oklch(0.45 0.18 27.325)"
    }
  end

  defp clear(theme, :dark) do
    %{
      "menu" => with_alpha(Catalog.grey(theme.base, 0.205, 0.007), 86),
      "menu-muted-foreground" => Catalog.grey(theme.base, 0.78, 0.014),
      "menu-destructive" => "oklch(0.8 0.12 22.216)"
    }
  end

  defp with_alpha(colour, percent), do: String.replace_suffix(colour, ")", " / #{percent}%)")

  # An inverted menu takes the accent of the mode it looks like.
  defp bold(theme, shade, true) do
    greys = Catalog.greys(theme.base, shade)
    accent = accent(theme, shade)

    %{
      "menu-accent" => accent["primary"] || greys["primary"],
      "menu-accent-foreground" => accent["primary-foreground"] || greys["primary-foreground"],
      "menu-accent-muted" => accent["primary-foreground"] || greys["primary-foreground"]
    }
  end

  defp bold(_theme, _shade, false) do
    %{
      "menu-accent" => "var(--primary)",
      "menu-accent-foreground" => "var(--primary-foreground)",
      "menu-accent-muted" => "var(--primary-foreground)"
    }
  end

  defp other(:light), do: :dark
  defp other(:dark), do: :light

  @doc """
  The colours of one mode with every `var()` followed: `%{token => colour}`, in the form of
  `MojaUI.Theme.Color`.
  """
  @spec colours_of(t(), mode()) :: %{String.t() => Color.t()}
  def colours_of(%__MODULE__{} = theme, mode) do
    values = Map.fetch!(values(theme), mode)
    Map.new(values, fn {token, value} -> {token, follow(value, values)} end)
  end

  defp follow("var(--" <> rest, values),
    do: values |> Map.fetch!(String.replace_suffix(rest, ")", "")) |> follow(values)

  defp follow(value, _values), do: Color.parse!(value)

  ## Style sheets

  @doc """
  The theme as rules that go after `moja_ui.css`: every token it sets, for `:root`
  and for dark mode.
  """
  @spec css(t()) :: String.t()
  def css(%__MODULE__{} = theme) do
    values = values(theme)

    rule(":root", Map.merge(values.shared, values.light)) <>
      rule(".dark,\n[data-theme=\"dark\"]", values.dark)
  end

  defp rule(selector, values) do
    lines = values |> Enum.sort() |> Enum.map(fn {k, v} -> "  --#{k}: #{v};\n" end)
    IO.iodata_to_binary([selector, " {\n", lines, "}\n"])
  end

  @doc """
  The `@font-face` rules of the theme's fonts, `""` when it uses the system's.
  `url` turns a file name into its address. Latin, and the further Latin letters as a
  second file that a browser fetches only for a page that has them.
  """
  @spec font_css(t(), (String.t() -> String.t())) :: String.t()
  def font_css(%__MODULE__{} = theme, url \\ &("/fonts/" <> &1)) do
    theme
    |> fonts()
    |> Enum.flat_map(&faces/1)
    |> Enum.map_join("\n", fn {name, weights, file, range} ->
      """
      @font-face {
        font-family: "#{name}";
        font-style: normal;
        font-weight: #{weights};
        font-display: swap;
        src: url("#{url.(file)}") format("woff2");
        unicode-range: #{range};
      }
      """
    end)
  end

  @latin "U+0000-00FF, U+0131, U+0152-0153, U+02BB-02BC, U+02C6, U+02DA, U+02DC, U+0304, U+0308, " <>
           "U+0329, U+2000-206F, U+20AC, U+2122, U+2191, U+2193, U+2212, U+2215, U+FEFF, U+FFFD"
  @latin_ext "U+0100-02BA, U+02BD-02C5, U+02C7-02CC, U+02CE-02D7, U+02DD-02FF, U+0304, U+0308, " <>
               "U+0329, U+1D00-1DBF, U+1E00-1E9F, U+1EF2-1EFF, U+2020, U+20A0-20AB, U+20AD-20C0, " <>
               "U+2113, U+2C60-2C7F, U+A720-A7FF"

  defp faces(font) do
    [
      {font.name, font.weights, "#{font.id}-latin.woff2", @latin},
      {font.name, font.weights, "#{font.id}-latin-ext.woff2", @latin_ext}
    ]
  end

  @doc "The fonts to fetch for a theme: heading and text, without the system's."
  @spec fonts(t()) :: [map()]
  def fonts(%__MODULE__{} = theme) do
    [theme.heading, theme.font]
    |> Enum.reject(&(&1 in ["same", "system"]))
    |> Enum.uniq()
    |> Enum.map(&Catalog.font/1)
  end

  @doc "Where a font's two files come from: `[{file name, address of the npm package's file}]`."
  @spec font_files(map()) :: [{String.t(), String.t()}]
  def font_files(font) do
    for part <- ~w(latin latin-ext) do
      {"#{font.id}-#{part}.woff2",
       "https://cdn.jsdelivr.net/npm/@fontsource-variable/#{font.id}@#{font.version}/files/" <>
         "#{font.id}-#{part}-wght-normal.woff2"}
    end
  end
end
