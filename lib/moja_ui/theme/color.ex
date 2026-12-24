defmodule MojaUI.Theme.Color do
  @moduledoc """
  Colours as the theme needs them: reading CSS, hex in both directions, WCAG
  contrast, one colour over another, and the nearest colour that passes.

  A colour is `{red, green, blue, alpha}`, each `0.0..1.0`, in sRGB as written
  (not linear). An `oklch()` outside sRGB is clipped to it.
  """

  @type t :: {float(), float(), float(), float()}

  @doc """
  Reads `#rgb`, `#rrggbb`, `oklch(L C H)` or `oklch(L C H / A)`, where `L` and
  `A` may be percentages and `H` may end in `deg`. Anything else is `:error`.
  """
  @spec parse(term()) :: {:ok, t()} | :error
  def parse(text) when is_binary(text) and byte_size(text) <= 80 do
    case text |> String.trim() |> String.downcase() do
      "#" <> hex -> parse_hex(hex)
      "oklch(" <> rest -> parse_oklch(rest)
      hex when byte_size(hex) == 6 -> parse_hex(hex)
      _ -> :error
    end
  end

  def parse(_), do: :error

  @doc "Like `parse/1`, but raises `ArgumentError`."
  @spec parse!(String.t()) :: t()
  def parse!(text) do
    case parse(text) do
      {:ok, colour} -> colour
      :error -> raise ArgumentError, "not a colour: #{inspect(text)}"
    end
  end

  defp parse_hex(<<r, g, b>>), do: parse_hex(<<r, r, g, g, b, b>>)

  defp parse_hex(<<_::binary-size(6)>> = hex) do
    case Base.decode16(hex, case: :lower) do
      {:ok, <<r, g, b>>} -> {:ok, {r / 255, g / 255, b / 255, 1.0}}
      :error -> :error
    end
  end

  defp parse_hex(_), do: :error

  @number "([+-]?(?:\\d+\\.?\\d*|\\.\\d+))"
  @oklch Regex.compile!(
           "\\A\\s*#{@number}(%?)\\s+#{@number}\\s+#{@number}(?:deg)?" <>
             "(?:\\s*/\\s*#{@number}(%?))?\\s*\\)\\z"
         )
         |> Regex.source()

  defp parse_oklch(rest) do
    with [_, l, l_unit, c, h | alpha] <- Regex.run(Regex.compile!(@oklch), rest),
         lightness = share(l, l_unit),
         chroma = number(c),
         opacity = opacity(alpha),
         true <- lightness >= 0 and lightness <= 1 and chroma >= 0 and chroma <= 0.5,
         true <- opacity >= 0 and opacity <= 1 do
      {r, g, b} = from_oklch({lightness, chroma, number(h)})
      {:ok, {r, g, b, opacity}}
    else
      _ -> :error
    end
  end

  defp opacity([]), do: 1.0
  defp opacity([alpha, unit]), do: share(alpha, unit)
  defp opacity([alpha]), do: number(alpha)

  defp share(text, "%"), do: number(text) / 100
  defp share(text, _), do: number(text)

  defp number(text) do
    text = String.replace_prefix(text, "+", "")

    {value, _} =
      case text do
        "." <> _ -> Float.parse("0" <> text)
        "-." <> rest -> Float.parse("-0." <> rest)
        _ -> Float.parse(text)
      end

    value
  end

  @doc "The colour as `#rrggbb`, without its alpha."
  @spec to_hex(t()) :: String.t()
  def to_hex({r, g, b, _}) do
    bytes = for v <- [r, g, b], into: <<>>, do: <<round(v * 255)>>
    "#" <> Base.encode16(bytes, case: :lower)
  end

  @doc "The colour as `oklch(L C H)`, or with its alpha when it is not opaque."
  @spec to_oklch(t()) :: String.t()
  def to_oklch({_, _, _, alpha} = colour) do
    {l, c, h} = oklch(colour)
    # A grey has no hue; what is left is rounding.
    {c, h} = if c < 0.0015, do: {0.0, 0.0}, else: {c, h}
    body = Enum.join([short(l, 3), short(c, 3), short(h, 1)], " ")
    if alpha == 1.0, do: "oklch(#{body})", else: "oklch(#{body} / #{round(alpha * 100)}%)"
  end

  defp short(value, digits) do
    value
    |> :erlang.float_to_binary([:compact, decimals: digits])
    |> String.replace_suffix(".0", "")
  end

  @doc "Lightness, chroma and hue (in degrees)."
  @spec oklch(t()) :: {float(), float(), float()}
  def oklch(colour) do
    {l, a, b} = oklab(colour)
    hue = :math.atan2(b, a) * 180 / :math.pi()
    {l, :math.sqrt(a * a + b * b), if(hue < 0, do: hue + 360, else: hue)}
  end

  @doc "Whether an OKLCH colour can be shown in sRGB without clipping."
  @spec in_gamut?({float(), float(), float()}) :: boolean()
  def in_gamut?(lch) do
    {r, g, b} = linear_from_oklch(lch)
    Enum.all?([r, g, b], &(&1 >= -0.0005 and &1 <= 1.0005))
  end

  defp from_oklch(lch) do
    {r, g, b} = linear_from_oklch(lch)
    {encode(clamp(r)), encode(clamp(g)), encode(clamp(b))}
  end

  defp linear_from_oklch({l, c, h}) do
    a = c * :math.cos(h * :math.pi() / 180)
    b = c * :math.sin(h * :math.pi() / 180)
    long = :math.pow(l + 0.3963377774 * a + 0.2158037573 * b, 3)
    medium = :math.pow(l - 0.1055613458 * a - 0.0638541728 * b, 3)
    short = :math.pow(l - 0.0894841775 * a - 1.291485548 * b, 3)

    {4.0767416621 * long - 3.3077115913 * medium + 0.2309699292 * short,
     -1.2684380046 * long + 2.6097574011 * medium - 0.3413193965 * short,
     -0.0041960863 * long - 0.7034186147 * medium + 1.707614701 * short}
  end

  @doc "The OKLab coordinates, where distance is close to what an eye sees."
  @spec oklab(t()) :: {float(), float(), float()}
  def oklab({r, g, b, _}) do
    {r, g, b} = {decode(r), decode(g), decode(b)}
    long = cube_root(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
    medium = cube_root(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
    short = cube_root(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)

    {0.2104542553 * long + 0.793617785 * medium - 0.0040720468 * short,
     1.9779984951 * long - 2.428592205 * medium + 0.4505937099 * short,
     0.0259040371 * long + 0.7827717662 * medium - 0.808675766 * short}
  end

  @doc "How far apart two colours look: the OKLab distance times 100."
  @spec distance(t(), t()) :: float()
  def distance(one, two) do
    {l1, a1, b1} = oklab(one)
    {l2, a2, b2} = oklab(two)

    100 *
      :math.sqrt(:math.pow(l1 - l2, 2) + :math.pow(a1 - a2, 2) + :math.pow(b1 - b2, 2))
  end

  @doc "`top` with `alpha` (times its own) laid over an opaque `under`, as a browser does it."
  @spec over(t(), float(), t()) :: t()
  def over({r, g, b, own}, alpha \\ 1.0, {ur, ug, ub, _}) do
    a = own * alpha
    mix = fn top, below -> a * top + (1 - a) * below end
    {mix.(r, ur), mix.(g, ug), mix.(b, ub), 1.0}
  end

  @doc "The WCAG 2 contrast ratio of two opaque colours, `1.0..21.0`."
  @spec contrast(t(), t()) :: float()
  def contrast(one, two) do
    [low, high] = Enum.sort([luminance(one), luminance(two)])
    (high + 0.05) / (low + 0.05)
  end

  @doc "The WCAG 2 relative luminance."
  @spec luminance(t()) :: float()
  def luminance({r, g, b, _}),
    do: 0.2126 * decode(r) + 0.7152 * decode(g) + 0.0722 * decode(b)

  @doc """
  The colour nearest to `colour`, of the same hue, for which `passes?` holds, or
  `nil`. It is tried as the hex value it will be written as, so what is offered
  is what was checked.
  """
  @spec nearest(t(), (t() -> boolean())) :: t() | nil
  def nearest(colour, passes?) do
    {l, c, h} = oklch(colour)

    0..200
    |> Enum.map(fn step ->
      lightness = step / 200
      candidate = parse!(to_hex(put_alpha(from_oklch({lightness, fit(lightness, c, h), h}))))
      {distance(colour, candidate), candidate, abs(lightness - l)}
    end)
    |> Enum.sort()
    |> Enum.find_value(fn {_, candidate, _} -> if passes?.(candidate), do: candidate end)
  end

  defp put_alpha({r, g, b}), do: {r, g, b, 1.0}

  # The most chroma, up to `c`, that this lightness and hue can show.
  defp fit(_l, c, _h) when c <= 0.002, do: c
  defp fit(l, c, h), do: if(in_gamut?({l, c, h}), do: c, else: fit(l, c * 0.94, h))

  defp encode(v) when v <= 0.0031308, do: 12.92 * v
  defp encode(v), do: 1.055 * :math.pow(v, 1 / 2.4) - 0.055

  defp decode(v) when v <= 0.04045, do: v / 12.92
  defp decode(v), do: :math.pow((v + 0.055) / 1.055, 2.4)

  defp cube_root(v) when v <= 0, do: 0.0
  defp cube_root(v), do: :math.pow(v, 1 / 3)

  defp clamp(v), do: v |> max(0.0) |> min(1.0)
end
