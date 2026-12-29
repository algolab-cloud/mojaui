defmodule MojaUIDocsWeb.HomeLiveTest do
  use MojaUIDocsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  test "the headline, the two buttons and no side navigation", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/?locale=en")
    assert has_element?(view, "#home h1", "Your own component library for LiveView")
    assert has_element?(view, ~s(#home a[href="/docs/installation"]), "Get started")
    assert has_element?(view, ~s(#home a[href="/components"]), "See the components")
    refute has_element?(view, "#docs-nav")

    {:ok, view, _html} = live(build_conn(), "/?locale=sw")
    assert has_element?(view, "#home h1", "Maktaba yako mwenyewe")
  end

  test "the counts are those of the registry", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/?locale=en")

    {blocks, components} =
      MojaUIDocs.Registry.components()
      |> Enum.reject(& &1["docs_only"])
      |> Enum.split_with(& &1["block"])

    assert has_element?(view, ~s(#home a[href="/components"]), "#{length(components)} components")
    assert has_element?(view, ~s(#home a[href="/blocks"]), "#{length(blocks)} blocks")
  end

  test "the changelogs say the registry's numbers" do
    n = MojaUIDocs.Registry.counts()

    # The file on disk cannot count for itself: when this fails, copy the line.
    assert File.read!(Path.expand("../../../../CHANGELOG.md", __DIR__)) =~
             "\n#{n.entries} registry entries (#{n.components} components, #{n.blocks} blocks, " <>
               "#{n.patterns} patterns, #{n.pages} page), #{n.widgets} widgets, " <>
               "#{n.examples} examples.\n"

    assert MojaUIDocs.Guides.read("changelog", "en") =~
             "#{n.components} components, #{n.blocks} blocks and #{n.widgets} widgets."

    assert MojaUIDocs.Guides.read("changelog", "sw") =~
             "Vijenzi #{n.components}, sehemu tayari #{n.blocks} na wijeti #{n.widgets}."
  end

  test "the payment form checks the number, then says it is done", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/?locale=en")
    form = "#tiles-pay"

    view |> element(form) |> render_submit(%{"method" => "mobile", "phone" => "07"})
    assert has_element?(view, "#tiles-pay-help.text-destructive", "at least 9 digits")

    view |> element(form) |> render_change(%{"method" => "bank"})
    refute has_element?(view, "#tiles-pay-phone")

    view |> element(form) |> render_submit(%{"method" => "bank"})
    assert has_element?(view, "#tiles-paid", "no money moved")
  end

  test "a message gets an answer, as text, and the list stays short", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/?locale=en")

    for n <- 1..15 do
      view |> element("form[phx-submit=send]") |> render_submit(%{"text" => "<b>no #{n}</b>"})
    end

    assert has_element?(view, "#tiles-chat-list", "<b>no 15</b>")
    refute has_element?(view, "#tiles-chat-list b")
    assert has_element?(view, "#tiles-chat-list", "over LiveView")

    count = view |> render() |> LazyHTML.from_document()
    items = LazyHTML.query(count, ~s(#tiles-chat-list > *))
    assert Enum.count(items) == 20
  end

  test "a filter hides the other tiles and keeps what was done in them", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/?locale=en")
    view |> element("#tiles-pay") |> render_change(%{"method" => "bank"})
    view |> element(~s(#play button[data-value=drag])) |> render_click()

    assert has_element?(view, "#tiles-tile-sortable.flex")
    assert has_element?(view, "#tiles-tile-card.hidden:not(.flex)")

    view |> element(~s(#play button[data-value=all])) |> render_click()
    assert has_element?(view, "#tiles-tile-card.flex")
    refute has_element?(view, "#tiles-pay-phone")
  end

  test "each tile's component is in the registry, and each filter has tiles", %{conn: conn} do
    for name <- MojaUIDocsWeb.HomeTiles.names(), do: assert(MojaUIDocs.Registry.get(name))

    {:ok, view, _html} = live(conn, "/")

    for kind <- ~w(new press drag type choose) do
      view |> element(~s(#play button[data-value=#{kind}])) |> render_click()
      assert has_element?(view, "[data-tile].flex"), "no tile under #{kind}"
    end
  end

  test "a colour changes the sample and the way to the builder", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/?locale=en")
    before = view |> element("#theme-css") |> render()
    view |> element(~s(#theme button[value=violet])) |> render_click()
    assert has_element?(view, ~s(#theme button[value=violet][aria-pressed=true]))
    assert view |> element("#theme-css") |> render() != before

    {:ok, theme} = MojaUI.Theme.put(%MojaUI.Theme{}, :accent, "violet")
    {:ok, theme} = MojaUI.Theme.put(theme, :charts, "violet")
    {:ok, theme} = MojaUI.Theme.put(theme, :radius, "medium")
    assert has_element?(view, ~s(#theme a[href="/themes/#{MojaUI.Theme.encode(theme)}"]))
  end

  test "the sponsor is named, and the foot has the site's pages", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/?locale=en")
    assert has_element?(view, ~s(#sponsor svg[aria-label="Algolab"]))
    assert has_element?(view, ~s(footer a[href="/docs/installation"]))
  end
end
