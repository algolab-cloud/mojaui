defmodule MojaUIDocsWeb.SiteController do
  @moduledoc """
  The files for machines: `/llms.txt`, `/sitemap.xml` and `/robots.txt`. The
  first follows `?locale=`; the sitemap names both languages of each page.
  """
  use MojaUIDocsWeb, :controller

  alias MojaUIDocsWeb.Plugs.Locale

  # A reader who cuts the end off an address gets the first guide.
  def docs(conn, _params), do: redirect(conn, to: ~p"/docs/introduction")

  def llms(conn, params) do
    Locale.put_locale(if params["locale"] in Locale.locales(), do: params["locale"], else: "en")
    text(conn, MojaUIDocs.Markdown.site_index(MojaUIDocsWeb.Endpoint.url()))
  end

  def robots(conn, _params) do
    text(conn, """
    User-agent: *
    Disallow: /examples/
    Disallow: /theme-preview/

    Sitemap: #{MojaUIDocsWeb.Endpoint.url()}/sitemap.xml
    """)
  end

  def sitemap(conn, _params) do
    base = MojaUIDocsWeb.Endpoint.url()

    urls =
      for %{path: path} <- MojaUIDocs.Nav.all() do
        links =
          for locale <- Locale.locales() do
            ~s(<xhtml:link rel="alternate" hreflang="#{locale}" href="#{base}#{path}?locale=#{locale}"/>)
          end

        ["<url><loc>", base, path, "</loc>", links, "</url>\n"]
      end

    conn
    |> put_resp_content_type("application/xml")
    |> send_resp(200, [
      ~s(<?xml version="1.0" encoding="UTF-8"?>\n),
      ~s(<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" ),
      ~s(xmlns:xhtml="http://www.w3.org/1999/xhtml">\n),
      urls,
      "</urlset>\n"
    ])
  end
end
