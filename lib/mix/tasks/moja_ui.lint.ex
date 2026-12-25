defmodule Mix.Tasks.MojaUi.Lint do
  @shortdoc "Checks component source against the MojaUI rules"

  @moduledoc """
  Checks component source files against the rules in `CONVENTIONS.md`.

      mix moja_ui.lint [paths] [--registry] [--format text|json]

  With no paths, it lints the directory the components are in: the `path` of
  `moja_ui.json`, or `lib/<app>_web/components/ui`.
  With `--registry`, it lints `priv/registry/components` and
  `priv/registry/examples` (this is what the repository's own CI runs). Paths
  may be files or directories; `.ex` and `.heex` files are read.

  Each hit is printed as `path:line: [id] message`. The task exits with status 1
  when there is any hit, and 0 when there is none.

  ## Options

    * `--registry` - lint the registry directories instead of the host's
    * `--format` - `text` (the default) or `json`. JSON prints one array of
      `{"path", "line", "id", "message"}` objects and nothing else

  ## Rules

  `palette`, `hex`, `radius-arbitrary`, `radius-bare`, `ring-opacity`,
  `focus-pair`, `ui-tag-outside-sdk-root`, `ui-tag-outside-components`,
  `verified-route`, `hook-name` and `bare-text`. See `MojaUI.Lint` for what
  each one looks for and what the lint does not read.
  """

  use Mix.Task

  alias MojaUI.Installer.{Manifest, Project}
  alias MojaUI.Lint

  @registry_paths ["priv/registry/components", "priv/registry/examples"]

  @impl Mix.Task
  def run(args) do
    {opts, paths} =
      OptionParser.parse!(args, strict: [registry: :boolean, format: :string])

    format = Keyword.get(opts, :format, "text")

    unless format in ["text", "json"] do
      Mix.raise("--format must be text or json, got: #{format}")
    end

    paths = target_paths(paths, opts[:registry] || false)

    case Lint.lint_paths(paths) do
      {:error, missing} ->
        Mix.raise("moja_ui.lint: no such file or directory: #{missing}")

      {:ok, []} ->
        report([], paths, format)

      {:ok, hits} ->
        report(hits, paths, format)
        exit({:shutdown, 1})
    end
  end

  # `--registry` skips a directory that does not exist yet (an empty
  # repository has no examples), but an explicit path must exist.
  defp target_paths([], true), do: Enum.filter(@registry_paths, &File.dir?/1)

  defp target_paths([], false) do
    with {:ok, project} <- Project.detect(File.cwd!()),
         {:ok, manifest, _exists?} <- Manifest.load(project),
         {:ok, project} <- Manifest.apply_to(manifest, project) do
      [project.path]
    else
      {:error, reason} -> Mix.raise("moja_ui.lint: #{reason}")
    end
  end

  defp target_paths(paths, _registry), do: paths

  defp report(hits, _paths, "json") do
    hits
    |> Enum.map(&Map.take(&1, [:path, :line, :id, :message]))
    |> JSON.encode!()
    |> Mix.shell().info()
  end

  defp report([], paths, "text") do
    {:ok, files} = Lint.files(paths)
    Mix.shell().info("moja_ui.lint: no problems in #{length(files)} file(s)")
  end

  defp report(hits, _paths, "text") do
    Enum.each(hits, &Mix.shell().info(Lint.format_hit(&1)))
    Mix.shell().info("moja_ui.lint: #{length(hits)} problem(s)")
  end
end
