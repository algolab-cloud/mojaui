defmodule MojaUI.Examples.DocsFixture.Ticking do
  @moduledoc false
  use MojaUIDocs.Example

  def title, do: dgettext("examples", "Ticking")
  def tick?, do: true

  @impl true
  def render(assigns) do
    ~H"""
    <p id="ticks">{@tick}</p>
    """
  end
end

defmodule MojaUIDocsWeb.ExampleLiveTest do
  use MojaUIDocsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  test "the icon example renders with no chrome", %{conn: conn} do
    {:ok, view, html} = live(conn, "/examples/icon/basic")
    assert has_element?(view, "#example-root svg[aria-hidden=true]")
    refute html =~ ~s(id="docs-nav")
    refute html =~ ~s(id="theme-toggle")
    assert html =~ "bg-background"
    assert html =~ "window.__mojaPushes"
  end

  test "?theme=dark and ?theme=light are passed to the document", %{conn: conn} do
    {:ok, _view, html} = live(conn, "/examples/icon/basic?theme=dark")
    assert html =~ ~s(data-theme-forced="dark")

    {:ok, _view, html} = live(build_conn(), "/examples/icon/basic?theme=light")
    assert html =~ ~s(data-theme-forced="light")

    {:ok, _view, html} = live(build_conn(), "/examples/icon/basic?theme=pink")
    refute html =~ "data-theme-forced="
  end

  test "a missing example or component is a 404", %{conn: conn} do
    assert_error_sent 404, fn -> get(conn, "/examples/icon/nope") end
    assert_error_sent 404, fn -> get(build_conn(), "/examples/no_such_widget/basic") end
    assert_error_sent 404, fn -> get(build_conn(), "/examples/Icon/basic") end
  end

  test "a ticking example gets tick: n from the route", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/examples/docs-fixture/ticking")
    assert has_element?(view, "#ticks", "0")

    send(view.pid, :tick)
    send(view.pid, :tick)
    # send_update/3 is handled after the ticks; a render waits for it.
    _ = render(view)
    assert has_element?(view, "#ticks", "2")
  end

  test "an example's title follows the locale", %{conn: conn} do
    {:ok, _view, html} = live(conn, "/examples/icon/basic?locale=en")
    assert html =~ "<title"
    assert html =~ "Built-in icons"
  end
end
