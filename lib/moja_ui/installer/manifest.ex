defmodule MojaUI.Installer.Manifest do
  @moduledoc """
  Reads and writes `moja_ui.json`, the host's record of what is installed.

      {
        "version": "<moja_ui version that last wrote the file>",
        "namespace": "MyAppWeb.Components.UI",
        "path": "lib/my_app_web/components/ui",
        "gettext": "MyAppWeb.Gettext",
        "components": {
          "select": {
            "version": "<moja_ui version it was copied from>",
            "sha256": "<hash of the copy as written>",
            "files": ["lib/my_app_web/components/ui/select.ex"]
          }
        }
      }

  `gettext` is the host's backend module, or `false` for a host without Gettext
  (`mix moja_ui.init --no-gettext`). When the file is missing, `load/1` returns
  the defaults for the project, so `mix moja_ui.add` works before `init` has run.
  The file is written with sorted keys and two-space indents, so the same
  manifest always gives the same bytes.
  """

  alias MojaUI.Installer.Project

  @file_name "moja_ui.json"

  @type t :: %{required(String.t()) => term()}

  @doc "The manifest's path relative to the project root."
  @spec file_name() :: String.t()
  def file_name, do: @file_name

  @doc """
  Loads the project's `moja_ui.json`, or the defaults for the project when it is
  missing. Returns `{:ok, manifest, exists?}`.

  The stored `namespace`, `path` and `gettext` win over the detected ones; the
  project struct returned by `apply_to/2` carries them.
  """
  @spec load(Project.t()) :: {:ok, t(), boolean()} | {:error, String.t()}
  def load(%Project{} = project) do
    path = Project.abs(project, @file_name)

    case File.read(path) do
      {:ok, body} ->
        case JSON.decode(body) do
          {:ok, %{} = data} -> {:ok, Map.merge(defaults(project), data), true}
          _ -> {:error, "#{@file_name} is not a JSON object; fix or delete it"}
        end

      {:error, :enoent} ->
        {:ok, defaults(project), false}

      {:error, reason} ->
        {:error, "cannot read #{@file_name}: #{:file.format_error(reason)}"}
    end
  end

  @doc "The manifest for a project with nothing installed."
  @spec defaults(Project.t()) :: t()
  def defaults(%Project{} = project) do
    %{
      "version" => MojaUI.version(),
      "namespace" => project.namespace,
      "path" => project.path,
      "gettext" => project.gettext || false,
      "components" => %{}
    }
  end

  @doc """
  Puts the manifest's `namespace` and `path` into the project.

  Returns `{:error, message}` when an option given on the command line differs
  from the stored value: moving installed components is not something `add` does.
  """
  @spec apply_to(t(), Project.t(), keyword()) :: {:ok, Project.t()} | {:error, String.t()}
  def apply_to(manifest, %Project{} = project, opts \\ []) do
    Enum.reduce_while([namespace: "namespace", path: "path"], {:ok, project}, fn {key, field},
                                                                                 {:ok, acc} ->
      stored = manifest[field]

      cond do
        opts[key] && stored && opts[key] != stored ->
          {:halt,
           {:error,
            "--#{key} #{opts[key]} differs from #{inspect(stored)} in #{@file_name}; " <>
              "edit #{@file_name} to change it"}}

        stored ->
          {:cont, {:ok, Map.put(acc, key, stored)}}

        true ->
          {:cont, {:ok, acc}}
      end
    end)
  end

  @doc "The recorded entry of an installed component, or `nil`."
  @spec component(t(), String.t()) :: map() | nil
  def component(manifest, name), do: get_in(manifest, ["components", name])

  @doc "Records an installed component."
  @spec put_component(t(), String.t(), map()) :: t()
  def put_component(manifest, name, %{} = entry) do
    components = Map.put(manifest["components"] || %{}, name, entry)
    %{manifest | "components" => components} |> Map.put("version", MojaUI.version())
  end

  @doc "The installed component names, sorted."
  @spec installed(t()) :: [String.t()]
  def installed(manifest), do: (manifest["components"] || %{}) |> Map.keys() |> Enum.sort()

  @doc """
  The hash recorded for a component's copy: `MojaUI.Registry.hash/1` of its
  files' contents, in the order given. For one file it is that file's hash.
  """
  @spec files_hash([iodata()]) :: String.t()
  def files_hash(contents), do: MojaUI.Registry.hash(contents)

  @doc """
  The state of an installed component's copy in the host under `root`:

    * `:clean`: every file is there and the hash matches the manifest
    * `:edited`: the files are there and the hash differs
    * `:missing`: at least one recorded file is gone
  """
  @spec status(Path.t(), map()) :: :clean | :edited | :missing
  def status(root, %{"files" => files} = entry) do
    contents = Enum.map(files, &File.read(Path.join(root, &1)))

    cond do
      Enum.any?(contents, &match?({:error, _}, &1)) -> :missing
      files_hash(Enum.map(contents, &elem(&1, 1))) == entry["sha256"] -> :clean
      true -> :edited
    end
  end

  @doc """
  Which host file belongs to which installed component: `%{rel_path => name}`.
  """
  @spec owners(t()) :: %{Path.t() => String.t()}
  def owners(manifest) do
    for {name, entry} <- manifest["components"] || %{},
        file <- List.wrap(entry["files"]),
        into: %{},
        do: {file, name}
  end

  @doc "Encodes a manifest: sorted keys, two-space indent, trailing newline."
  @spec encode(t()) :: String.t()
  def encode(manifest), do: IO.iodata_to_binary([pretty(manifest, ""), "\n"])

  defp pretty(map, _indent) when is_map(map) and map_size(map) == 0, do: "{}"

  defp pretty(map, indent) when is_map(map) do
    inner = indent <> "  "

    pairs =
      map
      |> Enum.sort_by(fn {key, _} -> to_string(key) end)
      |> Enum.map(fn {key, value} ->
        [inner, JSON.encode!(to_string(key)), ": ", pretty(value, inner)]
      end)
      |> Enum.intersperse(",\n")

    ["{\n", pairs, "\n", indent, "}"]
  end

  defp pretty([], _indent), do: "[]"

  defp pretty(list, indent) when is_list(list) do
    inner = indent <> "  "
    items = list |> Enum.map(&[inner, pretty(&1, inner)]) |> Enum.intersperse(",\n")
    ["[\n", items, "\n", indent, "]"]
  end

  defp pretty(value, _indent), do: JSON.encode!(value)
end
