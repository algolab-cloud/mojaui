defmodule Mix.Tasks.MojaUi.Diff do
  @shortdoc "Shows what changed between your copies and the registry"

  @moduledoc """
  Compares each installed component with the registry and with `moja_ui.json`.

      mix moja_ui.diff
      mix moja_ui.diff select
      mix moja_ui.diff --exit-code

  For every installed component (or the ones named) it prints one of:

    * `up to date`: the copy is as it was written, and the registry source,
      rewritten for your namespace, still gives the same text
    * `registry changed`: the registry's source now differs from what was
      recorded when the copy was written
    * `edited here`: the copy's hash differs from the one in `moja_ui.json`
    * `registry changed and edited here`: both
    * `missing here`: a recorded file is gone
    * `not in this registry`: the installed `moja_ui` has no such component

  Unless it is up to date, the component's files are shown as a unified diff
  from your copy (`-`) to the registry source rewritten for your app (`+`). For
  an edited copy with an unchanged registry, the `-` lines are what you changed.

  Nothing is written.

  ## Options

    * `--exit-code`: exit with status 1 when any component is not up to date
      (for CI)
    * `--registry`: read another registry, the folder that holds its
      `registry.json` (default: the one in the package)
  """

  use Mix.Task

  alias MojaUI.Installer.{Manifest, Project, Writer}
  alias MojaUI.Registry

  @switches [exit_code: :boolean, registry: :string]
  @context 3

  @impl Mix.Task
  def run(argv) do
    {opts, names} = OptionParser.parse!(argv, strict: @switches)
    ctx = load!("moja_ui.diff", opts)
    comparisons = compare_all!(ctx, names, "moja_ui.diff")

    for comparison <- comparisons do
      print(comparison)
    end

    Mix.shell().info(summary(comparisons))

    if opts[:exit_code] && Enum.any?(comparisons, &(&1.state != :up_to_date)) do
      exit({:shutdown, 1})
    end

    :ok
  end

  ## Shared with moja_ui.update

  @doc false
  # Loads what every comparison needs: the project (with the manifest's
  # namespace and path), the manifest and the registry.
  def load!(task, opts) do
    project = ok!(Project.detect(File.cwd!(), []), task)

    {manifest, exists?} =
      case Manifest.load(project) do
        {:ok, manifest, exists?} -> {manifest, exists?}
        {:error, reason} -> Mix.raise("#{task}: #{reason}")
      end

    unless exists? do
      Mix.raise(
        "#{task}: no #{Manifest.file_name()} here. Nothing is installed; run mix moja_ui.add"
      )
    end

    project = ok!(Manifest.apply_to(manifest, project), task)
    registry_dir = registry_dir(opts)

    registry =
      case Registry.load(Path.join(registry_dir, "registry.json")) do
        {:ok, registry} -> registry
        {:error, reason} -> Mix.raise("#{task}: cannot load the registry: #{inspect(reason)}")
      end

    %{
      project: project,
      manifest: manifest,
      registry: registry,
      registry_dir: registry_dir,
      by_name: Map.new(registry["components"], &{&1["name"], &1})
    }
  end

  @doc false
  # Compares the named installed components, or all of them.
  def compare_all!(ctx, names, task) do
    installed = Manifest.installed(ctx.manifest)

    names =
      case names do
        [] -> installed
        names -> Enum.uniq(names)
      end

    for name <- names, name not in installed do
      Mix.raise("#{task}: #{name} is not installed (mix moja_ui.list shows what is)")
    end

    Enum.map(names, &compare(ctx, &1))
  end

  @doc false
  # One installed component. The result has `:state` and `:files`, a list of
  # `{rel, expected, host}`: the registry's rewritten text, and the copy's text
  # (`nil` when the file is gone).
  def compare(ctx, name) do
    recorded = Manifest.component(ctx.manifest, name)
    entry = ctx.by_name[name]

    if entry do
      files = expected_files(entry, recorded, ctx)

      registry_changed? =
        Manifest.files_hash(Enum.map(files, &elem(&1, 1))) != recorded["sha256"]

      status = Manifest.status(ctx.project.root, recorded)

      %{
        name: name,
        entry: entry,
        recorded: recorded,
        files:
          Enum.map(files, fn {rel, text} -> {rel, text, Writer.read(ctx.project.root, rel)} end),
        status: status,
        registry_changed?: registry_changed?,
        state: state(status, registry_changed?)
      }
    else
      %{
        name: name,
        entry: nil,
        recorded: recorded,
        files: [],
        status: :clean,
        registry_changed?: false,
        state: :unknown
      }
    end
  end

  defp state(:missing, _), do: :missing
  defp state(:edited, true), do: :both
  defp state(:edited, false), do: :edited
  defp state(:clean, true), do: :registry_changed
  defp state(:clean, false), do: :up_to_date

  # The registry source of each file of `entry`, rewritten the way `add` writes
  # it, with the host path it belongs at: the path recorded in `moja_ui.json`
  # when the file count still matches, else the path `add` would choose.
  defp expected_files(entry, recorded, ctx) do
    sources =
      Enum.map(List.wrap(entry["files"]), fn file ->
        case File.read(Path.join(ctx.registry_dir, file)) do
          {:ok, source} -> {file, rewrite(source, ctx.project, ctx.manifest)}
          {:error, _} -> Mix.raise("the registry has no #{file}")
        end
      end)

    recorded_paths = List.wrap(recorded["files"])

    paths =
      if length(recorded_paths) == length(sources),
        do: recorded_paths,
        else: Enum.map(sources, fn {file, _} -> default_rel(ctx.project, file) end)

    Enum.zip_with(paths, sources, fn rel, {_file, text} -> {rel, text} end)
  end

  defp default_rel(project, file),
    do: Path.join(project.path, file |> Path.basename() |> String.replace("-", "_"))

  # The same rewriting `mix moja_ui.add` does (its copy of this is private).
  defp rewrite(source, project, %{"gettext" => false}) do
    source
    |> String.replace(
      ~r/use\s+Gettext,\s*backend:\s*MojaUI\.Host\.Gettext\b/,
      "import #{project.namespace}.NoGettext"
    )
    |> Registry.rewrite(namespace: project.namespace)
  end

  defp rewrite(source, project, manifest) do
    Registry.rewrite(source, namespace: project.namespace, gettext: manifest["gettext"])
  end

  @doc false
  def registry_dir(opts) do
    case opts[:registry] do
      nil -> Application.app_dir(:moja_ui, "priv/registry")
      path -> Path.expand(path)
    end
  end

  @doc false
  def state_label(:up_to_date), do: "up to date"
  def state_label(:registry_changed), do: "registry changed"
  def state_label(:edited), do: "edited here"
  def state_label(:both), do: "registry changed and edited here"
  def state_label(:missing), do: "missing here"
  def state_label(:unknown), do: "not in this registry"

  @doc false
  # The unified diff of every file of a comparison whose text differs, as lines.
  def diff_lines(%{files: files, state: state}) when state not in [:missing, :unknown] do
    Enum.flat_map(files, fn {rel, expected, host} ->
      if host != nil and Registry.hash(host) != Registry.hash(expected) do
        unified(host, expected, "a/#{rel} (your copy)", "b/#{rel} (registry, rewritten)")
      else
        []
      end
    end)
  end

  def diff_lines(_comparison), do: []

  ## Output

  defp print(%{name: name, state: state} = comparison) do
    Mix.shell().info("* #{name}: #{state_label(state)}")

    for line <- diff_lines(comparison) do
      Mix.shell().info("    " <> line)
    end

    if state == :missing do
      for {rel, _expected, host} <- comparison.files, host == nil do
        Mix.shell().info("    #{rel} is gone (mix moja_ui.add #{name} copies it again)")
      end
    end
  end

  defp summary(comparisons) do
    counts =
      comparisons
      |> Enum.frequencies_by(& &1.state)
      |> Enum.sort_by(fn {state, _} -> Enum.find_index(state_order(), &(&1 == state)) end)
      |> Enum.map_join(", ", fn {state, n} -> "#{n} #{state_label(state)}" end)

    if counts == "", do: "Nothing is installed.", else: "\n" <> counts
  end

  defp state_order, do: [:up_to_date, :registry_changed, :edited, :both, :missing, :unknown]

  ## Unified diff

  @doc false
  # A unified diff from `old` to `new` (line endings normalised), as a list of
  # lines starting with the `---` and `+++` header; `[]` when they are equal.
  # Built on `List.myers_difference/2`, so it needs neither git nor a temp file.
  @spec unified(String.t(), String.t(), String.t(), String.t()) :: [String.t()]
  def unified(old, new, old_label, new_label) do
    old_lines = split_lines(old)
    new_lines = split_lines(new)

    ops =
      old_lines
      |> List.myers_difference(new_lines)
      |> Enum.flat_map(fn {op, lines} -> Enum.map(lines, &{op, &1}) end)

    {annotated, _} =
      Enum.map_reduce(ops, {1, 1}, fn {op, line}, {o, n} ->
        next =
          case op do
            :eq -> {o + 1, n + 1}
            :del -> {o + 1, n}
            :ins -> {o, n + 1}
          end

        {{op, line, o, n}, next}
      end)

    changes = for {{op, _, _, _}, i} <- Enum.with_index(annotated), op != :eq, do: i
    header = ["--- " <> old_label, "+++ " <> new_label]

    cond do
      changes != [] ->
        last = length(annotated) - 1

        hunks =
          changes
          |> Enum.map(&{max(&1 - @context, 0), min(&1 + @context, last)})
          |> merge_ranges()
          |> Enum.flat_map(fn {from, to} -> hunk(Enum.slice(annotated, from..to)) end)

        header ++ hunks

      Registry.normalise_newlines(old) != Registry.normalise_newlines(new) ->
        header ++ ["(the files differ only at the end: the final newline)"]

      true ->
        []
    end
  end

  defp split_lines(text) do
    lines = text |> Registry.normalise_newlines() |> String.split("\n")
    if List.last(lines) == "", do: Enum.drop(lines, -1), else: lines
  end

  defp merge_ranges(ranges) do
    ranges
    |> Enum.reduce([], fn
      {from, to}, [{pfrom, pto} | rest] when from <= pto + 1 -> [{pfrom, max(to, pto)} | rest]
      range, acc -> [range | acc]
    end)
    |> Enum.reverse()
  end

  defp hunk([{_, _, o, n} | _] = slice) do
    old_count = Enum.count(slice, &(elem(&1, 0) in [:eq, :del]))
    new_count = Enum.count(slice, &(elem(&1, 0) in [:eq, :ins]))
    old_start = if old_count == 0, do: o - 1, else: o
    new_start = if new_count == 0, do: n - 1, else: n

    header = "@@ -#{range(old_start, old_count)} +#{range(new_start, new_count)} @@"

    [header | Enum.map(slice, fn {op, line, _, _} -> prefix(op) <> line end)]
  end

  defp range(start, 1), do: "#{start}"
  defp range(start, count), do: "#{start},#{count}"

  defp prefix(:eq), do: " "
  defp prefix(:del), do: "-"
  defp prefix(:ins), do: "+"

  defp ok!({:ok, value}, _task), do: value
  defp ok!({:error, reason}, task), do: Mix.raise("#{task}: #{reason}")
end
