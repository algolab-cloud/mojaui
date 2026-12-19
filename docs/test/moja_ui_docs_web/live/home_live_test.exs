defmodule MojaUIDocsWeb.HomeLiveTest do
  use MojaUIDocsWeb.ConnCase

  import Phoenix.LiveViewTest

  test "GET / renders the home LiveView", %{conn: conn} do
    {:ok, view, html} = live(conn, ~p"/")
    assert html =~ "MojaUI"
    assert has_element?(view, "#home h1", "MojaUI")
  end
end
