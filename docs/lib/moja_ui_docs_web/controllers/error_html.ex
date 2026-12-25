defmodule MojaUIDocsWeb.ErrorHTML do
  @moduledoc """
  The error pages. They are whole documents with no LiveView, so they work when
  the rest does not. The language is the visitor's.
  """
  use MojaUIDocsWeb, :html
  use Gettext, backend: MojaUIDocs.Gettext

  alias MojaUI.Components.Button

  alias MojaUIDocsWeb.Plugs.Locale

  def render(template, assigns) when template in ["404.html", "500.html"] do
    locale = locale(assigns)
    Locale.put_locale(locale)
    [code, _] = String.split(template, ".")

    error(%{code: code, locale: locale, __changed__: nil})
  end

  def render(template, _assigns), do: Phoenix.Controller.status_message_from_template(template)

  # An unknown address never reached the locale plug; the session still knows.
  defp locale(%{conn: %Plug.Conn{assigns: %{locale: locale}}}), do: locale

  defp locale(%{conn: %Plug.Conn{} = conn}) do
    conn = Plug.Conn.fetch_query_params(conn)

    session =
      if Map.has_key?(conn.private, :plug_session_fetch) or
           Map.has_key?(conn.private, :plug_session),
         do: conn |> Plug.Conn.fetch_session() |> Plug.Conn.get_session("locale")

    Enum.find([conn.query_params["locale"], session], "en", &(&1 in Locale.locales()))
  rescue
    _ -> "en"
  end

  defp locale(_), do: "en"

  defp error(assigns) do
    ~H"""
    <!DOCTYPE html>
    <html lang={@locale}>
      <head>
        <meta charset="utf-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
        <meta name="robots" content="noindex" />
        <title>{title(@code)} · MojaUI</title>
        <MojaUIDocsWeb.Layouts.theme_script />
        <link rel="stylesheet" href={~p"/assets/css/app.css"} />
      </head>
      <body class="flex min-h-svh flex-col bg-background text-foreground antialiased">
        <header class="mx-auto flex h-14 w-full max-w-[90rem] items-center px-4 lg:px-6">
          <a href="/" class="inline-flex h-9 items-center gap-2 rounded-md px-1 font-semibold lg:px-2">
            <span class="inline-flex size-6 items-center justify-center rounded-sm bg-primary text-xs text-primary-foreground">
              M
            </span>
            <span>MojaUI</span>
          </a>
        </header>
        <main class="mx-auto flex w-full max-w-160 flex-1 flex-col items-center justify-center px-4 pb-32 text-center">
          <p class="font-mono text-sm text-muted-foreground">{@code}</p>
          <h1 class="mt-3 text-3xl font-semibold tracking-tight">{title(@code)}</h1>
          <p class="mt-3 text-balance text-muted-foreground">{text(@code)}</p>
          <div class="mt-8 flex flex-wrap justify-center gap-2">
            <Button.button href="/components">{dgettext("docs", "See the components")}</Button.button>
            <Button.button href="/docs/installation" variant="outline">
              {dgettext("docs", "Read the docs")}
            </Button.button>
          </div>
        </main>
      </body>
    </html>
    """
  end

  defp title("404"), do: dgettext("docs", "Page not found")
  defp title("500"), do: dgettext("docs", "Something went wrong")

  defp text("404"),
    do:
      dgettext(
        "docs",
        "There is no page at this address. It may have moved, or the link is wrong."
      )

  defp text("500"),
    do: dgettext("docs", "The page could not be shown. Try again in a moment.")
end
