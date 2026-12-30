defmodule MojaUIDocsWeb.SiteTest do
  use MojaUIDocsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  alias MojaUIDocs.{Markdown, Nav}

  describe "navigation" do
    test "the header links only to pages that exist", %{conn: conn} do
      paths = Enum.map(Nav.header(), & &1.path)
      assert "/docs/installation" in paths
      assert "/components" in paths
      for path <- paths, do: assert(html_response(get(conn, path), 200))
      refute Nav.route?("/no-such-page")
    end

    test "previous and next follow the reading order" do
      assert {nil, %{}} = Nav.neighbours("/docs/introduction")

      assert {%{title: "Alert"}, %{title: "Animated Number"}} =
               Nav.neighbours("/components/alert_dialog")

      assert {nil, nil} = Nav.neighbours("/no-such-page")
    end

    test "/components lists every component and block", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/components?locale=sw")
      assert has_element?(view, "#components h1", "Vijenzi")
      assert has_element?(view, "#all-components a[href='/components/input_otp']", "Input OTP")
      assert has_element?(view, "#all-blocks a[href='/components/sign_in_simple']")
      refute has_element?(view, "#all-components a[href='/components/sign_in_simple']")
    end

    test "every page links to the repository", %{conn: conn} do
      url = MojaUIDocsWeb.Layouts.repository_url()
      assert "https://github.com/" <> _ = url

      for path <- ["/", "/components/dialog", "/docs/installation"],
          do: assert(conn |> get(path) |> html_response(200) =~ ~s(href="#{url}"), path)
    end
  end

  describe "search" do
    test "has every page once, with words of both languages", %{conn: conn} do
      {:ok, view, _html} =
        live_isolated(conn, MojaUIDocsWeb.SearchLive, session: %{"locale" => "sw"})

      assert has_element?(view, "#docs-search-command-list", "Vijenzi")

      item = ~s(ui-command-item[value="/components/dialog"])
      assert has_element?(view, item, "Dialog")
      keywords = view |> element(item) |> render()
      assert keywords =~ "A window over the page"
      assert keywords =~ "Dirisha"

      html = render(view)

      for %{path: path} <- Nav.all(),
          path != "/",
          do: assert(length(String.split(html, ~s(value="#{path}"))) == 2, path)
    end

    test "shows the pages visited last, and only pages that exist", %{conn: conn} do
      {:ok, view, _html} =
        live_isolated(conn, MojaUIDocsWeb.SearchLive, session: %{"locale" => "en"})

      refute has_element?(view, "ui-command-group", "Recent")

      view
      |> element("#docs-search-root")
      |> render_hook("recent", %{"paths" => ["/components/tabs", "/gone", 7]})

      assert has_element?(view, "ui-command-group", "Recent")
      assert has_element?(view, ~s(ui-command-item[value="recent:/components/tabs"]), "Tabs")
      refute render(view) =~ "recent:/gone"
    end

    test "the page itself carries only the closed dialog", %{conn: conn} do
      html = conn |> get("/components/dialog") |> html_response(200)
      assert html =~ ~s(id="docs-search")
      refute html =~ "<ui-command-item"
    end
  end

  describe "pages as Markdown" do
    # It goes through all of them, so it grows with the library.
    @tag timeout: 180_000
    test "every page of the site has one, in both languages", %{conn: conn} do
      for %{path: path} <- Nav.all(), Markdown.page?(path), locale <- ~w(en sw) do
        conn = get(conn, Markdown.path(path) <> "?locale=" <> locale)
        assert response_content_type(conn, :md) =~ "text/markdown"
        assert conn.resp_body =~ ~r/\A# \S/, path
      end
    end

    test "a component's has its source, its attributes and its keys", %{conn: conn} do
      text = conn |> get("/components/dialog.md?locale=en") |> response(200)
      assert text =~ "# Dialog\n"
      assert text =~ "```elixir\ndefmodule MyAppWeb.DialogBasic do"
      assert text =~ "```bash\nmix moja_ui.add dialog\n```"
      assert text =~ "### `<.dialog>`"
      assert text =~ "| `id` (Required) | `string` |"
      assert text =~ "| `Escape` |"

      text = conn |> get("/components/dialog.md?locale=sw") |> response(200)
      assert text =~ "## Usakinishaji"
    end

    test "the colours and the choices of a theme are in theirs", %{conn: conn} do
      colours = conn |> get("/colors.md") |> response(200)
      assert colours =~ "oklch("
      assert colours =~ "neutral"
      themes = build_conn() |> get("/themes.md") |> response(200)
      assert themes =~ "mix moja_ui.theme"
      assert themes =~ "Playfair Display"
    end

    test "a page that does not exist has none", %{conn: conn} do
      for path <- ["/components/nope.md", "/docs/nope.md", "/docs/..%2Fsecret.md"],
          do: assert_error_sent(404, fn -> get(conn, path) end)

      assert html_response(get(conn, "/x.md"), 404)
    end
  end

  describe "files for machines" do
    # Many pages in one test: a busy machine needs longer.
    @tag timeout: 180_000
    test "llms.txt links to Markdown pages that answer", %{conn: conn} do
      text = conn |> get("/llms.txt") |> response(200)
      base = MojaUIDocsWeb.Endpoint.url()
      links = Regex.scan(~r/\]\((\S+?)\)/, text, capture: [1]) |> List.flatten()
      assert length(links) > 100

      for link <- links do
        assert String.starts_with?(link, base)
        assert response(get(conn, String.replace_prefix(link, base, "")), 200)
      end
    end

    test "the sitemap has every page once, in both languages", %{conn: conn} do
      xml = conn |> get("/sitemap.xml") |> response(200)
      paths = Regex.scan(~r/<loc>(\S+?)<\/loc>/, xml, capture: [1]) |> List.flatten()
      assert length(paths) == length(Nav.all())
      assert paths == Enum.uniq(paths)
      assert xml =~ ~s(/components/dialog?locale=sw"/>)
      assert conn |> get("/robots.txt") |> response(200) =~ "/sitemap.xml"
    end

    test "a page says what it is", %{conn: conn} do
      html = conn |> get("/components/dialog?locale=en") |> html_response(200)
      assert html =~ ~r/<title[^>]*>\s*Dialog · mojaui\s*</
      assert html =~ ~s(name="description" content="A window over the page)
      assert html =~ ~s(property="og:title" content="Dialog · mojaui")
      assert html =~ ~s(type="text/markdown" href="/components/dialog.md")
      assert html =~ ~r/rel="canonical" href="[^"?]+\/components\/dialog"/

      # a picture of 1200 by 630 for a chat, in the language of the page
      sw = conn |> get("/components/dialog?locale=sw") |> html_response(200)

      for {html, name} <- [{html, "social"}, {sw, "social-sw"}],
          tag <- ~w(og:image twitter:image) do
        assert html =~ ~r{="#{tag}" content="https?://[^"]+/images/#{name}\.png"}
        file = Application.app_dir(:moja_ui_docs, "priv/static/images/#{name}.png")
        assert <<_::binary-size(16), 1200::32, 630::32, rest::binary>> = File.read!(file)
        # WhatsApp leaves out a picture that is much larger
        assert byte_size(rest) < 300_000
      end

      home = conn |> get("/?locale=en") |> html_response(200)
      assert home =~ ~s(property="og:title" content="Components for Phoenix LiveView · mojaui")

      # the logo, in the tab and in the header
      assert html =~ ~s(href="/favicon.svg")
      assert File.exists?(Application.app_dir(:moja_ui_docs, "priv/static/favicon.svg"))
      assert html =~ ~r/id="brand"[^>]*>\s*<svg/
    end
  end

  test "/docs leads to the first guide", %{conn: conn} do
    assert conn |> get("/docs") |> redirected_to() == "/docs/introduction"
  end

  test "the site's own font is asked for early, unless a theme is tried", %{conn: conn} do
    preload = "link[rel=preload][as=font][crossorigin]"
    page = conn |> get("/") |> html_response(200) |> LazyHTML.from_document()
    [href] = page |> LazyHTML.query(preload) |> LazyHTML.attribute("href")
    font = get(build_conn(), href)
    assert response(font, 200)
    assert ["public, max-age=" <> _] = get_resp_header(font, "cache-control")

    css = File.read!(Path.expand("../../assets/css/site-font.css", __DIR__))
    assert css =~ ~s[url("#{href}")]

    tried =
      build_conn()
      |> Plug.Test.init_test_session(%{
        "site_theme" => MojaUI.Theme.encode(%MojaUI.Theme{})
      })
      |> get("/")
      |> html_response(200)
      |> LazyHTML.from_document()

    assert tried |> LazyHTML.query("#site-theme") |> Enum.count() == 1
    assert tried |> LazyHTML.query(preload) |> Enum.count() == 0
  end

  test "a component with a gallery shows a few examples and leads there", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/components/chart?locale=en")
    assert has_element?(view, "#gallery-link a[href='/charts/area']")
    assert has_element?(view, "#preview #example-area_interactive")
    refute has_element?(view, "#example-bar_stacked")
  end

  test "every box of code or cells that can scroll is reached with the keyboard" do
    text =
      "Read:\n\n```elixir\nlong()\n```\n\n```\nplain\n```\n\n| A | B |\n|---|---|\n| 1 | 2 |\n"

    html =
      render_component(&MojaUIDocsWeb.DocComponents.markdown/1, id: "m", text: text) <>
        Phoenix.HTML.safe_to_string(MojaUIDocsWeb.DocComponents.render_markdown(text))

    boxes = html |> LazyHTML.from_fragment() |> LazyHTML.query(".overflow-x-auto")
    assert Enum.count(boxes) == 6
    assert LazyHTML.attribute(boxes, "tabindex") == List.duplicate("0", 6)
  end

  # The text of the site is written by hand in both files (no gettext.extract).
  test "every text of the site is in both languages" do
    root = Path.expand("../..", __DIR__)

    used =
      for file <- Path.wildcard(root <> "/lib/**/*.{ex,heex}"),
          [_, id] <-
            Regex.scan(~r/dgettext\(\s*"docs",\s*"((?:\\.|[^"\\])*)"/, File.read!(file)),
          uniq: true,
          do: id

    for locale <- ~w(en sw) do
      po = File.read!(root <> "/priv/gettext/#{locale}/LC_MESSAGES/docs.po")
      entries = Regex.scan(~r/^msgid "(.+)"\nmsgstr "(.*)"$/m, po, capture: [1, 2])
      known = Map.new(entries, fn [id, text] -> {id, text} end)
      assert Enum.reject(used, &Map.has_key?(known, &1)) == [], locale
      if locale == "sw", do: assert(for({id, ""} <- known, do: id) == [])
    end
  end
end
