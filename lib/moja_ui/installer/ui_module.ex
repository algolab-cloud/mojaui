defmodule MojaUI.Installer.UiModule do
  @moduledoc """
  Builds `<path>/ui.ex`, the module that imports every installed component.

      defmodule MyAppWeb.Components.UI do
        @moduledoc "Imports every MojaUI component installed in this app."

        defmacro __using__(_) do
          quote do
            import MyAppWeb.Components.UI.Icon
            import MyAppWeb.Components.UI.Select
          end
        end
      end

  The host adds `use MyAppWeb.Components.UI` to `html_helpers` in its web
  module. The installer keeps one `import` line per installed component, sorted,
  and leaves every other line of the file as the host has it.
  """

  @doc "The relative path of `ui.ex` for a component path."
  @spec file(Path.t()) :: Path.t()
  def file(path), do: Path.join(path, "ui.ex")

  @doc """
  Returns the new content of `ui.ex` with `modules` imported, given the current
  content (`nil` when the file does not exist yet).

  Existing imports of the namespace are kept, so the result imports the union.
  Returns `{:error, message}` when the file exists but has no `quote do` block
  and no import of the namespace to anchor on.
  """
  @spec update(String.t() | nil, String.t(), [String.t()]) ::
          {:ok, String.t()} | {:error, String.t()}
  def update(nil, namespace, modules) do
    imports = Enum.map_join(Enum.sort(Enum.uniq(modules)), "", &"      import #{&1}\n")

    {:ok,
     """
     defmodule #{namespace} do
       @moduledoc "Imports every MojaUI component installed in this app. Managed by mix moja_ui.add."

       defmacro __using__(_) do
         quote do
     #{imports}    end
       end
     end
     """}
  end

  def update(content, namespace, modules) do
    lines = String.split(content, "\n")

    import_re =
      Regex.compile!("^(\\s*)import\\s+(" <> Regex.escape(namespace) <> "\\.[\\w.]+)\\s*$")

    found =
      lines
      |> Enum.with_index()
      |> Enum.flat_map(fn {line, i} ->
        case Regex.run(import_re, line) do
          [_, indent, module] -> [{i, indent, module}]
          nil -> []
        end
      end)

    wanted = Enum.sort(Enum.uniq(Enum.map(found, &elem(&1, 2)) ++ modules))

    case found do
      [{first, indent, _} | _] ->
        drop = MapSet.new(found, &elem(&1, 0))
        new_imports = Enum.map(wanted, &(indent <> "import " <> &1))

        rebuilt =
          lines
          |> Enum.with_index()
          |> Enum.flat_map(fn {line, i} ->
            cond do
              i == first -> new_imports
              MapSet.member?(drop, i) -> []
              true -> [line]
            end
          end)

        {:ok, Enum.join(rebuilt, "\n")}

      [] ->
        case Enum.find_index(lines, &(&1 =~ ~r/^\s*quote\s+do\s*$/)) do
          nil ->
            {:error, "no `quote do` block to add imports to"}

          i ->
            [_, indent] = Regex.run(~r/^(\s*)/, Enum.at(lines, i))
            new_imports = Enum.map(wanted, &(indent <> "  import " <> &1))
            {before, rest} = Enum.split(lines, i + 1)
            {:ok, Enum.join(before ++ new_imports ++ rest, "\n")}
        end
    end
  end
end
