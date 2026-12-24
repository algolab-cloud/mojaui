defmodule MojaUIDocsWeb.Plugs.SiteTheme do
  @moduledoc """
  A theme tried on the whole docs site. The preset code is in the session
  (`MojaUIDocsWeb.ThemeController` puts it there), and the root layouts write its rules
  into the page, so there is no flash of the usual look.
  """
  @behaviour Plug

  import Plug.Conn

  alias MojaUI.Theme

  @key "site_theme"

  @impl Plug
  def init(opts), do: opts

  @impl Plug
  def call(conn, _opts) do
    case conn |> get_session(@key) |> Theme.decode() do
      {:ok, theme} ->
        conn
        |> assign(:site_theme, Theme.encode(theme))
        |> assign(:site_theme_css, style(theme))

      {:error, _} ->
        conn
    end
  end

  @doc "The rules of a theme for a `<style>` element."
  @spec style(Theme.t()) :: String.t()
  def style(theme), do: Theme.font_css(theme) <> Theme.css(theme)

  @doc "Keeps a code for the session, or forgets it (`nil`)."
  @spec keep(Plug.Conn.t(), String.t() | nil) :: Plug.Conn.t()
  def keep(conn, nil), do: delete_session(conn, @key)
  def keep(conn, code), do: put_session(conn, @key, code)
end
