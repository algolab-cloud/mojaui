defmodule Mix.Tasks.MojaUi.List do
  @shortdoc "Lists the MojaUI components and what this app has installed"

  @moduledoc """
  Lists every component in the MojaUI registry.

      mix moja_ui.list

  One row per component: its name, its class (`a` markup only, `b` with a
  colocated hook, `c` with a UI SDK widget), the gzipped size of its JavaScript
  (class C), the version this app installed it from, and its state: `edited`
  when the copy's hash differs from `moja_ui.json`, `missing` when a recorded
  file is gone.
  """

  use Mix.Task

  alias MojaUI.Installer.{Manifest, Project}
  alias MojaUI.Registry

  @headers ["Component", "Class", "JS (gz)", "Installed", "State"]

  @impl Mix.Task
  def run(argv) do
    {opts, _} = OptionParser.parse!(argv, strict: [registry: :string])

    registry_path =
      case opts[:registry] do
        nil -> Application.app_dir(:moja_ui, "priv/registry/registry.json")
        dir -> Path.join(Path.expand(dir), "registry.json")
      end

    registry =
      case Registry.load(registry_path) do
        {:ok, registry} ->
          registry

        {:error, reason} ->
          Mix.raise("moja_ui.list: cannot load the registry: #{inspect(reason)}")
      end

    {root, manifest} = host_manifest()

    rows =
      registry["components"]
      |> Enum.sort_by(& &1["name"])
      |> Enum.map(fn entry ->
        installed = manifest && Manifest.component(manifest, entry["name"])

        [
          entry["name"],
          String.upcase(entry["class"] || "?"),
          size(entry),
          (installed && installed["version"]) || "-",
          state(root, installed)
        ]
      end)

    print_table([@headers | rows])

    count = if manifest, do: length(Manifest.installed(manifest)), else: 0
    Mix.shell().info("\n#{length(rows)} components, #{count} installed.")
  end

  # The app's manifest, when this is a Mix project that has one.
  defp host_manifest do
    with {:ok, project} <- Project.detect(File.cwd!()),
         {:ok, manifest, true} <- Manifest.load(project) do
      {project.root, manifest}
    else
      _ -> {File.cwd!(), nil}
    end
  end

  defp size(%{"js_gz_kb" => kb}) when is_number(kb), do: "#{kb} KB"
  defp size(_), do: "-"

  defp state(_root, nil), do: ""

  defp state(root, installed) do
    case Manifest.status(root, installed) do
      :clean -> "installed"
      :edited -> "installed, edited"
      :missing -> "missing"
    end
  end

  defp print_table(rows) do
    widths =
      rows
      |> Enum.zip_with(& &1)
      |> Enum.map(fn column -> column |> Enum.map(&String.length/1) |> Enum.max() end)

    for row <- rows do
      row
      |> Enum.zip(widths)
      |> Enum.map_join("  ", fn {cell, width} -> String.pad_trailing(cell, width) end)
      |> String.trim_trailing()
      |> Mix.shell().info()
    end
  end
end
