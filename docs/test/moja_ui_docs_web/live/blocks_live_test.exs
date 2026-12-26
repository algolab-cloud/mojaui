defmodule MojaUIDocsWeb.BlocksLiveTest do
  use MojaUIDocsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  alias MojaUIDocs.Registry

  test "every block of the registry is on one of the pages, in a frame that exists", %{conn: conn} do
    shown =
      for group <- ~w(sidebar sign-in sign-up dashboard app) do
        {:ok, _view, html} = live(conn, "/blocks/#{group}?locale=en")
        html |> LazyHTML.from_document() |> LazyHTML.query("iframe") |> LazyHTML.attribute("src")
      end
      |> List.flatten()

    names = for %{"block" => true, "name" => name} <- Registry.components(), do: name
    assert length(shown) == length(names)

    for name <- names do
      assert src = Enum.find(shown, &String.starts_with?(&1, "/examples/#{name}/basic?frame="))
      assert conn |> get(src) |> html_response(200) =~ "min-h-svh"
    end
  end

  # Missing: run `node scripts/block-pictures.mjs` with the site running.
  test "every block has its two pictures for a phone, and no picture is left over", %{conn: conn} do
    names = for %{"block" => true, "name" => name} <- Registry.components(), do: name
    dir = Application.app_dir(:moja_ui_docs, "priv/static/images/blocks")

    assert Enum.sort(File.ls!(dir)) ==
             Enum.sort(for n <- names, t <- ~w(light dark), do: "#{n}-#{t}.webp")

    {:ok, view, _html} = live(conn, "/blocks/sign-in?locale=en")
    picture = ~s(#block-sign_in_simple a[href="/components/sign_in_simple"] img)
    assert has_element?(view, picture <> ~s([src^="/images/blocks/sign_in_simple-light"]))
    assert has_element?(view, picture <> ~s([src^="/images/blocks/sign_in_simple-dark"]))
  end

  test "the row of kinds patches, and the page says which it is", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/blocks?locale=en")
    assert has_element?(view, ~s(#blocks-nav a[aria-current=page]), "Featured")
    view |> element("#blocks-nav a", "Sign in") |> render_click()
    assert_patch(view, "/blocks/sign-in")
    assert page_title(view) =~ "Blocks: Sign in"
    refute has_element?(view, "#block-dashboard_simple")

    {:ok, view, _html} = live(build_conn(), "/blocks/sign-in?locale=sw")
    assert has_element?(view, "h1", "Skrini nzima, tayari kubadilishwa")
  end

  test "a kind that does not exist is a 404" do
    assert_raise MojaUIDocs.NotFoundError, fn -> live(build_conn(), "/blocks/none") end
  end

  test "only the files of the block can be read", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/blocks/sign-in?locale=en")
    block = "#block-sign_in_simple"
    view |> element("#{block} button[value=code]") |> render_click()
    assert has_element?(view, "#{block} [data-slot=code-block]", "MyAppWeb.SignInSimpleBasic")

    file = element(view, ~s(#{block} button[phx-value-file="sign_in_simple"]))
    render_click(file, %{"file" => "../registry"})
    assert has_element?(view, "#{block} [data-slot=code-block]", "MyAppWeb.SignInSimpleBasic")

    render_click(file)

    assert has_element?(
             view,
             "#{block} [data-slot=code-block]",
             "MyAppWeb.Components.UI.SignInSimple do"
           )
  end
end
