defmodule MojaUIDocsWeb.ColorsLiveTest do
  use MojaUIDocsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  test "the form of the colours is in the address", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/colors?locale=en")
    assert has_element?(view, ~s(#copy-red-500[data-copy="#fb2c36"]))
    view |> element("#colors a", "RGB") |> render_click()
    assert_patch(view, "/colors?format=rgb")
    assert has_element?(view, ~s|#copy-red-500[data-copy="rgb(251 44 54)"]|, "251 44 54")
  end

  test "a form that does not exist is hex", %{conn: conn} do
    {:ok, view, _html} = live(conn, "/colors?format=cmyk&locale=sw")
    assert has_element?(view, ~s(#copy-red-500[data-copy="#fb2c36"]))
    assert has_element?(view, "h1", "Kila rangi ya Tailwind")
  end
end
