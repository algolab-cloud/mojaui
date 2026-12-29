defmodule MojaUI.Theme.Catalog do
  @moduledoc """
  The ready-made choices of a theme and their values.

  **Every list is append-only.** A preset code holds the position of a choice in
  its list, so a choice that moved, or a value that changed, would change themes
  people have already saved. `moja_ui.css` ships with `%MojaUI.Theme{}`: the first
  choice of each list, and the style "calm". "standard" is shadcn/ui's new-york v4.

  The accents and chart sets were found by `scripts/theme-palettes.mjs`.
  `test/moja_ui/theme_catalog_test.exs` proves that every combination passes the
  rules of `MojaUI.Theme.Contrast`; see `docs/decisions/M4-09-theme-presets.md`.
  """

  ## Styles: space, borders, shadows and the corner that goes with them

  @flat List.duplicate("0 0 0 0 transparent", 4)
  @usual [
    "0 1px 2px 0 rgb(0 0 0 / 0.05)",
    "0 1px 3px 0 rgb(0 0 0 / 0.1), 0 1px 2px -1px rgb(0 0 0 / 0.1)",
    "0 4px 6px -1px rgb(0 0 0 / 0.1), 0 2px 4px -2px rgb(0 0 0 / 0.1)",
    "0 10px 15px -3px rgb(0 0 0 / 0.1), 0 4px 6px -4px rgb(0 0 0 / 0.1)"
  ]
  @soft [
    "0 1px 2px 0 rgb(0 0 0 / 0.04)",
    "0 2px 8px -2px rgb(0 0 0 / 0.08), 0 1px 2px 0 rgb(0 0 0 / 0.04)",
    "0 8px 24px -6px rgb(0 0 0 / 0.14), 0 2px 6px -2px rgb(0 0 0 / 0.06)",
    "0 20px 48px -12px rgb(0 0 0 / 0.22), 0 4px 12px -4px rgb(0 0 0 / 0.08)"
  ]
  @deep [
    "0 1px 2px 0 rgb(0 0 0 / 0.12), 0 1px 1px 0 rgb(0 0 0 / 0.06)",
    "0 6px 16px -4px rgb(0 0 0 / 0.16), 0 2px 4px -1px rgb(0 0 0 / 0.1)",
    "0 14px 32px -8px rgb(0 0 0 / 0.26), 0 4px 10px -3px rgb(0 0 0 / 0.14)",
    "0 28px 60px -14px rgb(0 0 0 / 0.36), 0 8px 18px -6px rgb(0 0 0 / 0.18)"
  ]
  @faint [
    "0 0 0 0 transparent",
    "0 1px 2px 0 rgb(0 0 0 / 0.03)",
    "0 6px 20px -8px rgb(0 0 0 / 0.1)",
    "0 16px 40px -16px rgb(0 0 0 / 0.16)"
  ]
  @hard [
    "1px 1px 0 0 rgb(0 0 0 / 0.14)",
    "2px 2px 0 0 rgb(0 0 0 / 0.12)",
    "3px 3px 0 0 rgb(0 0 0 / 0.16)",
    "5px 5px 0 0 rgb(0 0 0 / 0.2)"
  ]

  @styles [
    {"standard", %{radius: "0.625rem", density: "0.25rem", border: "1px", elevations: @usual}},
    {"compact", %{radius: "0.5rem", density: "0.225rem", border: "1px", elevations: @usual}},
    {"roomy", %{radius: "0.75rem", density: "0.275rem", border: "1px", elevations: @soft}},
    {"flat", %{radius: "0.5rem", density: "0.25rem", border: "1px", elevations: @flat}},
    {"raised", %{radius: "0.75rem", density: "0.25rem", border: "1px", elevations: @deep}},
    {"outlined", %{radius: "0.375rem", density: "0.25rem", border: "2px", elevations: @flat}},
    {"sharp", %{radius: "0rem", density: "0.2375rem", border: "1px", elevations: @hard}},
    {"round", %{radius: "1.375rem", density: "0.2625rem", border: "1px", elevations: @soft}},
    {"calm",
     %{
       radius: "0.875rem",
       density: "0.25rem",
       border: "1px",
       elevations: @faint,
       lines: %{
         light: {"oklch(0.145 0 0 / 8%)", "oklch(0.145 0 0 / 14%)"},
         dark: {"oklch(1 0 0 / 7%)", "oklch(1 0 0 / 13%)"}
       }
     }}
  ]

  ## Radius. "style" is the style's own.

  @radii [
    {"style", nil},
    {"none", "0rem"},
    {"small", "0.375rem"},
    {"medium", "0.625rem"},
    {"large", "0.875rem"}
  ]

  ## Base colours: the greys, as a hue and how much of it

  @bases [
    {"neutral", {0, 0}},
    {"stone", {60, 0.9}},
    {"zinc", {286, 0.8}},
    {"slate", {257, 2.0}},
    {"olive", {112, 1.2}},
    {"sage", {158, 1.1}},
    {"mauve", {325, 1.2}},
    {"sand", {82, 1.8}}
  ]

  ## Accents: `{name, light, dark, the text on it in dark}`. "base" is the base's own.

  @accents [
    {"base", nil, nil, nil},
    {"red", "oklch(0.51 0.202 27)", "oklch(0.705 0.18 27)", "oklch(0.16 0.02 27)"},
    {"orange", "oklch(0.455 0.126 45)", "oklch(0.7 0.194 45)", "oklch(0.16 0.02 45)"},
    {"amber", "oklch(0.44 0.095 65)", "oklch(0.8 0.145 65)", "oklch(0.16 0.02 65)"},
    {"yellow", "oklch(0.43 0.085 90)", "oklch(0.85 0.167 90)", "oklch(0.16 0.02 90)"},
    {"lime", "oklch(0.42 0.103 125)", "oklch(0.82 0.194 125)", "oklch(0.16 0.02 125)"},
    {"green", "oklch(0.425 0.118 148)", "oklch(0.77 0.194 148)", "oklch(0.16 0.02 148)"},
    {"emerald", "oklch(0.425 0.089 162)", "oklch(0.76 0.161 162)", "oklch(0.16 0.02 162)"},
    {"teal", "oklch(0.425 0.072 184)", "oklch(0.76 0.13 184)", "oklch(0.16 0.02 184)"},
    {"cyan", "oklch(0.43 0.074 215)", "oklch(0.77 0.132 215)", "oklch(0.16 0.02 215)"},
    {"sky", "oklch(0.435 0.093 238)", "oklch(0.7 0.149 238)", "oklch(0.16 0.02 238)"},
    {"blue", "oklch(0.455 0.18 260)", "oklch(0.7 0.151 260)", "oklch(0.16 0.02 260)"},
    {"indigo", "oklch(0.475 0.242 277)", "oklch(0.7 0.153 277)", "oklch(0.16 0.02 277)"},
    {"violet", "oklch(0.485 0.242 292)", "oklch(0.7 0.167 292)", "oklch(0.16 0.02 292)"},
    {"purple", "oklch(0.5 0.242 306)", "oklch(0.7 0.194 306)", "oklch(0.16 0.02 306)"},
    {"fuchsia", "oklch(0.505 0.231 324)", "oklch(0.705 0.194 324)", "oklch(0.16 0.02 324)"},
    {"pink", "oklch(0.505 0.204 350)", "oklch(0.705 0.194 350)", "oklch(0.16 0.02 350)"},
    {"rose", "oklch(0.505 0.196 14)", "oklch(0.705 0.184 14)", "oklch(0.16 0.02 14)"}
  ]

  ## Chart sets: `{name, light, dark}`. Each leads with its hue.

  @chart_sets [
    {"standard",
     [
       "oklch(0.45 0.18 260)",
       "oklch(0.65 0.16 55)",
       "oklch(0.625 0.11 185)",
       "oklch(0.45 0.19 345)",
       "oklch(0.675 0.2 300)"
     ],
     [
       "oklch(0.525 0.21 260)",
       "oklch(0.65 0.16 55)",
       "oklch(0.675 0.13 170)",
       "oklch(0.55 0.21 350)",
       "oklch(0.69 0.18 300)"
     ]},
    {"red",
     [
       "oklch(0.449 0.182 26.4)",
       "oklch(0.644 0.122 172)",
       "oklch(0.484 0.241 267.4)",
       "oklch(0.657 0.155 59)",
       "oklch(0.374 0.172 315.5)"
     ],
     [
       "oklch(0.612 0.246 22.5)",
       "oklch(0.851 0.189 160)",
       "oklch(0.536 0.246 265.4)",
       "oklch(0.758 0.174 62.2)",
       "oklch(0.569 0.175 327.5)"
     ]},
    {"orange",
     [
       "oklch(0.501 0.153 41.5)",
       "oklch(0.65 0.128 229)",
       "oklch(0.45 0.17 261)",
       "oklch(0.634 0.143 116.7)",
       "oklch(0.385 0.171 335.3)"
     ],
     [
       "oklch(0.677 0.173 40.9)",
       "oklch(0.77 0.149 228.7)",
       "oklch(0.57 0.17 261)",
       "oklch(0.831 0.176 104.7)",
       "oklch(0.539 0.19 347.3)"
     ]},
    {"amber",
     [
       "oklch(0.468 0.106 63.9)",
       "oklch(0.652 0.174 249)",
       "oklch(0.394 0.192 272.5)",
       "oklch(0.644 0.148 118.5)",
       "oklch(0.552 0.21 358)"
     ],
     [
       "oklch(0.563 0.134 58.9)",
       "oklch(0.728 0.16 237.8)",
       "oklch(0.534 0.192 272.5)",
       "oklch(0.843 0.182 130.5)",
       "oklch(0.672 0.21 358)"
     ]},
    {"yellow",
     [
       "oklch(0.464 0.091 87)",
       "oklch(0.584 0.216 274)",
       "oklch(0.364 0.172 308.5)",
       "oklch(0.65 0.156 122)",
       "oklch(0.557 0.173 353.6)"
     ],
     [
       "oklch(0.655 0.134 89.1)",
       "oklch(0.656 0.173 262)",
       "oklch(0.536 0.18 320.5)",
       "oklch(0.848 0.179 116.4)",
       "oklch(0.72 0.19 358)"
     ]},
    {"lime",
     [
       "oklch(0.621 0.146 120)",
       "oklch(0.546 0.25 272.4)",
       "oklch(0.388 0.181 306)",
       "oklch(0.653 0.123 233.6)",
       "oklch(0.517 0.177 13)"
     ],
     [
       "oklch(0.766 0.179 118.2)",
       "oklch(0.657 0.182 260.4)",
       "oklch(0.54 0.179 318)",
       "oklch(0.833 0.117 221.6)",
       "oklch(0.642 0.189 25)"
     ]},
    {"green",
     [
       "oklch(0.529 0.172 143.8)",
       "oklch(0.49 0.265 291.4)",
       "oklch(0.569 0.193 339.5)",
       "oklch(0.647 0.177 260)",
       "oklch(0.396 0.135 36)"
     ],
     [
       "oklch(0.668 0.201 143.5)",
       "oklch(0.61 0.231 291.4)",
       "oklch(0.686 0.203 351.5)",
       "oklch(0.776 0.112 269.7)",
       "oklch(0.531 0.151 38.7)"
     ]},
    {"emerald",
     [
       "oklch(0.569 0.122 162.1)",
       "oklch(0.5 0.226 282.9)",
       "oklch(0.446 0.19 342.6)",
       "oklch(0.657 0.181 252.7)",
       "oklch(0.439 0.086 82.8)"
     ],
     [
       "oklch(0.705 0.158 160)",
       "oklch(0.61 0.213 276.8)",
       "oklch(0.566 0.19 342.6)",
       "oklch(0.825 0.087 262)",
       "oklch(0.556 0.114 93.8)"
     ]},
    {"teal",
     [
       "oklch(0.519 0.092 180.4)",
       "oklch(0.62 0.17 328)",
       "oklch(0.44 0.171 25.3)",
       "oklch(0.638 0.189 256)",
       "oklch(0.651 0.141 110.8)"
     ],
     [
       "oklch(0.594 0.109 178.4)",
       "oklch(0.616 0.214 316)",
       "oklch(0.621 0.195 33.2)",
       "oklch(0.749 0.135 248)",
       "oklch(0.857 0.188 122.8)"
     ]},
    {"cyan",
     [
       "oklch(0.526 0.094 217.3)",
       "oklch(0.544 0.187 9)",
       "oklch(0.361 0.13 31.3)",
       "oklch(0.645 0.176 310.5)",
       "oklch(0.645 0.169 130.6)"
     ],
     [
       "oklch(0.641 0.098 214.2)",
       "oklch(0.695 0.195 21)",
       "oklch(0.524 0.093 22.7)",
       "oklch(0.738 0.174 309.8)",
       "oklch(0.838 0.183 142.6)"
     ]},
    {"sky",
     [
       "oklch(0.487 0.114 240.7)",
       "oklch(0.66 0.166 9.2)",
       "oklch(0.423 0.089 100.7)",
       "oklch(0.657 0.199 305)",
       "oklch(0.589 0.149 126)"
     ],
     [
       "oklch(0.603 0.14 241.2)",
       "oklch(0.603 0.17 358.8)",
       "oklch(0.525 0.117 112.7)",
       "oklch(0.792 0.16 317)",
       "oklch(0.736 0.177 138)"
     ]},
    {"blue",
     [
       "oklch(0.371 0.254 264.5)",
       "oklch(0.657 0.183 40.4)",
       "oklch(0.454 0.096 106.6)",
       "oklch(0.592 0.215 297.2)",
       "oklch(0.632 0.123 170.8)"
     ],
     [
       "oklch(0.547 0.234 263.5)",
       "oklch(0.738 0.172 51.5)",
       "oklch(0.525 0.121 117.2)",
       "oklch(0.736 0.172 309.2)",
       "oklch(0.845 0.182 158.8)"
     ]},
    {"indigo",
     [
       "oklch(0.631 0.186 279.5)",
       "oklch(0.659 0.146 66.7)",
       "oklch(0.472 0.134 134.3)",
       "oklch(0.426 0.182 326.4)",
       "oklch(0.3 0.052 205)"
     ],
     [
       "oklch(0.752 0.128 280.6)",
       "oklch(0.848 0.138 78.7)",
       "oklch(0.655 0.176 146.3)",
       "oklch(0.616 0.248 321.1)",
       "oklch(0.525 0.093 217)"
     ]},
    {"violet",
     [
       "oklch(0.531 0.252 292.8)",
       "oklch(0.628 0.173 36)",
       "oklch(0.399 0.132 141)",
       "oklch(0.382 0.173 331.5)",
       "oklch(0.659 0.16 252.2)"
     ],
     [
       "oklch(0.646 0.208 292.4)",
       "oklch(0.737 0.16 24)",
       "oklch(0.533 0.179 142.4)",
       "oklch(0.553 0.228 343.5)",
       "oklch(0.775 0.127 240.2)"
     ]},
    {"purple",
     [
       "oklch(0.364 0.187 305.4)",
       "oklch(0.654 0.17 50)",
       "oklch(0.425 0.142 142.8)",
       "oklch(0.551 0.177 338)",
       "oklch(0.607 0.209 274)"
     ],
     [
       "oklch(0.546 0.215 306.3)",
       "oklch(0.788 0.149 62)",
       "oklch(0.562 0.17 139.3)",
       "oklch(0.682 0.214 350)",
       "oklch(0.692 0.161 262)"
     ]},
    {"fuchsia",
     [
       "oklch(0.434 0.17 327.2)",
       "oklch(0.531 0.171 142.2)",
       "oklch(0.3 0.054 180)",
       "oklch(0.629 0.205 356)",
       "oklch(0.628 0.19 255.8)"
     ],
     [
       "oklch(0.583 0.236 322.2)",
       "oklch(0.671 0.172 130.2)",
       "oklch(0.526 0.089 191.4)",
       "oklch(0.747 0.17 354.9)",
       "oklch(0.755 0.134 243.8)"
     ]},
    {"pink",
     [
       "oklch(0.631 0.191 349.5)",
       "oklch(0.62 0.17 134)",
       "oklch(0.3 0.052 206)",
       "oklch(0.475 0.155 36.9)",
       "oklch(0.515 0.219 299.4)"
     ],
     [
       "oklch(0.763 0.169 349.1)",
       "oklch(0.74 0.17 134)",
       "oklch(0.541 0.097 218)",
       "oklch(0.582 0.182 24.9)",
       "oklch(0.635 0.219 299.4)"
     ]},
    {"rose",
     [
       "oklch(0.437 0.172 16)",
       "oklch(0.628 0.127 167.5)",
       "oklch(0.361 0.188 270)",
       "oklch(0.643 0.176 46)",
       "oklch(0.583 0.21 321.4)"
     ],
     [
       "oklch(0.557 0.172 16)",
       "oklch(0.841 0.173 155.5)",
       "oklch(0.531 0.188 270)",
       "oklch(0.74 0.174 58)",
       "oklch(0.737 0.18 309.4)"
     ]}
  ]

  ## Fonts: `{id, name, kind, weights, version of the npm package}`. All under the SIL Open Font License.

  @fonts [
    {"system", nil, "sans", nil, nil},
    {"inter", "Inter", "sans", "100 900", "5.3.2"},
    {"geist", "Geist", "sans", "100 900", "5.3.1"},
    {"figtree", "Figtree", "sans", "300 900", "5.3.1"},
    {"manrope", "Manrope", "sans", "200 800", "5.3.2"},
    {"dm-sans", "DM Sans", "sans", "100 1000", "5.3.1"},
    {"outfit", "Outfit", "sans", "100 900", "5.3.1"},
    {"nunito-sans", "Nunito Sans", "sans", "200 1000", "5.3.1"},
    {"public-sans", "Public Sans", "sans", "100 900", "5.3.1"},
    {"source-sans-3", "Source Sans 3", "sans", "200 900", "5.3.2"},
    {"ibm-plex-sans", "IBM Plex Sans", "sans", "100 700", "5.3.1"},
    {"space-grotesk", "Space Grotesk", "sans", "300 700", "5.3.1"},
    {"lora", "Lora", "serif", "400 700", "5.3.1"},
    {"source-serif-4", "Source Serif 4", "serif", "200 900", "5.3.2"},
    {"playfair-display", "Playfair Display", "serif", "400 900", "5.3.1"},
    {"jetbrains-mono", "JetBrains Mono", "mono", "100 800", "5.3.1"}
  ]

  @stacks %{
    "sans" => "ui-sans-serif, system-ui, sans-serif",
    "serif" => "ui-serif, Georgia, serif",
    "mono" => "ui-monospace, monospace"
  }

  ## Menus

  @menus ~w(solid translucent inverted inverted-translucent)
  @menu_accents ~w(subtle bold)

  # `--motion`: how long everything that moves takes.
  @motions [{"standard", "1"}, {"none", "0"}, {"quick", "0.6"}, {"slow", "1.6"}]

  @options %{
    style: Enum.map(@styles, &elem(&1, 0)),
    base: Enum.map(@bases, &elem(&1, 0)),
    accent: Enum.map(@accents, &elem(&1, 0)),
    charts: Enum.map(@chart_sets, &elem(&1, 0)),
    # A heading in the text's own font, then the fonts.
    heading: ["same" | Enum.map(@fonts, &elem(&1, 0))],
    font: Enum.map(@fonts, &elem(&1, 0)),
    radius: Enum.map(@radii, &elem(&1, 0)),
    menu: @menus,
    menu_accent: @menu_accents,
    motion: Enum.map(@motions, &elem(&1, 0))
  }

  @doc "The ids of a field's choices, in their fixed order."
  @spec options(atom()) :: [String.t()]
  def options(field), do: Map.fetch!(@options, field)

  @doc "A style's radius, density, border width, four elevations and, for some, lines."
  @spec style(String.t()) :: map()
  def style(id), do: @styles |> List.keyfind!(id, 0) |> elem(1)

  @doc "A radius in rem, or `nil` for the style's own."
  @spec radius(String.t()) :: String.t() | nil
  def radius(id), do: @radii |> List.keyfind!(id, 0) |> elem(1)

  @doc "The value of `--motion` for a choice of movement."
  @spec motion(String.t()) :: String.t()
  def motion(id), do: @motions |> List.keyfind!(id, 0) |> elem(1)

  @doc "An accent's `{light, dark, dark_text}`, or `nil` for the base's own."
  @spec accent(String.t()) :: {String.t(), String.t(), String.t()} | nil
  def accent(id) do
    case List.keyfind!(@accents, id, 0) do
      {_, nil, nil, nil} -> nil
      {_, light, dark, text} -> {light, dark, text}
    end
  end

  @doc "The five chart colours of a set in `:light` or `:dark`."
  @spec charts(String.t(), :light | :dark) :: [String.t()]
  def charts(id, mode) do
    {_, light, dark} = List.keyfind!(@chart_sets, id, 0)
    if mode == :light, do: light, else: dark
  end

  @doc "A font: `%{id, name, kind, weights, version}`; `name` is `nil` for the system's font."
  @spec font(String.t()) :: map()
  def font(id) do
    {^id, name, kind, weights, version} = List.keyfind!(@fonts, id, 0)
    %{id: id, name: name, kind: kind, weights: weights, version: version}
  end

  @doc "The `font-family` of a font, or `initial` for the system's (the app's own)."
  @spec font_stack(String.t()) :: String.t()
  def font_stack(id) do
    case font(id) do
      %{name: nil} -> "initial"
      %{name: name, kind: kind} -> ~s("#{name}", #{@stacks[kind]})
    end
  end

  # What a grey of the theme is: its lightness, and its share of the base's tint.
  @greys %{
    light: %{
      "background" => {1, 0},
      "foreground" => {0.145, 0.004},
      "card" => {1, 0},
      "card-foreground" => {0.145, 0.004},
      "popover" => {1, 0},
      "popover-foreground" => {0.145, 0.004},
      "primary" => {0.205, 0.006},
      "primary-foreground" => {0.985, 0.001},
      "secondary" => {0.97, 0.003},
      "secondary-foreground" => {0.205, 0.006},
      "muted" => {0.97, 0.003},
      "muted-foreground" => {0.54, 0.014},
      "accent" => {0.97, 0.003},
      "accent-foreground" => {0.205, 0.006},
      "border" => {0.922, 0.006},
      "input" => {0.922, 0.006},
      "ring" => {0.556, 0.014},
      "sidebar" => {0.985, 0.002},
      "sidebar-foreground" => {0.145, 0.004},
      "sidebar-primary" => {0.205, 0.006},
      "sidebar-primary-foreground" => {0.985, 0.001},
      "sidebar-accent" => {0.97, 0.003},
      "sidebar-accent-foreground" => {0.205, 0.006},
      "sidebar-border" => {0.922, 0.006},
      "sidebar-ring" => {0.556, 0.014}
    },
    dark: %{
      "background" => {0.145, 0.005},
      "foreground" => {0.985, 0.001},
      "card" => {0.205, 0.007},
      "card-foreground" => {0.985, 0.001},
      "popover" => {0.205, 0.007},
      "popover-foreground" => {0.985, 0.001},
      "primary" => {0.922, 0.004},
      "primary-foreground" => {0.205, 0.007},
      "secondary" => {0.269, 0.009},
      "secondary-foreground" => {0.985, 0.001},
      "muted" => {0.269, 0.009},
      "muted-foreground" => {0.708, 0.014},
      "accent" => {0.269, 0.009},
      "accent-foreground" => {0.985, 0.001},
      "ring" => {0.556, 0.014},
      "sidebar" => {0.205, 0.007},
      "sidebar-foreground" => {0.985, 0.001},
      "sidebar-primary-foreground" => {0.985, 0.001},
      "sidebar-accent" => {0.269, 0.009},
      "sidebar-accent-foreground" => {0.985, 0.001},
      "sidebar-ring" => {0.556, 0.014}
    }
  }

  @doc "The greys of a base in one mode: `%{token => value}`."
  @spec greys(String.t(), :light | :dark) :: %{String.t() => String.t()}
  def greys(base, mode) do
    Map.new(@greys[mode], fn {token, {l, share}} -> {token, grey(base, l, share)} end)
  end

  @doc "One grey of a base: `share` of its tint at lightness `l`."
  @spec grey(String.t(), number(), number()) :: String.t()
  def grey(base, l, share) do
    {hue, strength} = @bases |> List.keyfind!(base, 0) |> elem(1)
    chroma = Float.round(share * strength * 1.0, 4)
    if chroma == 0.0, do: "oklch(#{l} 0 0)", else: "oklch(#{l} #{chroma} #{hue})"
  end
end
