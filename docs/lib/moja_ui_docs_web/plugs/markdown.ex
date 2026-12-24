defmodule MojaUIDocsWeb.Plugs.Markdown do
  @moduledoc """
  Answers `<path>.md` with the page as Markdown (`MojaUIDocs.Markdown`), in the
  language of `?locale=` or the visitor's session. `/index.md` is the home page.
  A page that has no Markdown goes on to the router, which answers 404.
  """
  @behaviour Plug
  import Plug.Conn

  alias MojaUIDocsWeb.Plugs.Locale

  @impl Plug
  def init(opts), do: opts

  @impl Plug
  def call(%{method: method, request_path: path} = conn, _opts) when method in ["GET", "HEAD"] do
    if String.ends_with?(path, ".md"),
      do: answer(conn, String.trim_trailing(path, ".md")),
      else: conn
  end

  def call(conn, _opts), do: conn

  defp answer(conn, path) do
    localized = conn |> fetch_session() |> Locale.call([])
    path = if path == "/index", do: "/", else: path

    case MojaUIDocs.Markdown.page(path, localized.assigns.locale) do
      nil ->
        conn

      text ->
        localized
        |> put_resp_content_type("text/markdown")
        |> send_resp(200, text)
        |> halt()
    end
  end
end
