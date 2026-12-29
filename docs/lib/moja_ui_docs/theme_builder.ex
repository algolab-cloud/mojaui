defmodule MojaUIDocs.ThemeBuilder do
  @moduledoc """
  The words of the theme builder: names for the fields and choices of
  `MojaUI.Theme`, and the texts under "Get code". The core package knows only ids.
  """
  use Gettext, backend: MojaUIDocs.Gettext

  alias MojaUI.Theme
  alias MojaUI.Theme.{Catalog, Stylesheet}

  @theme_file Path.expand("../../../priv/registry/theme/moja_ui.css", __DIR__)
  @external_resource @theme_file
  @theme_css File.read!(@theme_file)

  @doc "The fields in the panel, in groups that belong together."
  @spec groups() :: [[atom()]]
  def groups,
    do: [
      [:style, :radius],
      [:base, :accent, :charts],
      [:heading, :font],
      [:menu, :menu_accent],
      [:motion]
    ]

  @doc "A field's name."
  def field(:style), do: dgettext("docs", "Style")
  def field(:base), do: dgettext("docs", "Base colour")
  def field(:accent), do: dgettext("docs", "Theme colour")
  def field(:charts), do: dgettext("docs", "Chart colours")
  def field(:heading), do: dgettext("docs", "Heading font")
  def field(:font), do: dgettext("docs", "Text font")
  def field(:radius), do: dgettext("docs", "Corners")
  def field(:menu), do: dgettext("docs", "Menus")
  def field(:menu_accent), do: dgettext("docs", "Menu highlight")
  def field(:motion), do: dgettext("docs", "Movement")

  @doc "What a field is, in one sentence, over its choices."
  def about(:style), do: dgettext("docs", "Space, borders and shadows together.")
  def about(:base), do: dgettext("docs", "The tint in the greys.")
  def about(:accent), do: dgettext("docs", "Buttons, links and what is chosen.")

  def about(:charts),
    do: dgettext("docs", "Five colours, told apart by colour-blind readers too.")

  def about(:heading), do: dgettext("docs", "Titles of pages, cards and dialogs.")
  def about(:font), do: dgettext("docs", "All other text.")
  def about(:radius), do: dgettext("docs", "How round buttons, cards and dialogs are.")
  def about(:menu), do: dgettext("docs", "Menus and select lists.")
  def about(:menu_accent), do: dgettext("docs", "The item under the pointer or the keyboard.")

  def about(:motion),
    do:
      dgettext(
        "docs",
        "How long things take to move. Always none for a person who asks for less."
      )

  @doc "The name of a choice."
  def choice(:style, "standard"), do: dgettext("docs", "Standard")
  def choice(:style, "compact"), do: dgettext("docs", "Compact")
  def choice(:style, "roomy"), do: dgettext("docs", "Roomy")
  def choice(:style, "flat"), do: dgettext("docs", "Flat")
  def choice(:style, "raised"), do: dgettext("docs", "Raised")
  def choice(:style, "outlined"), do: dgettext("docs", "Outlined")
  def choice(:style, "sharp"), do: dgettext("docs", "Sharp")
  def choice(:style, "round"), do: dgettext("docs", "Round")
  def choice(:style, "calm"), do: dgettext("docs", "Calm")
  def choice(:radius, "style"), do: dgettext("docs", "As the style")
  def choice(:radius, "none"), do: dgettext("docs", "None")
  def choice(:radius, "small"), do: dgettext("docs", "Small")
  def choice(:radius, "medium"), do: dgettext("docs", "Medium")
  def choice(:radius, "large"), do: dgettext("docs", "Large")
  def choice(:base, "neutral"), do: dgettext("docs", "Neutral")
  def choice(:base, "stone"), do: dgettext("docs", "Stone")
  def choice(:base, "zinc"), do: dgettext("docs", "Zinc")
  def choice(:base, "slate"), do: dgettext("docs", "Slate")
  def choice(:base, "olive"), do: dgettext("docs", "Olive")
  def choice(:base, "sage"), do: dgettext("docs", "Sage")
  def choice(:base, "mauve"), do: dgettext("docs", "Mauve")
  def choice(:base, "sand"), do: dgettext("docs", "Sand")
  def choice(:accent, "base"), do: dgettext("docs", "As the base")
  def choice(:charts, "standard"), do: dgettext("docs", "Standard")
  def choice(field, id) when field in [:accent, :charts], do: hue(id)
  def choice(:heading, "same"), do: dgettext("docs", "As the text")
  def choice(field, "system") when field in [:heading, :font], do: dgettext("docs", "System font")
  def choice(field, id) when field in [:heading, :font], do: Catalog.font(id).name
  def choice(:menu, "solid"), do: dgettext("docs", "Solid")
  def choice(:menu, "translucent"), do: dgettext("docs", "Translucent")
  def choice(:menu, "inverted"), do: dgettext("docs", "Inverted")
  def choice(:menu, "inverted-translucent"), do: dgettext("docs", "Inverted, translucent")
  def choice(:menu_accent, "subtle"), do: dgettext("docs", "Quiet")
  def choice(:menu_accent, "bold"), do: dgettext("docs", "Theme colour")
  def choice(:motion, "standard"), do: dgettext("docs", "Standard")
  def choice(:motion, "none"), do: dgettext("docs", "None")
  def choice(:motion, "quick"), do: dgettext("docs", "Quick")
  def choice(:motion, "slow"), do: dgettext("docs", "Slow")

  defp hue("red"), do: dgettext("docs", "Red")
  defp hue("orange"), do: dgettext("docs", "Orange")
  defp hue("amber"), do: dgettext("docs", "Amber")
  defp hue("yellow"), do: dgettext("docs", "Yellow")
  defp hue("lime"), do: dgettext("docs", "Lime")
  defp hue("green"), do: dgettext("docs", "Green")
  defp hue("emerald"), do: dgettext("docs", "Emerald")
  defp hue("teal"), do: dgettext("docs", "Teal")
  defp hue("cyan"), do: dgettext("docs", "Cyan")
  defp hue("sky"), do: dgettext("docs", "Sky")
  defp hue("blue"), do: dgettext("docs", "Blue")
  defp hue("indigo"), do: dgettext("docs", "Indigo")
  defp hue("violet"), do: dgettext("docs", "Violet")
  defp hue("purple"), do: dgettext("docs", "Purple")
  defp hue("fuchsia"), do: dgettext("docs", "Fuchsia")
  defp hue("pink"), do: dgettext("docs", "Pink")
  defp hue("rose"), do: dgettext("docs", "Rose")

  @doc "The tokens a person can colour, in named groups."
  @spec token_groups() :: [{String.t(), [String.t()]}]
  def token_groups do
    [
      {dgettext("docs", "Page"),
       ~w(background foreground muted muted-foreground border input ring)},
      {dgettext("docs", "Theme colour"),
       ~w(primary primary-foreground secondary secondary-foreground accent accent-foreground link)},
      {dgettext("docs", "Cards and popovers"),
       ~w(card card-foreground popover popover-foreground)},
      {dgettext("docs", "Status"),
       ~w(destructive success success-foreground warning warning-foreground info info-foreground)},
      {dgettext("docs", "Chart colours"), ~w(chart-1 chart-2 chart-3 chart-4 chart-5)},
      {dgettext("docs", "Sidebar"),
       ~w(sidebar sidebar-foreground sidebar-primary sidebar-primary-foreground
          sidebar-accent sidebar-accent-foreground sidebar-border sidebar-ring)}
    ]
  end

  @doc "The whole theme file with a theme's values."
  @spec file(Theme.t()) :: String.t()
  def file(theme) do
    {:ok, css, []} = Stylesheet.put(@theme_css, Stylesheet.values(theme))
    css
  end

  @doc "What to run in a new app."
  @spec new_app(String.t()) :: String.t()
  def new_app(code), do: "mix moja_ui.init --preset #{code}"

  @doc "What to run in an app that has mojaui."
  @spec existing_app(String.t()) :: String.t()
  def existing_app(code), do: "mix moja_ui.theme #{code}"

  @doc """
  The choices of a field in the order they are shown: `[{kind, heading, values}]`. Only fonts
  have kinds; the choices that name no font come first, without a heading. In the other
  fields the shipped choice comes first: the order in the catalogue belongs to the codes.
  """
  @spec option_groups(atom()) :: [{String.t() | nil, String.t() | nil, [String.t()]}]
  def option_groups(field) when field in [:heading, :font] do
    {plain, fonts} = Enum.split_with(Theme.options(field), &(&1 in ~w(same system)))
    kinds = Enum.group_by(fonts, &Catalog.font(&1).kind)

    [
      {nil, nil, plain},
      {"sans", dgettext("docs", "Sans serif"), kinds["sans"]},
      {"serif", dgettext("docs", "Serif"), kinds["serif"]},
      {"mono", dgettext("docs", "Monospace"), kinds["mono"]}
    ]
  end

  def option_groups(field) do
    shipped = Map.fetch!(%Theme{}, field)
    [{nil, nil, [shipped | List.delete(Theme.options(field), shipped)]}]
  end

  @doc "The commands that fetch a theme's font files."
  @spec font_commands(Theme.t()) :: String.t()
  def font_commands(theme) do
    files = theme |> Theme.fonts() |> Enum.flat_map(&Theme.font_files/1)

    Enum.map_join([{nil, nil} | files], "\n", fn
      {nil, nil} -> "mkdir -p priv/static/fonts"
      {file, url} -> "curl -fL -o priv/static/fonts/#{file} \\\n  #{url}"
    end)
  end

  @doc """
  A task for an AI tool, in English whatever the page's language: it names files and commands,
  and says what must be true at the end.
  """
  @spec prompt(Theme.t(), String.t()) :: String.t()
  def prompt(theme, code) do
    fonts =
      case Theme.fonts(theme) do
        [] ->
          ""

        fonts ->
          """

          The theme uses #{Enum.map_join(fonts, " and ", & &1.name)} (SIL Open Font License). The task prints
          the commands that fetch the files into priv/static/fonts and the @font-face rules for
          assets/css/app.css. Do both. Do not load fonts from another server.
          """
      end

    """
    Apply a mojaui theme to this Phoenix app. The preset code is #{code}.

    1. Look for assets/css/moja_ui.css.
       - It is not there: run `mix moja_ui.init --preset #{code}` and do the steps it prints.
       - It is there: run `mix moja_ui.theme #{code} --dry-run` first. It lists the values
         edited by hand. Show me that list and ask before you use --replace-edits.
         Then run `mix moja_ui.theme #{code} --yes`.
    2. Change nothing else in moja_ui.css, and never rename a token.
    3. In templates use the tokens' utilities (bg-primary, text-muted-foreground, rounded-md),
       not fixed colours or lengths.
    #{fonts}
    Done means: `mix compile --warnings-as-errors` and `mix assets.build` pass, and the pages show
    the theme in light and in dark mode.
    """
  end
end
