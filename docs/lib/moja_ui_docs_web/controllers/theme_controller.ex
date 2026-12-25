defmodule MojaUIDocsWeb.ThemeController do
  @moduledoc """
  What the theme builder needs outside its LiveView: the theme file to download, and the
  switch that puts a theme on the whole site and takes it off again.
  """
  use MojaUIDocsWeb, :controller

  alias MojaUI.Theme
  alias MojaUIDocsWeb.Plugs.SiteTheme

  @doc "`moja_ui.css` with the values of a preset."
  def download(conn, %{"code" => code}) do
    case Theme.decode(code) do
      {:ok, theme} ->
        send_download(conn, {:binary, MojaUIDocs.ThemeBuilder.file(theme)},
          filename: "moja_ui.css",
          content_type: "text/css"
        )

      {:error, _} ->
        raise MojaUIDocs.NotFoundError, "no theme #{inspect(code)}"
    end
  end

  @doc "Uses a preset on this site, for this visitor."
  def use_here(conn, %{"code" => code}) do
    case Theme.decode(code) do
      {:ok, _} -> conn |> SiteTheme.keep(code) |> redirect(to: ~p"/")
      {:error, _} -> redirect(conn, to: ~p"/themes")
    end
  end

  @doc "Back to the site's own look, on the page the visitor was on."
  def stop(conn, params) do
    conn |> SiteTheme.keep(nil) |> redirect(to: local(params["to"]))
  end

  # Only a path of this site: `//host` and `/\\host` lead elsewhere.
  defp local("/" <> rest = path) do
    if rest =~ ~r{\A[\w-][\w/.-]*\z} or rest == "", do: path, else: "/"
  end

  defp local(_), do: "/"
end
