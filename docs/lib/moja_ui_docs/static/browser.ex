defmodule MojaUIDocs.Static.Browser do
  @moduledoc """
  What stands for the server when the site's code runs in the reader's browser
  (`MojaUIDocs.Static.Compiler`): this module is compiled to JavaScript with the rest.

  `replaced/0` names the few functions of the app that cannot run there, because they read a
  file, check a signature or draw the frame of the page, and what is called in their place.
  """
  use Phoenix.Component
  use Gettext, backend: MojaUIDocs.Gettext

  alias MojaUI.Theme
  alias MojaUIDocsWeb.Plugs.{Locale, SiteTheme}
  alias Phoenix.LiveView.{Rendered, Route, Session}

  @doc "Functions of the app and what the browser calls in their place."
  def replaced do
    %{
      {Phoenix.LiveView.Session, :verify_session, 4} => {__MODULE__, :session, 4},
      {Phoenix.LiveView.Route, :live_link_info_without_checks, 3} => {__MODULE__, :route, 3},
      {Phoenix.LiveView.Route, :live_link_info!, 3} => {__MODULE__, :route, 3},
      {MojaUIDocsWeb.Layouts, :app, 1} => {__MODULE__, :app, 1},
      {MojaUIDocs.Examples, :source, 2} => {__MODULE__, :example_source, 2},
      {MojaUIDocs.Examples, :component_source, 1} => {__MODULE__, :component_source, 1},
      {MojaUIDocs.GoEdition, :example, 2} => {__MODULE__, :go_example, 2},
      {MojaUIDocs.Nav, :search, 0} => {__MODULE__, :search, 0},
      {MojaUIDocs.PretendChat, :other_reply, 0} => {__MODULE__, :other_reply, 0}
    }
  end

  @doc """
  Functions whose answers come with the page: the export writes down what they answered while
  it rendered the page, and the browser finds the answer by the arguments. Beside each is what
  the export keeps of the answer.
  """
  def recorded do
    %{
      # The sources are files of their own.
      {MojaUIDocs.Examples, :for_component, 1} => fn list ->
        Enum.map(list, &%{&1 | source: ""})
      end,
      {MojaUIDocs.Examples, :titles, 1} => & &1,
      {MojaUIDocs.Examples, :component_source?, 1} => & &1,
      {MojaUIDocsWeb.ChartsLive, :charts, 1} => & &1
    }
  end

  @doc "The session of a view. Nothing is signed: the reader has only their own page."
  def session(_endpoint, "lv:" <> id, _token, _static) do
    %{view: view, session: session, routed?: routed?} = page().views[id]

    {:ok,
     %Session{
       id: id,
       view: view,
       root_view: view,
       session: session,
       router: if(routed?, do: MojaUIDocsWeb.Router),
       route_required?: routed?,
       live_session_name: :docs,
       sticky?: false
     }}
  end

  @doc "The page itself is the one route there is: every other address is another file."
  def route(_endpoint, _router, uri) do
    uri = if is_binary(uri), do: URI.parse(uri), else: uri
    query = if uri.query, do: Plug.Conn.Query.decode(uri.query), else: %{}
    %{paths: paths, view: view} = page().route
    path = String.split(uri.path || "/", "/", trim: true)

    found =
      Enum.find_value(paths, fn {pattern, params} ->
        match(String.split(pattern, "/", trim: true), path, params)
      end)

    case found do
      nil ->
        {:external, uri}

      params ->
        {:internal,
         %Route{
           view: view,
           uri: uri,
           path: path,
           live_session: %{
             name: :docs,
             extra: %{
               on_mount: [
                 %{id: {Locale, :default}, stage: :mount, function: &Locale.on_mount/4}
               ]
             }
           },
           params: Map.merge(query, params)
         }}
    end
  end

  # `/themes/:preset` and the like, as the router writes them.
  defp match([":" <> name | pattern], [value | path], params),
    do: match(pattern, path, Map.put(params, name, URI.decode(value)))

  defp match([part | pattern], [part | path], params), do: match(pattern, path, params)
  defp match([], [], params), do: params
  defp match(_, _, _), do: nil

  @doc """
  The frame of a page (`Layouts.app/1`): what the export wrote stays as it is around the
  content, which is alive, and the toasts.
  """
  def app(assigns) do
    [before, between, rest] = page().frame

    %Rendered{
      static: [before, between, rest],
      dynamic: fn _track? ->
        [content(assigns), toaster(assigns)]
      end,
      fingerprint: 1,
      root: false,
      caller: :not_available
    }
  end

  defp content(assigns), do: ~H"{render_slot(@inner_block)}"

  @doc false
  def toaster(assigns),
    do: ~H"""
    <MojaUI.Components.Sonner.toaster id="toaster" flash={@flash} />
    """

  @doc "The source of an example, from the file that the export put beside the pages."
  def example_source(component, example),
    do: file("r/examples/" <> normal(component) <> "/" <> normal(example) <> ".ex")

  def go_example(component, example),
    do: file("r/go/" <> normal(component) <> "/" <> normal(example) <> ".templ")

  def component_source(name), do: file("r/components/" <> normal(name) <> ".ex")

  defp normal(name), do: String.replace(name, "-", "_")

  @doc "The list of the search, in the page's language."
  def search, do: data("search-" <> Gettext.get_locale(MojaUIDocs.Gettext) <> ".json")

  @doc false
  def other_reply do
    dgettext(
      "pages",
      "I only pretend: there is no model behind this page, and what you write goes nowhere. I have an answer to three questions, which you find above the field.\n\nBut everything around me is real. Stop me in the middle, try the keyboard, or copy an answer. This copy runs in your browser, so a reload starts a new conversation; on a Phoenix server it goes on in its own process."
    )
  end

  @doc """
  A request that is no page: the answer that the controllers of the site give.

    * `{:download, name, type, text}`
    * `{:theme, code, css, path}` keeps a theme for the site and goes to a page of it
    * `nil`: not ours
  """
  def request(["theme", code, "moja_ui.css"], _params) do
    with {:ok, theme} <- Theme.decode(code),
         do: {:download, "moja_ui.css", "text/css", MojaUIDocs.ThemeBuilder.file(theme)}
  end

  def request(["theme", code, "use"], _params) do
    with {:ok, theme} <- Theme.decode(code),
         do: {:theme, Theme.encode(theme), SiteTheme.style(theme), "/"}
  end

  def request(["theme", "stop"], params), do: {:theme, nil, nil, params["to"] || "/"}
  def request(_path, _params), do: nil

  # Answered by the runtime (assets/static/static.js).
  @doc false
  def page, do: :erlang.nif_error(:browser)
  @doc false
  def file(_path), do: :erlang.nif_error(:browser)
  @doc false
  def data(_path), do: :erlang.nif_error(:browser)
end
