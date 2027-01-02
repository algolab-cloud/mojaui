defmodule MojaUIDocs.Markdown do
  @moduledoc """
  The pages of the site as Markdown: `<path>.md`, the "Copy page" button and
  `/llms.txt`. A page is written from the same data as its HTML.
  """
  use Gettext, backend: MojaUIDocs.Gettext

  alias MojaUI.Theme
  alias MojaUIDocs.{ComponentPage, Examples, GoEdition, Guides, Nav, Palette, Registry}
  alias MojaUIDocs.ThemeBuilder
  alias MojaUIDocsWeb.DocComponents

  @doc "The Markdown of the page at `path` in `locale`, or `nil` when it has none."
  @spec page(String.t(), String.t()) :: String.t() | nil
  def page("/docs/" <> slug, locale) do
    if List.keymember?(Guides.pages(), slug, 0), do: slug |> Guides.read(locale) |> guide()
  end

  def page("/components", _locale) do
    join([
      "# " <> dgettext("docs", "Components"),
      index_description(),
      list(Nav.components()),
      "## " <> dgettext("docs", "AI"),
      list(Nav.ai()),
      "## " <> dgettext("docs", "Blocks"),
      list(Nav.blocks())
    ])
  end

  def page("/components/" <> name, locale) do
    with %{} = page <- ComponentPage.load(name, locale), do: component(page)
  end

  def page("/", _locale), do: site_index("")

  def page("/blocks", _locale) do
    if Nav.route?("/blocks"),
      do: join(["# " <> dgettext("docs", "Blocks"), list(Nav.blocks())])
  end

  def page("/blocks/" <> _ = path, _locale) do
    with %{title: title} <- Enum.find(Nav.block_groups(), &(&1.path == path)) do
      prefix =
        "/components/" <> (path |> Path.basename() |> String.replace("-", "_")) <> "_"

      blocks = Enum.filter(Nav.blocks(), &String.starts_with?(&1.path, prefix))
      join(["# " <> title, Nav.about(path), list(blocks)])
    end
  end

  def page("/colors", _locale) do
    rows =
      for palette <- Palette.all(),
          shade <- palette.shades,
          do: ["`#{shade.class}`", "`#{shade.hex}`", "`#{shade.oklch}`"]

    join([
      "# " <> dgettext("docs", "Colours"),
      dgettext("docs", "The Tailwind palettes, as this site shows them."),
      table([dgettext("docs", "Name"), "HEX", "OKLCH"], rows)
    ])
  end

  def page("/themes", _locale) do
    code = Theme.encode(%Theme{})

    choices =
      for field <- List.flatten(ThemeBuilder.groups()) do
        values = Enum.flat_map(ThemeBuilder.option_groups(field), &elem(&1, 2))
        names = Enum.map_join(values, ", ", &ThemeBuilder.choice(field, &1))
        "- **#{ThemeBuilder.field(field)}**: #{names}"
      end

    join([
      "# " <> dgettext("docs", "Theme builder"),
      Nav.about("/themes"),
      Enum.join(choices, "\n"),
      dgettext("docs", "This changes token values in assets/css/moja_ui.css and nothing else."),
      "```bash\n#{ThemeBuilder.existing_app(code)}\n```"
    ])
  end

  def page("/charts/" <> type = path, _locale) do
    with %{title: title} <- Enum.find(Nav.charts(), &(&1.path == path)) do
      go = GoEdition.examples("chart")

      examples =
        for %{name: name, module: module} = example <- Examples.for_component("chart"),
            module != nil and (name == type or String.starts_with?(name, type <> "_")),
            do: [
              "## " <> module.title(),
              fence(Examples.host_source("chart", example.source)),
              go(go[name])
            ]

      join(["# " <> title | List.flatten(examples)])
    end
  end

  def page(_path, _locale), do: nil

  @doc "Whether the page at `path` has a Markdown version."
  @spec page?(String.t() | nil) :: boolean()
  def page?(nil), do: false
  def page?("/components/" <> _), do: true
  def page?("/docs/" <> _), do: true
  def page?("/charts/" <> _), do: true
  def page?("/blocks/" <> _), do: true
  def page?(path), do: path in ["/", "/components", "/blocks", "/themes", "/colors"]

  @doc "The address of the Markdown version of `path`."
  @spec path(String.t()) :: String.t()
  def path("/"), do: "/index.md"
  def path(path), do: path <> ".md"

  @doc "The one-line description of the component index."
  def index_description do
    dgettext("docs", "Every component in the library. Copy the ones you need into your app.")
  end

  @doc "`/llms.txt`: what the site has, with a link to the Markdown of each page."
  @spec site_index(String.t()) :: String.t()
  def site_index(base) do
    join([
      "# mojaui",
      "> " <>
        dgettext(
          "docs",
          "Components for Phoenix LiveView in the look of shadcn/ui. Copy them into your app and make them your own."
        ),
      dgettext("docs", "Pre-alpha. Names may still change."),
      for {_id, title, pages} <- Nav.sections() do
        ["## " <> title, list(pages, base)]
      end,
      if Nav.charts() != [] do
        ["## " <> dgettext("docs", "Charts"), list(Nav.charts(), base)]
      end
    ])
  end

  defp list(pages, base \\ "") do
    descriptions = Map.new(Registry.components(), &{&1["name"], Registry.description(&1)})

    Enum.map_join(pages, "\n", fn page ->
      text = description(page.path, descriptions)
      "- [#{page.title}](#{base}#{path(page.path)})" <> if(text, do: ": " <> text, else: "")
    end)
  end

  defp description("/components/" <> name, descriptions), do: descriptions[name]

  defp description("/docs/" <> slug, _),
    do: Guides.load(slug, Gettext.get_locale(MojaUIDocs.Gettext)).description

  defp description(_path, _), do: nil

  # A live example of a guide is its code here.
  defp guide(text) do
    text
    |> MojaUIDocsWeb.GuideLive.segments()
    |> Enum.map(fn
      {:markdown, text} -> text
      {:example, component, name} -> fence(ComponentPage.example(component, name).code)
    end)
    |> join()
  end

  # ---------------------------------------------------------------------------
  # A component

  defp component(page) do
    {main, more} = Enum.split(page.examples, 1)

    join([
      "# " <> page.title,
      page.description,
      for(ex <- main, do: [fence(ex.code), go(ex.go)]),
      page.install? &&
        [
          "## " <> dgettext("docs", "Installation"),
          "```bash\n#{page.command}\n```",
          page.go? && ["Go:", "```bash\n#{GoEdition.command()}\n```"]
        ],
      page.usage,
      if more != [] do
        [
          "## " <> dgettext("docs", "Examples")
          | for(ex <- more, do: ["### " <> ex.title, ex.description, fence(ex.code), go(ex.go)])
        ]
      end,
      page.intro != "" && ["## " <> dgettext("docs", "About"), demote(page.intro)],
      if page.functions != [] do
        [
          "## " <> dgettext("docs", "API Reference")
          | for({fun, info} <- page.functions, do: function(fun, info))
        ]
      end,
      page.go &&
        [
          "## " <> dgettext("docs", "API Reference") <> " (Go)"
          | for(part <- page.go.parts ++ page.go.types ++ page.go.funcs, do: go_part(part))
        ],
      page.keyboard && ["## " <> dgettext("docs", "Keyboard"), keyboard(page.keyboard)]
    ])
  end

  defp function(fun, info) do
    [
      "### `<.#{fun}>`",
      info.attrs != [] &&
        table(
          [
            dgettext("docs", "Attribute"),
            dgettext("docs", "Type"),
            dgettext("docs", "Default"),
            dgettext("docs", "Description")
          ],
          for a <- info.attrs do
            [
              code(a.name) <> required(a),
              code(DocComponents.type_text(a)),
              code(DocComponents.default_text(a)),
              a[:doc]
            ]
          end
        ),
      info.slots != [] &&
        table(
          [
            dgettext("docs", "Slot"),
            dgettext("docs", "Attributes"),
            dgettext("docs", "Description")
          ],
          for s <- info.slots do
            names = Enum.map_join(s[:attrs] || [], ", ", &code(&1.name))
            [code(s.name) <> required(s), names, s[:doc]]
          end
        )
    ]
  end

  defp go_part(part) do
    fields = part[:fields] || []

    [
      "### `ui.#{part.name}`",
      part[:call] && code(part.call),
      part.doc,
      fields != [] &&
        table(
          [dgettext("docs", "Field"), dgettext("docs", "Type"), dgettext("docs", "Description")],
          for(f <- fields, do: [code(f.name), code(f.type), f.doc])
        )
    ]
  end

  defp keyboard(%{pattern: pattern, rows: rows, note: note}) do
    [
      dgettext("docs", "Pattern") <> ": " <> pattern,
      rows != [] && table([dgettext("docs", "Key"), dgettext("docs", "Action")], rows),
      note
    ]
  end

  defp required(%{required: true}), do: " (" <> dgettext("docs", "Required") <> ")"
  defp required(_), do: ""

  defp code(text), do: "`#{text}`"

  defp table(head, rows) do
    Enum.map_join([head, Enum.map(head, fn _ -> "---" end) | rows], "\n", fn cells ->
      "| " <> Enum.map_join(cells, " | ", &cell/1) <> " |"
    end)
  end

  defp cell(text) when is_binary(text),
    do: text |> String.replace(~r/\s*\n\s*/, " ") |> String.replace(~r/(?<!\\)\|/, "\\|")

  defp cell(_), do: ""

  # One level down, outside of code.
  defp demote(text) do
    text
    |> String.split(~r/^(?=```)/m)
    |> Enum.with_index()
    |> Enum.map_join(fn {part, i} ->
      if rem(i, 2) == 1, do: part, else: String.replace(part, ~r/^(\#{2,3}) /m, "\\1# ")
    end)
  end

  defp fence(code), do: "```elixir\n" <> String.trim_trailing(code) <> "\n```"

  # The Go code of an example, after the other.
  defp go(nil), do: nil
  defp go(code), do: "```templ\n" <> String.trim_trailing(code) <> "\n```"

  defp join(parts) do
    parts
    |> List.flatten()
    |> Enum.filter(&(is_binary(&1) and &1 != ""))
    |> Enum.map_join("\n\n", &String.trim/1)
    |> Kernel.<>("\n")
  end
end
