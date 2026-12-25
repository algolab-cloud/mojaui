defmodule MojaUI.Installer.Project do
  @moduledoc """
  Facts about the host project the installer writes into.

  The installer tasks run inside the host, but they read the host's files rather
  than its compiled modules, so they work before the host compiles. Detection
  follows the layout `mix phx.new` generates:

    * the OTP app, from `app: :my_app` in `mix.exs`
    * the web module, from `defmodule MyAppWeb` in `lib/my_app_web.ex`
      (default `MyAppWeb`). In an umbrella the web app is itself called
      `my_app_web`, with its module in `lib/my_app_web.ex`
    * the Gettext backend, the module that has `use Gettext.Backend`
      (`lib/my_app_web/gettext.ex` first, then any file under `lib/`), or `nil`
    * `assets/css/app.css` and `assets/js/app.js`, when they exist

  The namespace (default `<WebModule>.Components.UI`) and the path (default
  `lib/<app>_web/components/ui`) come from the options, then from `moja_ui.json`
  when it exists (see `MojaUI.Installer.Manifest`).
  """

  defstruct root: nil,
            app: nil,
            web: nil,
            web_module: nil,
            gettext: nil,
            app_css: nil,
            app_js: nil,
            namespace: nil,
            path: nil

  @type t :: %__MODULE__{
          root: Path.t(),
          app: String.t(),
          web: String.t(),
          web_module: String.t(),
          gettext: String.t() | nil,
          app_css: Path.t() | nil,
          app_js: Path.t() | nil,
          namespace: String.t(),
          path: Path.t()
        }

  @doc """
  Detects the project in `root` (default: the current directory).

  Options: `:namespace` and `:path` override the defaults.

  Returns `{:error, message}` when `root` has no `mix.exs` or it names no app.
  """
  @spec detect(Path.t(), keyword()) :: {:ok, t()} | {:error, String.t()}
  def detect(root \\ File.cwd!(), opts \\ []) do
    root = Path.expand(root)

    with {:ok, app} <- detect_app(root) do
      web = detect_web(root, app)
      web_module = detect_web_module(root, web)

      {:ok,
       %__MODULE__{
         root: root,
         app: app,
         web: web,
         web_module: web_module,
         gettext: detect_gettext(root, web),
         app_css: existing(root, "assets/css/app.css"),
         app_js: existing(root, "assets/js/app.js"),
         namespace: opts[:namespace] || default_namespace(web_module),
         path: opts[:path] || default_path(web)
       }}
    end
  end

  @doc "The default namespace for a web module: `<WebModule>.Components.UI`."
  @spec default_namespace(String.t()) :: String.t()
  def default_namespace(web_module), do: web_module <> ".Components.UI"

  @doc "The default component path for a web folder: `lib/<web>/components/ui`."
  @spec default_path(String.t()) :: Path.t()
  def default_path(web), do: "lib/#{web}/components/ui"

  @doc "An absolute path inside the project for a path relative to its root."
  @spec abs(t(), Path.t()) :: Path.t()
  def abs(%__MODULE__{root: root}, rel), do: Path.join(root, rel)

  defp detect_app(root) do
    mix_exs = Path.join(root, "mix.exs")

    case File.read(mix_exs) do
      {:ok, body} ->
        case Regex.run(~r/\bapp:\s*:([a-z_][a-zA-Z0-9_]*)/, body) do
          [_, app] -> {:ok, app}
          nil -> {:error, "#{mix_exs} names no app (expected `app: :my_app`)"}
        end

      {:error, _} ->
        {:error, "no mix.exs in #{root}: run this task from the root of a Mix project"}
    end
  end

  # The web folder and file under `lib/`: `my_app_web`. The web app of an umbrella
  # is an app of that name, so nothing is added to it.
  defp detect_web(root, app) do
    if String.ends_with?(app, "_web") and
         File.regular?(Path.join(root, "lib/#{app}.ex")) and
         not File.regular?(Path.join(root, "lib/#{app}_web.ex")),
       do: app,
       else: app <> "_web"
  end

  defp detect_web_module(root, web) do
    with {:ok, body} <- File.read(Path.join(root, "lib/#{web}.ex")),
         [_, module] <- Regex.run(~r/^\s*defmodule\s+([A-Z][\w.]*)\s+do/m, body) do
      module
    else
      _ -> Macro.camelize(web)
    end
  end

  defp detect_gettext(root, web) do
    preferred = Path.join(root, "lib/#{web}/gettext.ex")

    others =
      root
      |> Path.join("lib/**/*.ex")
      |> Path.wildcard()
      |> Enum.sort()
      |> List.delete(preferred)

    Enum.find_value([preferred | others], fn path ->
      with {:ok, body} <- File.read(path),
           true <- body =~ ~r/use\s+Gettext\.Backend\b/,
           [_, module] <- Regex.run(~r/^\s*defmodule\s+([A-Z][\w.]*)\s+do/m, body) do
        module
      else
        _ -> nil
      end
    end)
  end

  defp existing(root, rel), do: if(File.exists?(Path.join(root, rel)), do: rel)
end
