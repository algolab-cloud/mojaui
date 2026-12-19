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

      {:ok, view, _html} = live(conn, "/?locale=en")
      assert has_element?(view, "#home-components [data-description]", english)

      {:ok, view, html} = live(build_conn(), "/?locale=sw")
      assert has_element?(view, "#home-components [data-description]", kiswahili)
      refute html =~ english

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
