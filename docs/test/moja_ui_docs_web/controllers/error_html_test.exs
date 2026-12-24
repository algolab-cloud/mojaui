defmodule MojaUIDocsWeb.ErrorHTMLTest do
  use MojaUIDocsWeb.ConnCase, async: true

  # Bring render_to_string/4 for testing custom views
  import Phoenix.Template, only: [render_to_string: 4]

  test "the pages are whole documents, in the language of the visitor" do
    html = render_to_string(MojaUIDocsWeb.ErrorHTML, "404", "html", [])
    assert html =~ "<!DOCTYPE html>"
    assert html =~ ~s(<html phx-r lang="en">)
    assert html =~ "Page not found"
    assert html =~ ~s(href="/components")

    conn = %{Phoenix.ConnTest.build_conn() | query_string: "locale=sw"}
    html = render_to_string(MojaUIDocsWeb.ErrorHTML, "404", "html", conn: conn)
    assert html =~ ~s(lang="sw")
    assert html =~ "Ukurasa haupatikani"

    html = render_to_string(MojaUIDocsWeb.ErrorHTML, "500", "html", [])
    assert html =~ "Something went wrong"
  end

  test "an unknown address and an unknown component get the 404 page", %{conn: conn} do
    assert conn |> get("/no-such-page") |> html_response(404) =~ "Page not found"

    for path <- ["/components/no_such_component_x", "/components/nope.md"] do
      {404, _headers, html} = assert_error_sent(404, fn -> get(conn, path) end)
      assert html =~ "Page not found"
    end

    # The choice of language is in the session, which the router never read here.
    conn = conn |> get("/components?locale=sw") |> recycle()
    assert conn |> get("/no-such-page") |> html_response(404) =~ "Ukurasa haupatikani"
  end
end
