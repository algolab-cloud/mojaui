defmodule MojaUIDocsWeb.GuidesTest do
  # The guides say only what is so: what they show runs, and every name, link and
  # command in them exists.
  use MojaUIDocsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  alias MojaUIDocs.{Examples, Registry}
  alias MojaUIDocsWeb.GuideLive

  @locales ~w(en sw)
  # Pages of the site that are not guides, components or blocks.
  @site_pages ~w(/themes /charts/area /examples/chat)

  defp guides, do: for({slug, _title} <- GuideLive.pages(), l <- @locales, do: {l, slug})

  defp fences(body), do: Regex.scan(~r/^```(\w*)\n(.*?)^```$/ms, body, capture: :all_but_first)

  defp code(body, langs), do: for([lang, code] <- fences(body), lang in langs, do: code)

  defp prose(body), do: Regex.replace(~r/^```.*?^```$/ms, body, "")

  defp examples(body), do: for({:example, c, n} <- GuideLive.segments(body), do: {c, n})

  describe "segments/1" do
    test "splits the text at the examples, in order" do
      body = "# A\n\none\n\n<!-- example: button/variants -->\n\ntwo\n"

      assert GuideLive.segments(body) == [
               {:markdown, "# A\n\none"},
               {:example, "button", "variants"},
               {:markdown, "two"}
             ]
    end

    test "a marker inside a fence, or with words beside it, is text" do
      body = "```text\n<!-- example: button/variants -->\n```\n\nsee <!-- example: a/b -->"
      assert GuideLive.segments(body) == [{:markdown, body}]
    end
  end

  describe "both languages" do
    test "every guide is in both folders, and no file is left over" do
      slugs = GuideLive.pages() |> Enum.map(&elem(&1, 0)) |> Enum.sort()

      for locale <- @locales do
        dir = Application.app_dir(:moja_ui_docs, "priv/guides/#{locale}")
        assert dir |> File.ls!() |> Enum.map(&Path.rootname/1) |> Enum.sort() == slugs
      end
    end

    test "the same code, examples, headings and rows; only the words differ" do
      for {slug, _title} <- GuideLive.pages() do
        [en, sw] = Enum.map(@locales, &GuideLive.body(&1, slug))
        assert fences(en) == fences(sw), "#{slug}: the code differs"
        assert examples(en) == examples(sw), "#{slug}: the examples differ"

        for {what, pattern} <- [headings: ~r/^#+ /m, rows: ~r/^\|/m, items: ~r/^- /m] do
          count = &(pattern |> Regex.scan(prose(&1)) |> length())
          assert count.(en) == count.(sw), "#{slug}: not the same number of #{what}"
        end

        refute prose(en) == prose(sw), "#{slug} is not translated"
      end
    end

    test "the heading of a guide is its title in the menu" do
      for locale <- @locales do
        Gettext.with_locale(MojaUIDocs.Gettext, locale, fn ->
          for {slug, title} <- GuideLive.pages(),
              do: assert(String.starts_with?(GuideLive.body(locale, slug), "# #{title}\n"))
        end)
      end
    end
  end

  describe "what a guide names" do
    test "every example is in the registry" do
      all = for {l, slug} <- guides(), e <- examples(GuideLive.body(l, slug)), do: e
      assert length(all) > 10
      for {c, n} <- all, do: assert(Examples.module_for(c, n), "no example #{c}/#{n}")
    end

    test "every link leads to a page" do
      docs = for {slug, _title} <- GuideLive.pages(), do: "/docs/#{slug}"
      components = for %{"name" => name} <- Registry.components(), do: "/components/#{name}"

      known =
        MapSet.new([MojaUIDocsWeb.Layouts.repository_url() | docs ++ components ++ @site_pages])

      for {l, slug} <- guides(),
          [link] <-
            Regex.scan(~r/\]\(([^)]+)\)/, prose(GuideLive.body(l, slug)), capture: :all_but_first),
          do: assert(link in known, "#{l}/#{slug}: #{link} is not a page")
    end

    test "every command is a task, with options the task takes" do
      for {l, slug} <- guides(), body = GuideLive.body(l, slug) do
        for [name] <- Regex.scan(~r/mix moja_ui\.(\w+)/, body, capture: :all_but_first) do
          assert Mix.Task.get("moja_ui." <> name), "#{l}/#{slug}: no task moja_ui.#{name}"
        end

        for [_, name, rest] <- Regex.scan(~r/mix moja_ui\.(\w+)([^`\n]*)/, body),
            [option] <- Regex.scan(~r/--[a-z-]+/, rest) do
          doc = Mix.Task.moduledoc(Mix.Task.get!("moja_ui." <> name))
          assert doc =~ option, "#{l}/#{slug}: moja_ui.#{name} has no #{option}"
        end
      end
    end

    test "every component in the code exists" do
      functions =
        for %{"name" => name} <- Registry.components(),
            path = Path.join(Path.dirname(Registry.path()), "components/#{name}.ex"),
            File.exists?(path),
            [function] <-
              Regex.scan(~r/^  def (\w+)\(/m, File.read!(path), capture: :all_but_first),
            into: MapSet.new(~w(form link live_component)),
            do: function

      # `price_tag` is the reader's own, in the guide about registries.
      for {l, slug} <- guides(),
          code <- code(GuideLive.body(l, slug), ~w(heex elixir text)),
          [name] <- Regex.scan(~r/<\.([a-z]\w*)/, code, capture: :all_but_first),
          do: assert(name in functions, "#{l}/#{slug}: no component <.#{name}>")
    end

    test "every built-in icon exists" do
      icons = File.read!(Path.join(Path.dirname(Registry.path()), "components/icon.ex"))

      for {l, slug} <- guides(),
          [name] <-
            Regex.scan(~r/<\.icon name="([a-z0-9-]+)"/, GuideLive.body(l, slug),
              capture: :all_but_first
            ),
          not String.starts_with?(name, "hero-"),
          do: assert(icons =~ ~s(name: "#{name}"), "#{l}/#{slug}: no icon #{name}")
    end

    test "the code is Elixir and HEEx that can be read" do
      for {slug, _title} <- GuideLive.pages(), body = GuideLive.body("en", slug) do
        for code <- code(body, ["elixir"]), not String.contains?(code, "# ...") do
          # A line that goes on from the reader's own pipe
          code = if code =~ ~r/^\|>/m, do: Regex.replace(~r/^\|>/m, code, "x |>"), else: code
          assert {:ok, _} = Code.string_to_quoted(code), "#{slug}: #{code}"
        end

        for code <- code(body, ["json"]), do: assert({:ok, _} = Jason.decode(code))
      end
    end

    test "the variables of the theme are all in the theming guide" do
      css = File.read!(Path.join(Path.dirname(Registry.path()), "theme/moja_ui.css"))
      [root] = Regex.run(~r/^:root \{(.*?)^\}/ms, css, capture: :all_but_first)
      guide = GuideLive.body("en", "theming")

      for [name] <- Regex.scan(~r/^\s*--([a-z0-9-]+):/m, root, capture: :all_but_first),
          name not in ~w(chart-2 chart-3 chart-4 elevation-2 elevation-3),
          not String.starts_with?(name, ["sidebar-", "menu-"]),
          do: assert(guide =~ "`--#{name}`", "--#{name} is not in the theming guide")
    end
  end

  describe "the page" do
    test "every guide is drawn in both languages, with its examples", %{conn: conn} do
      for {l, slug} <- guides() do
        {:ok, view, html} = live(conn, "/docs/#{slug}?locale=#{l}")
        refute html =~ "&lt;!-- example"
        refute html =~ "@@"

        for {c, n} <- examples(GuideLive.body(l, slug)) do
          assert has_element?(view, ~s(#guide figure[data-example="#{c}/#{n}"]))
          assert has_element?(view, ~s(#guide figure a[href="/components/#{c}"]))
        end
      end
    end

    test "an example that keeps its state in the URL works in a guide", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/docs/data-table?locale=en")
      figure = ~s(figure[data-example="data_table/patch"])
      before = view |> element(figure <> " tbody") |> render()

      view |> element(figure <> ~s| nav a[href*="page=2"]:not([rel="next"])|) |> render_click()

      assert_patch(view)
      refute view |> element(figure <> " tbody") |> render() == before
    end
  end
end
