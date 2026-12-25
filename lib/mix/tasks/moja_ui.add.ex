defmodule Mix.Tasks.MojaUi.Add do
  @shortdoc "Copies MojaUI components into this app"

  @moduledoc """
  Copies MojaUI components, and the components they need, into this app.

      mix moja_ui.add select dialog
      mix moja_ui.add --all

  Names are the registry's (`mix moja_ui.list`); a dash may stand for the
  underscore (`dropdown-menu` is `dropdown_menu`). A block (a ready-made
  section of a screen, such as a sign-in form) is added the same way, and the
  components it is built from come with it.

  For each component, dependencies first:

    * copies its source to `<path>/<name>.ex`, moving it into the app's
      namespace (`MojaUI.Components.Select` becomes
      `MyAppWeb.Components.UI.Select`) and pointing its Gettext backend at the
      app's (`MyAppWeb.Gettext`)
    * records the copy's sha256 in `moja_ui.json`
    * adds its `import` to `<path>/ui.ex`
    * adds its UI SDK widget to `assets/js/moja_ui.js` (class C components)
    * adds its `moja_ui` messages to `priv/gettext/`: the library's English and
      Kiswahili for `en` and `sw`, an empty `msgstr` for other locales
    * names each locale the components are translated into that the app has
      no `priv/gettext/<locale>` folder for, and the folder to create (it
      creates none)

  Then it prints the gzipped size of each class C component's JavaScript.

  `add` never overwrites a file it did not write, or a copy the app has edited
  (its hash differs from `moja_ui.json`), unless `--force` is given. It names the
  file and the reason, and writes nothing. A component that is already installed
  and only needed as a dependency is left as it is.

  ## Options

    * `--all`: every installable component and block in the registry
    * `--force`: overwrite edited copies and files `add` did not write
    * `--yes`: do not ask before installing dependencies that were not named
    * `--dry-run`: print every write, write nothing
    * `--namespace`: the components' module prefix
      (default `<WebModule>.Components.UI`; stored in `moja_ui.json`)
    * `--path`: where the components go
      (default `lib/<app>_web/components/ui`; stored in `moja_ui.json`)
    * `--registry`: read another registry, the folder that holds its
      `registry.json` (default: the one in the package)
  """

  use Mix.Task

  alias MojaUI.Installer.{JsImports, Manifest, PoMerge, Project, UiModule, Writer}
  alias MojaUI.Registry

  @switches [
    all: :boolean,
    force: :boolean,
    yes: :boolean,
    dry_run: :boolean,
    namespace: :string,
    path: :string,
    registry: :string
  ]

  @impl Mix.Task
  def run(argv) do
    {opts, names} = OptionParser.parse!(argv, strict: @switches)

    project = ok!(Project.detect(File.cwd!(), opts))
    {:ok, manifest, manifest_exists?} = ok3!(Manifest.load(project))
    project = ok!(Manifest.apply_to(manifest, project, opts))
    manifest = %{manifest | "namespace" => project.namespace, "path" => project.path}

    registry_dir = registry_dir(opts)
    registry = ok!(Registry.load(Path.join(registry_dir, "registry.json")), &registry_error/1)

    requested =
      cond do
        opts[:all] ->
          for entry <- registry["components"], entry["docs_only"] != true, do: entry["name"]

        names != [] ->
          names |> Enum.map(&registry_name(&1, registry)) |> Enum.uniq()

        true ->
          Mix.raise("Usage: mix moja_ui.add <names> [--all] [--force] [--yes] [--dry-run]")
      end

    docs_only =
      for entry <- registry["components"],
          entry["name"] in requested and entry["docs_only"] == true,
          do: entry

    if docs_only != [] do
      names = Enum.map_join(docs_only, ", ", & &1["name"])
      parts = docs_only |> Enum.flat_map(&(&1["depends_on"] || [])) |> Enum.uniq()

      Mix.raise(
        "moja_ui.add: #{names} is documentation only and cannot be installed" <>
          if(parts == [],
            do: "",
            else: ". Add what it is made of: mix moja_ui.add #{Enum.join(parts, " ")}"
          )
      )
    end

    entries = ok!(Registry.resolve(registry, requested), &resolve_error/1)

    if manifest["gettext"] == false and not manifest_exists? do
      Mix.shell().info([
        :yellow,
        "No Gettext backend found. Copies will import #{project.namespace}.NoGettext; " <>
          "run mix moja_ui.init --no-gettext to create it.",
        :reset
      ])
    end

    installed = Manifest.installed(manifest)

    {to_install, kept} =
      Enum.split_with(entries, fn entry ->
        entry["name"] in requested or entry["name"] not in installed
      end)

    confirm_dependencies!(to_install, requested, opts)

    copies = Enum.map(to_install, &copy(&1, project, manifest, registry_dir))
    check_conflicts!(copies, project, manifest, opts)

    manifest =
      Enum.reduce(copies, manifest, fn copy, acc ->
        Manifest.put_component(acc, copy.name, %{
          "version" => MojaUI.version(),
          "sha256" => Manifest.files_hash(Enum.map(copy.files, &elem(&1, 1))),
          "files" => Enum.map(copy.files, &elem(&1, 0))
        })
      end)

    by_name = Map.new(registry["components"], &{&1["name"], &1})
    all_installed = Manifest.installed(manifest)

    {ui_plan, ui_note} = ui_plan(project, copies, manifest, all_installed)

    widgets = Enum.flat_map(all_installed, &List.wrap(by_name[&1] && by_name[&1]["js"]))
    js_plan = js_plan(project, widgets)

    po_plan =
      if manifest["gettext"] == false do
        []
      else
        msgids = Enum.flat_map(to_install, &List.wrap(&1["gettext"]))
        PoMerge.plan(project.root, Path.join(registry_dir, "gettext"), msgids)
      end

    plan =
      Enum.flat_map(copies, & &1.files) ++
        ui_plan ++ js_plan ++ po_plan ++ [{Manifest.file_name(), Manifest.encode(manifest)}]

    ui_new? = Enum.any?(ui_plan, fn {rel, _} -> Writer.read(project.root, rel) == nil end)

    if opts[:dry_run], do: Mix.shell().info("Dry run: nothing is written.")
    Writer.apply(project.root, plan, dry_run: opts[:dry_run] || false)

    for entry <- kept do
      Mix.shell().info("* kept #{entry["name"]} (already installed)")
    end

    print_sizes(to_install)
    if ui_note, do: Mix.shell().info(ui_note)
    print_locale_hints(project, manifest, registry_dir, to_install)
    print_next_steps(project, ui_new?, js_plan)
  end

  ## Planning

  defp registry_dir(opts) do
    case opts[:registry] do
      nil -> Application.app_dir(:moja_ui, "priv/registry")
      path -> Path.expand(path)
    end
  end

  # Registry names are snake case; `dropdown-menu` on the command line means
  # `dropdown_menu`. A name the registry has as given is kept as it is.
  defp registry_name(name, registry) do
    if Enum.any?(registry["components"], &(&1["name"] == name)),
      do: name,
      else: String.replace(name, "-", "_")
  end

  defp confirm_dependencies!(to_install, requested, opts) do
    extra = for e <- to_install, e["name"] not in requested, do: e["name"]

    cond do
      extra == [] or opts[:yes] ->
        :ok

      Mix.shell().yes?(
        "#{Enum.join(requested, ", ")} also needs #{Enum.join(extra, ", ")}, " <>
            "which is not installed. Install it too?"
      ) ->
        :ok

      true ->
        Mix.raise("moja_ui.add: cancelled, nothing was written")
    end
  end

  # Reads and rewrites a component's files. Returns `%{name, entry, files: [{rel, content}]}`.
  defp copy(entry, project, manifest, registry_dir) do
    files =
      Enum.map(List.wrap(entry["files"]), fn file ->
        source_path = Path.join(registry_dir, file)

        source =
          case File.read(source_path) do
            {:ok, source} -> source
            {:error, _} -> Mix.raise("moja_ui.add: the registry has no #{file}")
          end

        rel = Path.join(project.path, file |> Path.basename() |> String.replace("-", "_"))
        {rel, rewrite(source, project, manifest)}
      end)

    %{name: entry["name"], entry: entry, files: files}
  end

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

  defp check_conflicts!(copies, project, manifest, opts) do
    owners = Manifest.owners(manifest)

    conflicts =
      Enum.flat_map(copies, fn copy ->
        recorded = Manifest.component(manifest, copy.name)
        status = recorded && Manifest.status(project.root, recorded)

        for {rel, content} <- copy.files,
            reason = conflict(project.root, rel, content, copy.name, owners, status),
            do: {rel, reason}
      end)

    cond do
      conflicts == [] ->
        :ok

      opts[:force] ->
        for {rel, reason} <- conflicts,
            do: Mix.shell().info([:yellow, "* overwriting #{rel} (#{reason}, --force)", :reset])

      true ->
        for {rel, reason} <- conflicts do
          Mix.shell().error("#{rel}: #{reason}")
        end

        Mix.raise(
          "moja_ui.add: nothing was written. Use --force to overwrite, " <>
            "or mix moja_ui.diff to see the changes."
        )
    end
  end

  defp conflict(root, rel, content, name, owners, status) do
    case File.read(Path.join(root, rel)) do
      {:error, _} ->
        nil

      {:ok, ^content} ->
        nil

      {:ok, _} ->
        cond do
          owners[rel] != name ->
            "exists, and mix moja_ui.add did not write it"

          status == :edited ->
            "edited since it was installed (its hash differs from moja_ui.json)"

          true ->
            nil
        end
    end
  end

  defp ui_plan(project, copies, manifest, all_installed) do
    rel = UiModule.file(project.path)
    current = Writer.read(project.root, rel)
    new_modules = Map.new(copies, &{&1.name, module_of(&1.files)})

    modules =
      Enum.map(all_installed, fn name ->
        new_modules[name] || installed_module(project, manifest, name)
      end)

    case UiModule.update(current, project.namespace, Enum.reject(modules, &is_nil/1)) do
      {:ok, content} ->
        {[{rel, content}], nil}

      {:error, message} ->
        lines = Enum.map_join(modules, "\n", &"      import #{&1}")
        {[], "#{rel}: #{message}. Add these lines to its quote block:\n#{lines}"}
    end
  end

  defp module_of([{_rel, content} | _]) do
    case Regex.run(~r/^\s*defmodule\s+([A-Z][\w.]*)\s+do/m, content) do
      [_, module] -> module
      nil -> nil
    end
  end

  defp installed_module(project, manifest, name) do
    with %{"files" => [file | _]} <- Manifest.component(manifest, name),
         content when is_binary(content) <- Writer.read(project.root, file),
         module when is_binary(module) <- module_of([{file, content}]) do
      module
    else
      _ -> project.namespace <> "." <> Macro.camelize(String.replace(name, "-", "_"))
    end
  end

  defp js_plan(project, widgets) do
    rel = JsImports.file()
    current = Writer.read(project.root, rel)

    if widgets == [] and current == nil,
      do: [],
      else: [{rel, JsImports.update(current, widgets)}]
  end

  ## Output

  defp print_sizes(entries) do
    sized = for e <- entries, e["class"] == "c", do: e

    if sized != [] do
      Mix.shell().info("\nJavaScript (UI SDK widgets, gzipped):")

      for e <- sized do
        size = if e["js_gz_kb"], do: "#{e["js_gz_kb"]} KB", else: "size unknown"
        widgets = Enum.join(List.wrap(e["js"]), ", ")
        Mix.shell().info("  #{e["name"]}: #{size} (#{widgets})")
      end

      Mix.shell().info(
        "  Widgets share one UI SDK core; the total for several is less than the sum."
      )
    end
  end

  # A locale the components are translated into that the host has no folder
  # for gets no messages: say which folder would take them.
  defp print_locale_hints(_project, %{"gettext" => false}, _registry_dir, _entries), do: :ok

  defp print_locale_hints(project, _manifest, registry_dir, entries) do
    msgids = Enum.flat_map(entries, &List.wrap(&1["gettext"]))

    for locale <-
          PoMerge.missing_locales(project.root, Path.join(registry_dir, "gettext"), msgids) do
      Mix.shell().info(
        "Note: these components have #{locale} text, but this app has no priv/gettext/#{locale}; " <>
          "create priv/gettext/#{locale}/LC_MESSAGES and run this command again to add it."
      )
    end

    :ok
  end

  defp print_next_steps(project, ui_new?, js_plan) do
    app_js = project.app_js && Writer.read(project.root, project.app_js)

    steps =
      [
        ui_new? &&
          "Add `use #{project.namespace}` to html_helpers in #{project.web_module}.",
        js_plan != [] && app_js && not (app_js =~ ~r/import\s+["']\.\/moja_ui(\.js)?["']/) &&
          ~s(Add `import "./moja_ui"` to #{project.app_js}.)
      ]
      |> Enum.filter(&is_binary/1)

    if steps != [] do
      Mix.shell().info("\nNext steps (mix moja_ui.init does these for you):")
      Enum.each(steps, &Mix.shell().info("  * " <> &1))
    end
  end

  ## Errors

  defp ok!(result, format \\ & &1)
  defp ok!({:ok, value}, _format), do: value
  defp ok!({:error, reason}, format), do: Mix.raise("moja_ui.add: " <> format.(reason))

  defp ok3!({:ok, _, _} = ok), do: ok
  defp ok3!({:error, reason}), do: Mix.raise("moja_ui.add: " <> reason)

  defp registry_error({:read, path, reason}),
    do: "cannot read the registry #{path}: #{:file.format_error(reason)}"

  defp registry_error({:decode, path, reason}),
    do: "the registry #{path} is not valid: #{inspect(reason)}"

  defp resolve_error({:unknown, name}),
    do: "no component named #{inspect(name)} (mix moja_ui.list shows them all)"

  defp resolve_error({:cycle, names}),
    do: "the registry has a dependency cycle: " <> Enum.join(names, " -> ")
end
