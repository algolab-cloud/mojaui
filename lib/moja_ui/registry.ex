defmodule MojaUI.Registry do
  @moduledoc """
  Reads the component registry and prepares sources for copying into a host.

  The registry is `priv/registry/registry.json`, built from the per-component
  parts by `mix moja_ui.registry.build` (a development task of this repository).
  It holds one entry per component:

    * `name`, `class` (`"a"`, `"b"` or `"c"`), `description`
    * `files`: the source paths, relative to `priv/registry`
    * `depends_on`: other component names, installed first
    * `js`: the UI SDK widget imports, and `js_gz_kb`, their gzipped size
    * `sdk_strategy`: `"ignore"`, `"attrs"` or `nil`
    * `examples`, `gettext` (the `moja_ui` msgids the source uses)
    * `since`, `changed_in`, `sha256` (of the source, line endings normalised)
    * `docs_only`: `true` on a reference entry with examples but no installable
      source (`files` is empty and `sha256` is nil)
    * `block`: `true` on a block, a ready-made section of a screen built from
      components; installed like any other entry
    * `group`: `"ai"` on what the docs list under AI. Those that are
      `docs_only` too are patterns: a page of examples made of the components
      in `depends_on`

  The installer tasks use `resolve/2` to order components, `rewrite/2` to move a
  source into the host's namespace, and `hash/1` to tell whether the host has
  edited its copy.
  """

  @typedoc "A decoded `registry.json`: `%{\"components\" => [entry]}`."
  @type t :: %{required(String.t()) => [entry()]}

  @typedoc "One component entry, with string keys as in the JSON file."
  @type entry :: %{required(String.t()) => term()}

  @registry_file "priv/registry/registry.json"
  @components_dir "priv/registry/components"

  @doc """
  Loads the registry shipped with the `moja_ui` package.
  """
  @spec load() :: {:ok, t()} | {:error, term()}
  def load, do: load(Application.app_dir(:moja_ui, @registry_file))

  @doc """
  Loads a registry from `path`.

  Returns `{:error, {:read, path, reason}}` when the file cannot be read and
  `{:error, {:decode, path, reason}}` when it is not a registry.
  """
  @spec load(Path.t()) :: {:ok, t()} | {:error, term()}
  def load(path) do
    with {:read, {:ok, body}} <- {:read, File.read(path)},
         {:decode, {:ok, %{"components" => list} = registry}} when is_list(list) <-
           {:decode, JSON.decode(body)} do
      {:ok, registry}
    else
      {:read, {:error, reason}} -> {:error, {:read, path, reason}}
      {:decode, {:error, reason}} -> {:error, {:decode, path, reason}}
      {:decode, {:ok, _other}} -> {:error, {:decode, path, :not_a_registry}}
    end
  end

  @doc """
  Resolves component names to their entries, with every dependency included.

  Dependencies come before the components that need them, and each component
  appears once. `registry` is a loaded registry or a list of entries.

  Returns `{:error, {:unknown, name}}` for a name (requested or depended on) that
  is not in the registry, and `{:error, {:cycle, names}}` when dependencies loop,
  where `names` is the loop, first name repeated at the end.

      iex> registry = %{"components" => [
      ...>   %{"name" => "icon", "depends_on" => []},
      ...>   %{"name" => "select", "depends_on" => ["icon"]}
      ...> ]}
      iex> {:ok, entries} = MojaUI.Registry.resolve(registry, ["select"])
      iex> Enum.map(entries, & &1["name"])
      ["icon", "select"]
      iex> MojaUI.Registry.resolve(registry, ["nope"])
      {:error, {:unknown, "nope"}}
  """
  @spec resolve(t() | [entry()], [String.t()]) ::
          {:ok, [entry()]} | {:error, {:unknown, String.t()} | {:cycle, [String.t()]}}
  def resolve(%{"components" => entries}, names), do: resolve(entries, names)

  def resolve(entries, names) when is_list(entries) and is_list(names) do
    index = Map.new(entries, &{&1["name"], &1})

    result =
      Enum.reduce_while(names, {[], MapSet.new()}, fn name, {acc, done} ->
        case visit(to_string(name), index, [], {acc, done}) do
          {:ok, state} -> {:cont, state}
          {:error, _} = error -> {:halt, error}
        end
      end)

    case result do
      {:error, _} = error -> error
      {acc, _done} -> {:ok, acc |> Enum.reverse() |> Enum.map(&Map.fetch!(index, &1))}
    end
  end

  # Depth-first, dependencies first. `path` is the chain of names being visited,
  # newest first, used to report a cycle.
  defp visit(name, index, path, {acc, done} = state) do
    cond do
      MapSet.member?(done, name) ->
        {:ok, state}

      name in path ->
        loop = [name | Enum.take_while(path, &(&1 != name))] ++ [name]
        {:error, {:cycle, Enum.reverse(loop)}}

      not Map.has_key?(index, name) ->
        {:error, {:unknown, name}}

      true ->
        deps = Map.get(index[name], "depends_on") || []

        deps
        |> Enum.reduce_while({:ok, {acc, done}}, fn dep, {:ok, inner} ->
          case visit(dep, index, [name | path], inner) do
            {:ok, inner} -> {:cont, {:ok, inner}}
            {:error, _} = error -> {:halt, error}
          end
        end)
        |> case do
          {:ok, {acc, done}} -> {:ok, {[name | acc], MapSet.put(done, name)}}
          {:error, _} = error -> error
        end
    end
  end

  @doc """
  Rewrites a component source for the host.

  Options:

    * `:namespace`: replaces the module prefix `MojaUI.Components`
    * `:gettext`: replaces the Gettext backend `MojaUI.Host.Gettext`

  Only whole module names are replaced, so `MojaUI.ComponentsExtra` is left alone
  while `MojaUI.Components.Button` becomes `<namespace>.Button`.

      iex> MojaUI.Registry.rewrite(
      ...>   "defmodule MojaUI.Components.Button do\\n  use Gettext, backend: MojaUI.Host.Gettext\\n",
      ...>   namespace: "MyAppWeb.Components.UI",
      ...>   gettext: "MyAppWeb.Gettext"
      ...> )
      "defmodule MyAppWeb.Components.UI.Button do\\n  use Gettext, backend: MyAppWeb.Gettext\\n"
  """
  @spec rewrite(String.t(), keyword()) :: String.t()
  def rewrite(source, opts) when is_binary(source) and is_list(opts) do
    source
    |> replace_module("MojaUI.Components", Keyword.get(opts, :namespace))
    |> replace_module("MojaUI.Host.Gettext", Keyword.get(opts, :gettext))
  end

  defp replace_module(source, _from, nil), do: source

  defp replace_module(source, from, to) do
    pattern = Regex.compile!("(?<![\\w.])" <> Regex.escape(from) <> "(?!\\w)")
    Regex.replace(pattern, source, to_string(to), global: true)
  end

  @doc """
  The sha256 of a source as lowercase hex, with line endings normalised to `\\n`.

      iex> MojaUI.Registry.hash("a\\r\\nb\\n") == MojaUI.Registry.hash("a\\nb\\n")
      true
  """
  @spec hash(iodata()) :: String.t()
  def hash(source) do
    normalised = source |> IO.iodata_to_binary() |> normalise_newlines()
    :crypto.hash(:sha256, normalised) |> Base.encode16(case: :lower)
  end

  @doc false
  @spec normalise_newlines(String.t()) :: String.t()
  def normalise_newlines(source) do
    source |> String.replace("\r\n", "\n") |> String.replace("\r", "\n")
  end

  @doc """
  The absolute path of a component's source in the installed `moja_ui` package.

  Takes a component name or a registry entry (whose first `files` path is used).
  """
  @spec source_path(String.t() | entry()) :: Path.t()
  def source_path(%{"files" => [file | _]}),
    do: Application.app_dir(:moja_ui, Path.join("priv/registry", file))

  def source_path(%{"name" => name}), do: source_path(name)

  def source_path(name) when is_binary(name),
    do: Application.app_dir(:moja_ui, Path.join(@components_dir, name <> ".ex"))
end
