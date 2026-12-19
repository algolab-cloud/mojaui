defmodule MojaUIDocs.NotFoundError do
  @moduledoc """
  Raised by a docs page whose component, example or guide does not exist.
  Phoenix answers it with a 404.
  """
  defexception message: "not found", plug_status: 404
end

defmodule MojaUIDocs.Examples do
  @moduledoc """
  Finds the registry examples and their source.

  An example lives in `priv/registry/examples/<component>/<example>.ex` and is
  the module `MojaUI.Examples.<Component>.<Example>` (see `MojaUIDocs.Example`).
  `module_for/2` resolves a URL to the module by that rule alone, without
  `registry.json`, so a component card can test its examples before the
  registry is rebuilt.

  The sources are read when this module compiles. Adding or removing an example
  file recompiles it (`__mix_recompile__?/0`).
  """

  @dir Path.expand("../../../priv/registry/examples", __DIR__)
  @files @dir |> Path.join("*/*.ex") |> Path.wildcard() |> Enum.sort()

  for file <- @files, do: @external_resource(file)

  @sources Map.new(@files, fn file ->
             {{file |> Path.dirname() |> Path.basename(), Path.basename(file, ".ex")},
              File.read!(file)}
           end)

  # Module names of the example files, made here so that resolving a URL never
  # depends on whether the module's atom exists yet (modules load lazily).
  @known Map.new(Map.keys(@sources), fn {c, e} ->
           {{c, e}, Module.concat([MojaUI.Examples, Macro.camelize(c), Macro.camelize(e)])}
         end)

  @doc false
  def __mix_recompile__? do
    @dir |> Path.join("*/*.ex") |> Path.wildcard() |> Enum.sort() != @files
  end

  @typedoc "One example of a component page."
  @type example :: %{name: String.t(), module: module() | nil, source: String.t()}

  @doc """
  The example module for a component name and an example name from a URL, or
  `nil` when there is none. Names may use `-` or `_` (`dropdown-menu`,
  `dropdown_menu`). No atom is created for an unknown name.
  """
  @spec module_for(String.t(), String.t()) :: module() | nil
  def module_for(component, example) when is_binary(component) and is_binary(example) do
    with {:ok, c} <- segment(component),
         {:ok, e} <- segment(example),
         {:ok, module} <- lookup(component, example, c, e),
         true <- Code.ensure_loaded?(module),
         true <- function_exported?(module, :__moja_example__, 0) do
      module
    else
      _ -> nil
    end
  end

  @doc """
  The examples of a component, in file-name order (`basic` first), each with
  its module and its source.
  """
  @spec for_component(String.t()) :: [example()]
  def for_component(component) do
    name = normalize(component)

    @sources
    |> Enum.filter(fn {{c, _e}, _src} -> c == name end)
    |> Enum.map(fn {{c, e}, src} -> %{name: e, module: module_for(c, e), source: src} end)
    |> Enum.sort_by(fn %{name: e} -> {e != "basic", e} end)
  end

  @doc "The source of one example, or `nil`."
  @spec source(String.t(), String.t()) :: String.t() | nil
  def source(component, example),
    do: Map.get(@sources, {normalize(component), normalize(example)})

  @doc false
  def normalize(name), do: String.replace(name, "-", "_")

  defp segment(name) do
    name = normalize(name)

    if name =~ ~r/\A[a-z][a-z0-9_]*\z/,
      do: {:ok, Macro.camelize(name)},
      else: :error
  end

  defp lookup(component, example, c, e) do
    case Map.fetch(@known, {normalize(component), normalize(example)}) do
      {:ok, module} -> {:ok, module}
      :error -> safe_concat([MojaUI.Examples, c, e])
    end
  end

  defp safe_concat(parts) do
    {:ok, Module.safe_concat(parts)}
  rescue
    ArgumentError -> :error
  end
end
