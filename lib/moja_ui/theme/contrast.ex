defmodule MojaUI.Theme.Contrast do
  @moduledoc """
  The colour pairs the components make, checked in light and dark.

  Text needs 4.5:1 (WCAG 1.4.3); what shows a control, its state or its focus,
  and a chart's colours, need 3:1 (WCAG 1.4.11). A pair names tokens as the
  components use them, tints included: `bg-primary/90` under
  `text-primary-foreground` is a pair of its own.

  Not checked, as in `docs/decisions/Q2-control-contrast.md`: the outline of a text
  field, dividers, and anything disabled. Nor is the red of a destructive menu item on its
  own tint while it is highlighted: as shipped that is 3.99:1 in light
  (`docs/decisions/M4-09-theme-presets.md`).
  """

  alias MojaUI.Theme
  alias MojaUI.Theme.Color

  @text 4.5
  @shape 3.0

  # {text or shape, what it lies on}. `{token, alpha}` is a tint; a surface is a list
  # from the top down, or one token.
  @text_pairs [
                {"foreground", "background"},
                {"card-foreground", "card"},
                {"popover-foreground", "popover"},
                {"foreground", "muted"},
                {{"foreground", 0.6}, "muted"},
                {"secondary-foreground", "secondary"},
                {"accent-foreground", "accent"},
                {"muted-foreground", "background"},
                {"muted-foreground", "card"},
                {"muted-foreground", "popover"},
                {"muted-foreground", "muted"},
                {"muted-foreground", "accent"},
                {"primary-foreground", "primary"},
                {"primary-foreground", [{"primary", 0.9}, "background"]},
                {"primary-foreground", [{"primary", 0.8}, "background"]},
                {"primary", "background"},
                {"primary", "card"},
                {"link", "background"},
                {"link", "card"},
                {"destructive", "background"},
                {"destructive", "card"},
                {"destructive", "popover"},
                {"success", "background"},
                {"success", "card"},
                {"success", "popover"},
                {"success-foreground", "success"},
                {"warning", "background"},
                {"warning", "card"},
                {"warning", "popover"},
                {"warning-foreground", "warning"},
                {"info", "background"},
                {"info", "card"},
                {"info", "popover"},
                {"info-foreground", "info"},
                {"background", "foreground"},
                {"sidebar-foreground", "sidebar"},
                {{"sidebar-foreground", 0.7}, "sidebar"},
                {"sidebar-accent-foreground", "sidebar-accent"},
                {"sidebar-primary-foreground", "sidebar-primary"},
                {"menu-foreground", "menu"},
                {"menu-muted-foreground", "menu"},
                {"menu-accent-foreground", "menu-accent"},
                {"menu-accent-muted", "menu-accent"},
                {"menu-destructive", "menu"}
              ]
              |> Enum.map(fn {top, under} -> {top, under, @text} end)

  @surfaces ~w(background card popover muted accent)

  @shape_pairs for(
                 top <- ["muted-foreground", "ring"],
                 under <- @surfaces,
                 do: {top, under, @shape}
               ) ++
                 [{"primary", "muted", @shape}, {"sidebar-ring", "sidebar", @shape}] ++
                 for(
                   n <- 1..5,
                   under <- ~w(background card),
                   do: {"chart-#{n}", under, @shape}
                 )

  @type pair :: %{
          mode: Theme.mode(),
          text: String.t() | {String.t(), float()},
          on: String.t() | list(),
          kind: :text | :shape,
          needs: float(),
          ratio: float(),
          pass?: boolean()
        }

  @doc "Every pair of a theme in both modes, light first."
  @spec pairs(Theme.t()) :: [pair()]
  def pairs(%Theme{} = theme) do
    for mode <- [:light, :dark], pair <- pairs(theme, mode), do: pair
  end

  @doc "Every pair of a theme in one mode."
  @spec pairs(Theme.t(), Theme.mode()) :: [pair()]
  def pairs(%Theme{} = theme, mode) do
    colours = Theme.colours_of(theme, mode)

    for {text, on, needs} <- rules(mode) do
      ratio = ratio(colours, text, on)

      %{
        mode: mode,
        text: text,
        on: on,
        kind: if(needs == @text, do: :text, else: :shape),
        needs: needs,
        ratio: ratio,
        pass?: ratio >= needs
      }
    end
  end

  @doc "The pairs that do not pass."
  @spec failures(Theme.t()) :: [pair()]
  def failures(theme), do: theme |> pairs() |> Enum.reject(& &1.pass?)

  # White on the filled red is `text-white`, not a token; the red is thinner in dark.
  # The track of a switch that is off is a tint of the quiet text.
  defp rules(mode) do
    {red, off} =
      if mode == :light,
        do: {["destructive"], 0.8},
        else: {[{"destructive", 0.6}, "background"], 0.65}

    @text_pairs ++
      [{"white", red, @text}] ++
      @shape_pairs ++ for under <- @surfaces, do: {{"muted-foreground", off}, under, @shape}
  end

  @doc """
  The nearest colour that makes a failing pair pass, for the token that is
  easiest to move: `{token, "#rrggbb"}`, or `nil` when neither side alone can.

  Where one colour can mend every failing pair the token is in, that one is offered, so
  one step is enough. Otherwise it is one that makes no pair fail that passed before.
  """
  @spec suggest(Theme.t(), pair()) :: {String.t(), String.t()} | nil
  def suggest(%Theme{} = theme, %{mode: mode} = pair) do
    colours = Theme.colours_of(theme, mode)
    values = Map.fetch!(Theme.values(theme), mode)
    rules = for {text, on, needs} <- rules(mode), do: {text, on, needs, ratio(colours, text, on)}

    [token_of(pair.text), pair.on |> List.wrap() |> hd() |> token_of()]
    |> Enum.map(&source(&1, values))
    |> Enum.filter(&(&1 in Theme.colour_tokens()))
    |> Enum.uniq()
    |> Enum.flat_map(fn token ->
      start = colours[token]
      sharing = for {name, _} <- values, source(name, values) == token, do: name

      mine =
        Enum.filter(rules, fn {text, on, _, _} ->
          Enum.any?([text | List.wrap(on)], &(token_of(&1) in sharing))
        end)

      nearest = fn allowed? ->
        Color.nearest(start, fn candidate ->
          tried = Enum.reduce(sharing, colours, &Map.put(&2, &1, candidate))

          ratio(tried, pair.text, pair.on) >= pair.needs and
            Enum.all?(mine, fn {text, on, needs, before} ->
              ratio(tried, text, on) >= needs or allowed?.(before < needs)
            end)
        end)
      end

      # All of the token's pairs first; else those that failed may go on failing.
      all = nearest.(fn _failed -> false end)
      found = all || nearest.(& &1)

      if found,
        do: [{if(all, do: 0, else: 1), Color.distance(start, found), token, Color.to_hex(found)}],
        else: []
    end)
    |> Enum.sort()
    |> case do
      [{_, _, token, hex} | _] -> {token, hex}
      [] -> nil
    end
  end

  defp token_of({token, _alpha}), do: token
  defp token_of(token), do: token

  # The token a value comes from, through `var()`.
  defp source(token, values) do
    case values[token] do
      "var(--" <> rest -> rest |> String.replace_suffix(")", "") |> source(values)
      _ -> token
    end
  end

  # A surface with its own alpha (a translucent menu) may lie over anything: the worse of
  # black and white counts.
  defp ratio(colours, text, on) do
    [{1.0, 1.0, 1.0, 1.0}, {0.0, 0.0, 0.0, 1.0}]
    |> Enum.map(fn behind ->
      surface =
        on |> List.wrap() |> Enum.reverse() |> Enum.reduce(behind, &lay(&1, &2, colours))

      Color.contrast(lay(text, surface, colours), surface)
    end)
    |> Enum.min()
  end

  defp lay("white", _under, _colours), do: {1.0, 1.0, 1.0, 1.0}
  defp lay({token, alpha}, under, colours), do: Color.over(colours[token], alpha, under)
  defp lay(token, under, colours), do: Color.over(colours[token], 1.0, under)
end
