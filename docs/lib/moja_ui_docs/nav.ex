defmodule MojaUIDocs.Nav do
  @moduledoc """
  What the site holds and in what order: the header links, the sections of the
  navigation, the pages before and after a page, and the entries of the search.

  A header or chart link is listed only while the router has its page, so the
  site never links to a page that does not exist.
  """
  use Gettext, backend: MojaUIDocs.Gettext

  alias MojaUIDocs.{Guides, Registry}

  @type page :: %{path: String.t(), title: String.t()}

  @charts ~w(area bar line composed pie radar radial heatmap sankey looks tooltip)

  @doc "The links of the header, those whose page exists."
  @spec header() :: [page()]
  def header do
    [
      page("/docs/installation", dgettext("docs", "Docs")),
      page("/components", dgettext("docs", "Components")),
      page("/blocks", dgettext("docs", "Blocks")),
      page("/charts/area", dgettext("docs", "Charts")),
      page("/themes", dgettext("docs", "Themes")),
      page("/colors", dgettext("docs", "Colours"))
    ]
    |> Enum.filter(&route?(&1.path))
  end

  @doc "Whether the header link `path` is where `current` belongs."
  @spec within?(String.t(), String.t() | nil) :: boolean()
  def within?(_path, nil), do: false

  def within?(path, current) do
    ["", section | _] = String.split(path, "/")
    current == "/" <> section or String.starts_with?(current, "/" <> section <> "/")
  end

  @top_guides ~w(introduction ai-chat installation theming cli blocks registry ai changelog)

  @doc "The left navigation: `[{id, title, [page]}]`."
  @spec sections() :: [{String.t(), String.t(), [page()]}]
  def sections do
    all_guides = MojaUIDocsWeb.GuideLive.pages()
    by_slug = Map.new(all_guides, fn {slug, title} -> {slug, guide({slug, title})} end)

    top =
      [
        by_slug["introduction"],
        page("/components", dgettext("docs", "Components")),
        by_slug["ai-chat"],
        by_slug["installation"],
        by_slug["theming"],
        by_slug["cli"],
        by_slug["blocks"],
        by_slug["registry"],
        by_slug["ai"],
        by_slug["changelog"]
      ]
      |> Enum.reject(&is_nil/1)

    more_guides =
      for {slug, title} <- all_guides,
          slug not in @top_guides,
          do: guide({slug, title})

    [
      {"sections", dgettext("docs", "Sections"), top},
      {"components", dgettext("docs", "Components"), components()},
      {"ai", dgettext("docs", "AI"), ai()},
      {"blocks", dgettext("docs", "Blocks"), blocks()},
      {"guides", dgettext("docs", "Guides"), more_guides}
    ]
    |> Enum.reject(fn {_, _, pages} -> pages == [] end)
  end

  @doc "The guides, in reading order."
  def guides, do: Enum.map(Guides.pages(), &guide/1)

  defp guide({slug, title}), do: page("/docs/" <> slug, title)

  # The newest first. A component is taken off when it is no news any more.
  @new ~w(scheduler rich_text image_cropper emoji_picker event_calendar gantt kanban spreadsheet sortable color_picker filter_builder cascader
          cell_chart signature_pad animated_number file_type scroll_spy icon_tile hold_button
          swap copy_button)

  @doc "The names of the components that are new, the most important first."
  @spec new() :: [String.t()]
  def new, do: @new

  @doc "The pages of the new components, in the order of `new/0`, each with its `:name`."
  def new_components do
    for name <- @new, entry = Registry.get(name) do
      "/components/#{entry["name"]}"
      |> page(Registry.title(entry["name"]))
      |> Map.put(:name, entry["name"])
    end
  end

  @doc "The components, A to Z by readable title."
  def components, do: registry_pages(&(!&1["block"] and &1["group"] != "ai"))

  @doc "The pieces for AI chat, A to Z: the patterns and the components only they need."
  def ai, do: registry_pages(&(&1["group"] == "ai"))

  @doc "The blocks, A to Z by readable title."
  def blocks, do: registry_pages(& &1["block"])

  defp registry_pages(keep?) do
    Registry.components()
    |> Enum.filter(keep?)
    |> Enum.map(&page("/components/" <> &1["name"], Registry.title(&1["name"])))
    |> Enum.sort_by(&String.downcase(&1.title))
  end

  @doc "The chart gallery's pages, while the router has them."
  def charts do
    for type <- @charts, route?("/charts/" <> type), do: page("/charts/" <> type, chart(type))
  end

  @doc "The blocks gallery by kind, while the router has it."
  def block_groups do
    [
      page("/blocks/sidebar", dgettext("docs", "Sidebar blocks")),
      page("/blocks/sign-in", dgettext("docs", "Sign-in blocks")),
      page("/blocks/sign-up", dgettext("docs", "Sign-up blocks")),
      page("/blocks/dashboard", dgettext("docs", "Dashboard blocks")),
      page("/blocks/app", dgettext("docs", "App page blocks"))
    ]
    |> Enum.filter(&route?(&1.path))
  end

  @doc "The whole pages to try, while the router has them."
  def showcase do
    [
      page("/examples/dashboard", dgettext("docs", "Example page: dashboard")),
      page("/examples/tasks", dgettext("docs", "Example page: tasks")),
      page("/examples/sign-in", dgettext("docs", "Example page: sign in")),
      page("/examples/chat", dgettext("docs", "Example page: chat with an assistant"))
    ]
    |> Enum.filter(&route?(&1.path))
  end

  @doc "One line about a page that is no guide and no component, or `nil`."
  @spec about(String.t()) :: String.t() | nil
  def about("/components"), do: MojaUIDocs.Markdown.index_description()

  def about("/blocks" <> _) do
    dgettext(
      "pages",
      "Sidebars, sign-in pages, dashboards and app pages, built from the components. Add one to your app, then change the code as you like."
    )
  end

  def about("/charts/" <> _) do
    dgettext(
      "pages",
      "Drawn by Apache ECharts in the colours of your theme, light and dark. Each brings its numbers as a table for screen readers."
    )
  end

  def about("/examples/chat"),
    do:
      dgettext(
        "pages",
        "An assistant that only pretends: its answers are written in advance, and they stream in from the server."
      )

  def about("/examples/" <> _),
    do: dgettext("pages", "Try them: they sort, search, count and check as a real app does.")

  def about("/colors"),
    do: dgettext("pages", "Choose how you want it written, then click a colour to copy it.")

  def about("/themes" <> _),
    do:
      dgettext(
        "docs",
        "Choose colours, corners, space and fonts, see them on real screens, and take the code."
      )

  def about(_path), do: nil

  defp chart("area"), do: dgettext("docs", "Area charts")
  defp chart("bar"), do: dgettext("docs", "Bar charts")
  defp chart("line"), do: dgettext("docs", "Line charts")
  defp chart("composed"), do: dgettext("docs", "Mixed charts")
  defp chart("pie"), do: dgettext("docs", "Pie charts")
  defp chart("radar"), do: dgettext("docs", "Radar charts")
  defp chart("radial"), do: dgettext("docs", "Radial charts")
  defp chart("heatmap"), do: dgettext("docs", "Heatmaps")
  defp chart("sankey"), do: dgettext("docs", "Flow charts")
  defp chart("looks"), do: dgettext("docs", "Chart looks")
  defp chart("tooltip"), do: dgettext("docs", "Chart tooltips")

  @doc "The pages before and after `path` in reading order, `nil` at the ends."
  @spec neighbours(String.t()) :: {page() | nil, page() | nil}
  def neighbours(path) do
    index = page("/components", dgettext("docs", "Components"))
    pages = guides() ++ [index] ++ components() ++ ai() ++ blocks()

    case Enum.find_index(pages, &(&1.path == path)) do
      nil -> {nil, nil}
      0 -> {nil, Enum.at(pages, 1)}
      i -> {Enum.at(pages, i - 1), Enum.at(pages, i + 1)}
    end
  end

  @doc "Every page of the site, once."
  @spec all() :: [page()]
  def all do
    index = [page("/", dgettext("docs", "Home")) | header()]

    (index ++
       guides() ++ components() ++ ai() ++ blocks() ++ block_groups() ++ charts() ++ showcase())
    |> Enum.uniq_by(& &1.path)
  end

  @doc """
  The search entries, `[{id, title, [entry]}]`. An entry has its `path`,
  `title`, `description` and `keywords`: its title and description in both
  languages and its name as it is typed in code.
  """
  def search do
    [
      {"pages", dgettext("docs", "Pages"), plain(&own_pages/0)},
      {"guides", dgettext("docs", "Guides"), guide_entries()},
      {"components", dgettext("docs", "Components"), registry_entries(components())},
      {"ai", dgettext("docs", "AI"), registry_entries(ai())},
      {"blocks", dgettext("docs", "Blocks"), registry_entries(blocks())},
      {"charts", dgettext("docs", "Charts"), plain(&charts/0)}
    ]
    |> Enum.reject(fn {_, _, entries} -> entries == [] end)
  end

  # The header's pages that no other group has: an address is listed once.
  defp own_pages do
    others = MapSet.new(guides() ++ charts(), & &1.path)
    Enum.reject(header() ++ block_groups() ++ showcase(), &(&1.path in others))
  end

  defp plain(pages) do
    entries = fn -> Enum.map(pages.(), &Map.put(&1, :description, about(&1.path))) end

    for {page, other} <- Enum.zip(entries.(), other_locale(entries)) do
      Map.put(page, :keywords, words([page.description, other.title, other.description]))
    end
  end

  defp guide_entries do
    others = other_locale(fn -> Enum.map(guides(), &guide_entry/1) end)

    for {entry, other} <- Enum.zip(Enum.map(guides(), &guide_entry/1), others) do
      Map.put(entry, :keywords, words([entry.description, other.title, other.description]))
    end
  end

  defp guide_entry(%{path: "/docs/" <> slug} = page),
    do: Map.put(page, :description, Guides.load(slug, locale()).description)

  defp registry_entries(pages) do
    describe = fn ->
      Map.new(Registry.components(), &{"/components/" <> &1["name"], Registry.description(&1)})
    end

    own = describe.()
    other = other_locale(describe)

    for %{path: "/components/" <> name = path} = page <- pages do
      Map.merge(page, %{
        description: own[path],
        keywords: words([name, own[path], other[path]])
      })
    end
  end

  defp words(texts), do: Enum.reject(texts, &(&1 in [nil, ""]))

  defp locale, do: Gettext.get_locale(MojaUIDocs.Gettext)

  defp other_locale(fun) do
    other = if locale() == "sw", do: "en", else: "sw"

    Gettext.with_locale(MojaUIDocs.Gettext, other, fn ->
      Gettext.with_locale(MojaUI.Host.Gettext, other, fun)
    end)
  end

  @doc "Whether the site has a page at `path`."
  @spec route?(String.t()) :: boolean()
  def route?(path),
    do: Phoenix.Router.route_info(MojaUIDocsWeb.Router, "GET", path, "localhost") != :error

  defp page(path, title), do: %{path: path, title: title}
end
