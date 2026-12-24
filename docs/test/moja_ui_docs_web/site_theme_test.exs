defmodule MojaUIDocsWeb.SiteThemeTest do
  use MojaUIDocsWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  alias MojaUI.Theme

  defp code(fields), do: Theme.encode(struct!(Theme, fields))

  describe "on this site" do
    test "every page wears it until it is taken off", %{conn: conn} do
      code = code(accent: "teal")
      refute conn |> get("/") |> html_response(200) =~ "site-theme-bar"

      conn = conn |> recycle() |> post("/theme/#{code}/use")
      assert redirected_to(conn) == "/"
      primary = "--primary: #{Theme.values(%Theme{accent: "teal"}).light["primary"]}"

      for path <- ["/?locale=en", "/components/button", "/examples/button/sizes"] do
        html = conn |> recycle() |> get(path) |> html_response(200)
        assert html =~ primary, path

        assert html =~ "You are trying a theme on this site." ==
                 (path != "/examples/button/sizes")
      end

      {:ok, view, _} = conn |> recycle() |> live("/themes/#{code}?locale=en")
      assert has_element?(view, "aside form[action='/theme/stop']", "Back to normal")

      conn = conn |> recycle() |> post("/theme/stop", %{"to" => "/components/button"})
      assert redirected_to(conn) == "/components/button"
      refute conn |> recycle() |> get("/") |> html_response(200) =~ primary
    end

    test "the way back never leads to another site", %{conn: conn} do
      for to <- [
            "//evil.example",
            "/\\evil.example",
            "https://evil.example",
            "/a//b\r\nx",
            nil,
            %{}
          ] do
        assert conn |> post("/theme/stop", %{"to" => to}) |> redirected_to() == "/", inspect(to)
      end
    end

    test "nonsense is not kept", %{conn: conn} do
      conn = post(conn, "/theme/rubbish/use")
      assert redirected_to(conn) == "/themes"
      assert get_session(conn, "site_theme") == nil
    end
  end
end
