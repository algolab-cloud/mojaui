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

    assert has_element?(view, ~s(#own a[href="/components"]), "#{length(components)} components")
    assert has_element?(view, ~s(#own a[href="/blocks"]), "#{length(blocks)} blocks")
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
    form = "#wall-pay"

    view |> element(form) |> render_submit(%{"method" => "mobile", "phone" => "07"})
    assert has_element?(view, "#wall-pay-help.text-destructive", "at least 9 digits")

    view |> element(form) |> render_change(%{"method" => "bank"})
    refute has_element?(view, "#wall-pay-phone")

    view |> element(form) |> render_submit(%{"method" => "bank"})
    assert has_element?(view, "#wall-paid", "no money moved")
  end

  test "a message gets an answer, as text, and the list stays short", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/?locale=en")

    for n <- 1..15 do
      view |> element("form[phx-submit=send]") |> render_submit(%{"text" => "<b>no #{n}</b>"})
    end

    assert has_element?(view, "#wall-chat-list", "<b>no 15</b>")
    refute has_element?(view, "#wall-chat-list b")
    assert has_element?(view, "#wall-chat-list", "over LiveView")

    count = view |> render() |> LazyHTML.from_document()
    items = LazyHTML.query(count, ~s(#wall-chat-list > *))
    assert Enum.count(items) == 20
  end

  test "the filter of the calls leaves the missed ones", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/?locale=en")
    assert has_element?(view, "#wall-calls", "Juma Kessy")
    view |> element(~s(button[phx-click=calls][value=missed])) |> render_click()
    refute has_element?(view, "#wall-calls", "Juma Kessy")
    assert has_element?(view, "#wall-calls", "Zawadi Mrema")
  end
end
