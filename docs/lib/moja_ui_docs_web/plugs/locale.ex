defmodule MojaUIDocsWeb.Plugs.Locale do
  @moduledoc """
  Picks the docs site's language: `?locale=en|sw`, kept in the session.

  The locale is set on both Gettext backends, `MojaUIDocs.Gettext` (the site's
  own text, domain `docs`) and `MojaUI.Host.Gettext` (the components' `moja_ui`
  domain and the examples' `examples` domain), so a page reads in one language.

  Use it as a plug in the browser pipeline, and as an `on_mount` hook in the
  live sessions, so the LiveView process gets the same locale:

      plug MojaUIDocsWeb.Plugs.Locale
      live_session :docs, on_mount: MojaUIDocsWeb.Plugs.Locale do
  """
  @behaviour Plug

  import Plug.Conn

  @locales ~w(en sw)
  @default "en"

  @doc "The locales the site is written in."
  @spec locales() :: [String.t()]
  def locales, do: @locales

  @impl Plug
  def init(opts), do: opts

  @impl Plug
  def call(conn, _opts) do
    conn = fetch_query_params(conn)
    locale = pick(conn.query_params["locale"], get_session(conn, "locale"))
    put_locale(locale)

    conn
    |> put_session("locale", locale)
    |> assign(:locale, locale)
  end

  @doc false
  # The search of the root layout is a LiveView with no route, so it has no path.
  def on_mount(:default, :not_mounted_at_router, session, socket) do
    locale = pick(nil, session["locale"])
    put_locale(locale)
    {:cont, Phoenix.Component.assign(socket, :locale, locale)}
  end

  def on_mount(:default, params, session, socket) do
    params = if is_map(params), do: params, else: %{}
    locale = pick(params["locale"], session["locale"])
    put_locale(locale)

    socket =
      socket
      |> Phoenix.Component.assign(:locale, locale)
      |> Phoenix.LiveView.attach_hook(:current_path, :handle_params, fn _params, uri, socket ->
        {:cont, Phoenix.Component.assign(socket, :current_path, URI.parse(uri).path)}
      end)

    {:cont, socket}
  end

  @doc """
  Sets `locale` on both Gettext backends in the calling process.
  """
  @spec put_locale(String.t()) :: :ok
  def put_locale(locale) when locale in @locales do
    Gettext.put_locale(MojaUIDocs.Gettext, locale)
    Gettext.put_locale(MojaUI.Host.Gettext, locale)
    :ok
  end

  defp pick(param, _session) when param in @locales, do: param
  defp pick(_param, session) when session in @locales, do: session
  defp pick(_param, _session), do: @default
end
