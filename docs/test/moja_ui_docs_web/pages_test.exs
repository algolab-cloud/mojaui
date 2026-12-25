defmodule MojaUIDocsWeb.PagesTest do
  use MojaUIDocsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  describe "home" do
    test "renders in English", %{conn: conn} do
      {:ok, view, html} = live(conn, "/?locale=en")
      assert html =~ ~r/<html[^>]* lang="en"/
      assert has_element?(view, "#tagline", "Components for Phoenix LiveView")
      assert has_element?(view, "#theme-toggle", "Toggle theme")
      assert has_element?(view, ~s(#language-switch a[aria-current="true"][lang="en"]), "English")
    end

    test "renders in Kiswahili", %{conn: conn} do
      {:ok, view, html} = live(conn, "/?locale=sw")
      assert html =~ ~r/<html[^>]* lang="sw"/
      assert has_element?(view, "#tagline", "Vijenzi vya Phoenix LiveView")
      assert has_element?(view, "#theme-toggle", "Badilisha mandhari")

      assert has_element?(
               view,
               ~s(#language-switch a[aria-current="true"][lang="sw"]),
               "Kiswahili"
             )

      refute render(view) =~ "Components for Phoenix LiveView"
    end

    test "component descriptions from the registry are translated", %{conn: conn} do
      english = "An inline Lucide icon for the names the library itself uses"
      kiswahili = "Aikoni ya Lucide ndani ya ukurasa"

      {:ok, view, _html} = live(conn, "/components/icon?locale=en")
      assert has_element?(view, "#component-description", english)

      {:ok, view, html} = live(build_conn(), "/components/icon?locale=sw")
      assert has_element?(view, "#component-description", kiswahili)
      refute html =~ english
    end

    test "the language links point at the current page", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/docs/theming")
      assert has_element?(view, ~s(#language-switch a[href="/docs/theming?locale=sw"]))
      assert has_element?(view, ~s(#language-switch a[href="/docs/theming?locale=en"]))
    end
  end

  describe "locale" do
    test "?locale=sw is kept in the session for the next request", %{conn: conn} do
      conn = get(conn, "/?locale=sw")
      assert get_session(conn, "locale") == "sw"

      conn = conn |> recycle() |> get("/")
      assert html_response(conn, 200) =~ "Vijenzi vya Phoenix LiveView"
    end

    test "an unknown locale falls back to English", %{conn: conn} do
      conn = get(conn, "/?locale=fr")
      assert get_session(conn, "locale") == "en"
      assert html_response(conn, 200) =~ "Components for Phoenix LiveView"
    end

    test "?locale=sw sets the Gettext locale of both backends", %{conn: conn} do
      Gettext.put_locale(MojaUIDocs.Gettext, "en")
      Gettext.put_locale(MojaUI.Host.Gettext, "en")

      conn
      |> Plug.Test.init_test_session(%{})
      |> Map.put(:query_string, "locale=sw")
      |> MojaUIDocsWeb.Plugs.Locale.call([])

      assert Gettext.get_locale(MojaUIDocs.Gettext) == "sw"
      assert Gettext.get_locale(MojaUI.Host.Gettext) == "sw"
    end
  end

  describe "Kiswahili reference pages" do
    alias MojaUIDocs.{Registry, SwDoc}

    test "every registry component has priv/registry/docs/<name>.sw.md" do
      components = Registry.components()
      assert components != []

      missing =
        for %{"name" => name} <- components,
            not File.exists?(SwDoc.path(name)),
            do: "priv/registry/docs/#{name}.sw.md"

      assert missing == [], "missing Kiswahili reference pages: #{Enum.join(missing, ", ")}"

      for %{"name" => name} <- components do
        assert %{intro: intro} = SwDoc.load(name)
        assert intro != "", "#{name}.sw.md has no body before ## Sifa"
      end
    end

    test "every description, and the headings of every usage text, are in Kiswahili" do
      Gettext.put_locale(MojaUI.Host.Gettext, "sw")

      for %{"name" => name, "description" => english} = entry <- MojaUIDocs.Registry.components() do
        assert MojaUIDocs.Registry.description(entry) != english, "#{name}: #{english}"
        usage = MojaUIDocs.ComponentPage.usage(name, "sw") || ""
        refute usage =~ ~r/^## (Usage|Composition|Accessibility|Examples)$/m, name
      end
    end

    test "the icon page reads in Kiswahili on sw and in English on en", %{conn: conn} do
      english = "Markup only, no JavaScript."
      kiswahili = "Ni HTML tu, bila JavaScript."

      {:ok, view, _html} = live(conn, "/components/icon?locale=sw")
      html = render(view)
      assert has_element?(view, "#component", kiswahili)

      assert has_element?(
               view,
               "#attrs-icon tr[data-attr=name]",
               "Jina la Lucide lililojengwa ndani"
             )

      assert has_element?(view, "#keyboard", "Haina kitufe chake chenyewe")
      refute html =~ english
      refute html =~ "A built-in Lucide name"
      refute html =~ "No keys of its own"
      # Names of attributes and code stay as they are.
      assert has_element?(view, "#attrs-icon tr[data-attr=class]")
      assert html =~ "size-4 shrink-0"

      {:ok, view, _html} = live(build_conn(), "/components/icon?locale=en")
      html = render(view)
      assert has_element?(view, "#component", english)
      assert has_element?(view, "#attrs-icon tr[data-attr=name]", "A built-in Lucide name")
      assert has_element?(view, "#keyboard", "No keys of its own")
      refute html =~ kiswahili
    end

    test "a file is read per function, with the key table and the note" do
      sw =
        SwDoc.parse("""
        Utangulizi.

        ## Sifa

        - `id`: Kitambulisho cha mzizi.

        ### select_item

        - `id`: Kitambulisho cha kipengee.

        ## Kibodi

        Mtindo: Select-Only Combobox

        | Kitufe | Kitendo |
        | --- | --- |
        | `Enter` | Hufungua orodha. |

        Tahadhari.
        """)

      assert sw.intro == "Utangulizi."
      assert SwDoc.attr_doc(sw, :select, "id") == "Kitambulisho cha mzizi."
      assert SwDoc.attr_doc(sw, :select_item, "id") == "Kitambulisho cha kipengee."
      assert SwDoc.attr_doc(sw, :select, "other") == nil

      assert sw.keyboard == %{
               pattern: "Select-Only Combobox",
               rows: [["`Enter`", "Hufungua orodha."]],
               note: "Tahadhari."
             }
    end

    test "every registry file writes the pattern as Mtindo:; Muundo: is still read" do
      # `<name>.usage.sw.md` is a page's Usage section, not a reference body.
      for path <- Path.wildcard(Path.join(SwDoc.dir(), "*.sw.md")),
          not String.ends_with?(path, ".usage.sw.md") do
        text = File.read!(path)
        refute text =~ ~r/^Muundo:/m, "#{Path.basename(path)} uses Muundo:, write Mtindo:"
        assert text =~ ~r/^Mtindo: \S/m, "#{Path.basename(path)} has no Mtindo: line"
      end

      old = SwDoc.parse("## Kibodi\n\nMuundo: Tooltip\n")
      assert old.keyboard.pattern == "Tooltip"
    end
  end

  describe "guides" do
    test "a guide page renders in both languages", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/docs/installation?locale=en")
      assert has_element?(view, "#guide h1", "Installation")

      {:ok, view, _html} = live(build_conn(), "/docs/installation?locale=sw")
      assert has_element?(view, "#guide h1", "Usakinishaji")
    end

    test "every guide in the navigation has a page in both languages", %{conn: conn} do
      for {slug, _title} <- MojaUIDocsWeb.GuideLive.pages(), locale <- ~w(en sw) do
        path = Application.app_dir(:moja_ui_docs, "priv/guides/#{locale}/#{slug}.md")
        assert File.exists?(path), "missing #{path}"
      end

      {:ok, view, _html} = live(conn, "/docs/dark-mode")
      assert has_element?(view, ~s(#docs-nav a[href="/docs/dark-mode"][aria-current="page"]))
    end

    test "an unknown guide is a 404", %{conn: conn} do
      assert_error_sent 404, fn -> get(conn, "/docs/nope") end
      assert_error_sent 404, fn -> get(conn, "/docs/..%2Fen%2Finstallation") end
    end
  end
end
