defmodule Mix.Tasks.MojaUi.Update do
  @shortdoc "Updates installed components from the registry, keeping your edits"

  @moduledoc """
  Brings installed components up to date with the `moja_ui` package.

      mix moja_ui.update
      mix moja_ui.update select dialog
      mix moja_ui.update --dry-run

  For each installed component (or the ones named) whose registry source changed:

    * **a copy you have not edited** (its hash is the one in `moja_ui.json`) is
      replaced with the registry source rewritten for your app, and
      `moja_ui.json` records the new hash. New `moja_ui` messages are merged
      into your `.po` files and new UI SDK widgets into `assets/js/moja_ui.js`,
      as `mix moja_ui.add` does
    * **an edited copy** is never touched. The new source is written beside it
      as `<file>.new`, and the difference from your copy to it is printed. You
      decide what to take; nothing is merged. `moja_ui.json` is not changed for
      it, so `mix moja_ui.diff` keeps reporting it until you copy it over
    * a copy that is up to date, or edited but unchanged in the registry, is
      left alone

  A component that is not installed is not added; use `mix moja_ui.add`.

  ## Options

    * `--dry-run`: print every write, write nothing
    * `--registry`: read another registry, the folder that holds its
      `registry.json` (default: the one in the package)
  """

  use Mix.Task

  alias Mix.Tasks.MojaUi.Diff
  alias MojaUI.Installer.{JsImports, Manifest, PoMerge, Writer}

  @switches [dry_run: :boolean, registry: :string]

  @impl Mix.Task
  def run(argv) do
    {opts, names} = OptionParser.parse!(argv, strict: @switches)
    dry_run = opts[:dry_run] || false

    ctx = Diff.load!("moja_ui.update", opts)
    comparisons = Diff.compare_all!(ctx, names, "moja_ui.update")

    if dry_run, do: Mix.shell().info("Dry run: nothing is written.")

    results = Enum.map(comparisons, &decide(&1, ctx))

    replaced = for {:replace, comparison} <- results, do: comparison
    proposed = for {:propose, comparison} <- results, do: comparison

    manifest =
      Enum.reduce(replaced, ctx.manifest, fn comparison, acc ->
        Manifest.put_component(acc, comparison.name, %{
          "version" => MojaUI.version(),
          "sha256" => Manifest.files_hash(Enum.map(comparison.files, &elem(&1, 1))),
          "files" => Enum.map(comparison.files, &elem(&1, 0))
        })
      end)

    plan =
      Enum.flat_map(replaced, fn comparison ->
        for {rel, expected, _host} <- comparison.files, do: {rel, expected}
      end) ++
        Enum.flat_map(proposed, fn comparison ->
          for {rel, expected, host} <- comparison.files, differs?(host, expected) do
            {rel <> ".new", expected}
          end
        end) ++ supporting_plan(replaced, ctx, manifest)

    plan =
      if replaced == [],
        do: plan,
        else: plan ++ [{Manifest.file_name(), Manifest.encode(manifest)}]

    Writer.apply(ctx.project.root, plan, dry_run: dry_run, quiet: true)
    unless dry_run, do: remove_stale_new(replaced, ctx)

    report(results, ctx)
  end

  # What `update` does with one comparison.
  defp decide(%{state: :registry_changed} = comparison, _ctx), do: {:replace, comparison}
  defp decide(%{state: :both} = comparison, _ctx), do: {:propose, comparison}
  defp decide(comparison, _ctx), do: {:skip, comparison}

  defp differs?(nil, _expected), do: true

  defp differs?(host, expected),
    do: MojaUI.Registry.hash(host) != MojaUI.Registry.hash(expected)

  # The `.po` entries and the `moja_ui.js` imports the new sources need.
  defp supporting_plan([], _ctx, _manifest), do: []

  defp supporting_plan(replaced, ctx, manifest) do
    po =
      if manifest["gettext"] == false do
        []
      else
        msgids = Enum.flat_map(replaced, &List.wrap(&1.entry["gettext"]))
        PoMerge.plan(ctx.project.root, Path.join(ctx.registry_dir, "gettext"), msgids)
      end

    widgets =
      for name <- Manifest.installed(manifest),
          entry = ctx.by_name[name],
          widget <- List.wrap(entry["js"]),
          do: widget

    current = Writer.read(ctx.project.root, JsImports.file())

    js =
      if widgets == [] and current == nil,
        do: [],
        else: [{JsImports.file(), JsImports.update(current, widgets)}]

    po ++ js
  end

  # A `<file>.new` from an earlier run is stale once the copy is replaced.
  defp remove_stale_new(replaced, ctx) do
    for comparison <- replaced, {rel, _, _} <- comparison.files do
      File.rm(Path.join(ctx.project.root, rel <> ".new"))
    end

    :ok
  end

  ## Output

  defp report(results, ctx) do
    installed = Manifest.installed(ctx.manifest)

    for {action, comparison} <- results do
      name = comparison.name

      case {action, comparison.state} do
        {:replace, _} ->
          Mix.shell().info("* #{name}: updated (the registry changed, your copy had no edits)")
          needs(comparison, installed)

        {:propose, _} ->
          Mix.shell().info([
            :yellow,
            "* #{name}: edited here and changed in the registry; your copy is untouched",
            :reset
          ])

          for {rel, _, host} <- comparison.files, host != nil, differs_in?(comparison, rel) do
            Mix.shell().info("    the registry's version is in #{rel}.new")
          end

          for line <- Diff.diff_lines(comparison), do: Mix.shell().info("    " <> line)

          Mix.shell().info(
            "    Take what you want from the .new file, then delete it. " <>
              "Nothing was merged."
          )

        {:skip, :up_to_date} ->
          Mix.shell().info("* #{name}: up to date")

        {:skip, :edited} ->
          Mix.shell().info(
            "* #{name}: edited here; the registry has not changed, nothing to update"
          )

        {:skip, :missing} ->
          Mix.shell().info(
            "* #{name}: missing here; mix moja_ui.add #{name} copies it again, so nothing was written"
          )

        {:skip, :unknown} ->
          Mix.shell().info("* #{name}: not in this registry; left as it is")
      end
    end

    :ok
  end

  defp differs_in?(comparison, rel) do
    Enum.any?(comparison.files, fn {r, expected, host} ->
      r == rel and differs?(host, expected)
    end)
  end

  # A new dependency the updated source needs, which the host may not have.
  defp needs(comparison, installed) do
    missing = List.wrap(comparison.entry["depends_on"]) -- installed

    if missing != [] do
      Mix.shell().info([
        :yellow,
        "    #{comparison.name} now needs #{Enum.join(missing, ", ")}: " <>
          "mix moja_ui.add #{Enum.join(missing, " ")}",
        :reset
      ])
    end
  end
end
