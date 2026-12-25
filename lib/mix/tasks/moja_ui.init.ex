defmodule Mix.Tasks.MojaUi.Init do
  @shortdoc "Sets up MojaUI in this app"

  @moduledoc """
  Sets up MojaUI in a Phoenix app, once, before `mix moja_ui.add`.

      mix moja_ui.init
      mix moja_ui.init --no-gettext
      mix moja_ui.init --preset CODE

  It writes:

    * `moja_ui.json`, the record of what is installed (see
      `MojaUI.Installer.Manifest`)
    * `assets/css/moja_ui.css`, the theme tokens (yours to edit: change the
      values, never the names)
    * `assets/js/moja_ui.js`, the UI SDK widget imports, managed by
      `mix moja_ui.add`
    * `<path>/ui.ex`, the module that imports every installed component
    * `<path>/no_gettext.ex`, with `--no-gettext` or when the app has no
      Gettext backend

  It installs `icon`, which every other component uses, and patches three
  files, each once:

    * `assets/css/app.css`: `@import "./moja_ui.css";` after the
      `@import "tailwindcss"` line, and the app's own one-line
      `@custom-variant dark` turned into a comment, so MojaUI's variant
      (`.dark` or `[data-theme=dark]`) is the one Tailwind uses
    * `assets/js/app.js`: `import "./moja_ui"` after the last `import`
    * the application module: `TwMerge.Cache` in its children, which
      `cn/1` needs

  When a file has no safe place for its line, `init` leaves it alone and
  prints the line to add. It never edits the web module: it prints the
  `use <Namespace>` line for `html_helpers`, and the `except:` list for the
  `CoreComponents` functions that have the same names as MojaUI's (`button`,
  `input`, `table`, `icon` in a new Phoenix app).

  Files that exist are kept: `init` does not overwrite your `moja_ui.css`, your
  `ui.ex` or the `NoGettext` module. Running `init` again changes nothing.

  ## Options

    * `--preset`: the code of a theme, from the theme builder of the docs. The new
      `assets/css/moja_ui.css` gets its values. For an app that has the file
      already, use `mix moja_ui.theme CODE`
    * `--namespace`: the components' module prefix
      (default `<WebModule>.Components.UI`)
    * `--path`: where the components go (default `lib/<app>_web/components/ui`)
    * `--no-gettext`: for an app without Gettext. Writes
      `<Namespace>.NoGettext`, whose `dgettext` and `dngettext` macros return
      the English text, and records `"gettext": false` so that
      `mix moja_ui.add` points each copy at it
    * `--yes`: do not ask before writing
    * `--dry-run`: print every write, write nothing
  """

  use Mix.Task

  alias Mix.Tasks.MojaUi.Add
  alias Mix.Tasks.MojaUi.Theme, as: ThemeTask
  alias MojaUI.Installer.{Init, JsImports, Manifest, NoGettext, Project, UiModule, Writer}
  alias MojaUI.Registry
  alias MojaUI.Theme
  alias MojaUI.Theme.Stylesheet

  @switches [
    namespace: :string,
    path: :string,
    preset: :string,
    gettext: :boolean,
    yes: :boolean,
    dry_run: :boolean,
    registry: :string
  ]

  @theme_file "assets/css/moja_ui.css"

  @impl Mix.Task
  def run(argv) do
    {opts, rest} = OptionParser.parse!(argv, strict: @switches)

    if rest != [] do
      Mix.raise(
        "Usage: mix moja_ui.init [--namespace M] [--path P] [--no-gettext] [--preset CODE] [--yes] [--dry-run]"
      )
    end

    dry_run = opts[:dry_run] || false
    theme = opts[:preset] && ThemeTask.decode!("moja_ui.init", opts[:preset])

    project = ok!(Project.detect(File.cwd!(), opts))
    {:ok, manifest, manifest_exists?} = ok3!(Manifest.load(project))
    project = ok!(Manifest.apply_to(manifest, project, opts))

    gettext = gettext!(project, manifest, manifest_exists?, opts)
    registry_dir = registry_dir(opts)
    theme_css = theme_css(registry_dir, theme)

    if theme && Writer.read(project.root, @theme_file) not in [nil, theme_css] do
      Mix.raise(
        "moja_ui.init: #{@theme_file} exists, and init does not change it. " <>
          "Run mix moja_ui.theme #{opts[:preset]}, which shows what you have edited"
      )
    end

    manifest =
      Map.merge(manifest, %{
        "namespace" => project.namespace,
        "path" => project.path,
        "gettext" => gettext
      })
      |> then(&if(theme, do: Map.put(&1, "theme", opts[:preset]), else: &1))

    {plan, kept, manual} = plan(project, manifest, theme_css)

    if dry_run, do: Mix.shell().info("Dry run: nothing is written.")
    confirm!(project, plan, opts)

    Writer.apply(project.root, plan, dry_run: dry_run)
    Enum.each(kept, &Mix.shell().info("* kept #{&1} (it exists)"))

    install_icon(project, manifest, registry_dir, opts)

    if gettext == false and is_nil(project.gettext) and opts[:gettext] != false do
      Mix.shell().info([
        :yellow,
        "\nNo Gettext backend found, so components use " <>
          "#{NoGettext.module(project.namespace)} (as with --no-gettext).",
        :reset
      ])
    end

    print_next_steps(project, manual, registry_dir)
    if theme, do: ThemeTask.print_fonts(theme)
  end

  ## Planning

  defp gettext!(project, manifest, manifest_exists?, opts) do
    wanted =
      cond do
        opts[:gettext] == false -> false
        manifest_exists? -> manifest["gettext"]
        true -> project.gettext || false
      end

    if manifest_exists? and manifest["gettext"] != wanted and
         Manifest.installed(manifest) != [] do
      Mix.raise(
        "moja_ui.init: moja_ui.json has \"gettext\": #{inspect(manifest["gettext"])} and " <>
          "components are installed with it; --no-gettext would not change their copies. " <>
          "Edit moja_ui.json and run mix moja_ui.add <names> --force to switch."
      )
    end

    wanted
  end

  # Returns `{plan, kept_paths, manual_lines}`.
  defp plan(project, manifest, theme_css) do
    created =
      [
        {@theme_file, theme_css},
        {JsImports.file(), JsImports.update(nil, [])},
        {UiModule.file(project.path), ui_module(project.namespace)},
        manifest["gettext"] == false &&
          {NoGettext.file(project.path), NoGettext.render(project.namespace)}
      ]
      |> Enum.filter(& &1)

    {created, kept} =
      Enum.split_with(created, fn {rel, content} ->
        Writer.read(project.root, rel) in [nil, content]
      end)

    {patched, manual} =
      [
        {project.app_css, &Init.patch_css/1, "assets/css/app.css"},
        {project.app_js, &Init.patch_js/1, "assets/js/app.js"},
        {application_file(project), &Init.patch_application/1, "the application module"}
      ]
      |> Enum.map(fn {rel, patch, label} -> patch(project, rel, patch, label) end)
      |> Enum.split_with(&match?({:write, _, _}, &1))

    plan =
      created ++
        Enum.map(patched, fn {:write, rel, content} -> {rel, content} end) ++
        [{Manifest.file_name(), Manifest.encode(manifest)}]

    {plan, Enum.map(kept, &elem(&1, 0)), Enum.map(manual, &elem(&1, 1))}
  end

  defp patch(_project, nil, patch, label) do
    {:manual, {label, manual_line(patch)}}
  end

  defp patch(project, rel, patch, _label) do
    case patch.(Writer.read(project.root, rel)) do
      {:ok, content} -> {:write, rel, content}
      {:manual, line} -> {:manual, {rel, line}}
    end
  end

  defp manual_line(patch) do
    {:manual, line} = patch.("")
    line
  end

  defp ui_module(namespace) do
    {:ok, content} = UiModule.update(nil, namespace, [])
    content
  end

  defp registry_dir(opts) do
    case opts[:registry] do
      nil -> Application.app_dir(:moja_ui, "priv/registry")
      path -> Path.expand(path)
    end
  end

  # The theme comes from the registry given with `--registry` when it has one,
  # else from the package.
  defp theme_source(registry_dir) do
    [
      Path.join(registry_dir, "theme/moja_ui.css"),
      Application.app_dir(:moja_ui, "priv/registry/theme/moja_ui.css")
    ]
    |> Enum.find(&File.regular?/1) ||
      Mix.raise("moja_ui.init: the package has no priv/registry/theme/moja_ui.css")
  end

  defp theme_css(registry_dir, theme) do
    css = File.read!(theme_source(registry_dir))

    with %Theme{} <- theme,
         {:ok, css, []} <- Stylesheet.put(css, Stylesheet.values(theme)) do
      css
    else
      nil -> css
      _ -> Mix.raise("moja_ui.init: this registry's theme/moja_ui.css has no place for a preset")
    end
  end

  defp application_file(project) do
    module =
      case Regex.run(
             ~r/\bmod:\s*\{\s*([A-Z][\w.]*)\s*,/,
             Writer.read(project.root, "mix.exs") || ""
           ) do
        [_, module] -> module
        nil -> nil
      end

    default = "lib/#{project.app}/application.ex"

    cond do
      module == nil -> nil
      Init.module_name(Writer.read(project.root, default) || "") == module -> default
      true -> find_module_file(project, module)
    end
  end

  defp find_module_file(project, module) do
    project.root
    |> Path.join("lib/**/*.ex")
    |> Path.wildcard()
    |> Enum.sort()
    |> Enum.find_value(fn path ->
      if Init.module_name(File.read!(path)) == module, do: Path.relative_to(path, project.root)
    end)
  end

  defp confirm!(project, plan, opts) do
    changes =
      for {rel, content} <- plan,
          Writer.read(project.root, rel) != IO.iodata_to_binary(content),
          do: rel

    cond do
      changes == [] or opts[:yes] == true or opts[:dry_run] == true ->
        :ok

      Mix.shell().yes?(
        "mix moja_ui.init will write #{Enum.join(changes, ", ")} and install icon. Continue?"
      ) ->
        :ok

      true ->
        Mix.raise("moja_ui.init: cancelled, nothing was written")
    end
  end

  ## Icon

  defp install_icon(project, manifest, registry_dir, opts) do
    cond do
      Manifest.component(manifest, "icon") ->
        Mix.shell().info("* kept icon (already installed)")

      opts[:dry_run] ->
        Mix.shell().info("* would install icon (mix moja_ui.add icon)")

      true ->
        File.cd!(project.root, fn ->
          Add.run(["icon", "--yes", "--registry", registry_dir])
        end)
    end
  end

  ## Output

  defp print_next_steps(project, manual, registry_dir) do
    web_rel = "lib/#{project.web}.ex"
    web_source = Writer.read(project.root, web_rel) || ""
    use_line = "use #{project.namespace}"

    steps =
      [
        not (web_source =~ ~r/^\s*#{Regex.escape(use_line)}\s*$/m) &&
          "In #{web_rel}, add this line to html_helpers:\n\n        #{use_line}",
        collision_step(project, web_rel, web_source, registry_dir)
        | Enum.map(manual, &manual_step/1)
      ]
      |> Enum.filter(&is_binary/1)

    if steps != [] do
      Mix.shell().info("\nNext steps:")

      steps
      |> Enum.with_index(1)
      |> Enum.each(fn {step, i} -> Mix.shell().info("\n  #{i}. #{step}") end)
    end

    node_path_note(project)

    Mix.shell().info("\nBrowser floor for MojaUI widgets: #{Init.browser_floor()}.")
  end

  defp manual_step({where, line}) do
    cond do
      line == Init.child() ->
        "Add #{line} to the children list in #{where} (MojaUI.CN.cn/1 needs it):\n\n" <>
          "        children = [\n          #{line},\n          ..."

      line == Init.css_line() ->
        ~s{Add this line to #{where}, after @import "tailwindcss":\n\n        #{line}}

      true ->
        "Add this line to #{where}:\n\n        #{line}"
    end
  end

  defp collision_step(project, web_rel, web_source, registry_dir) do
    with {rel, source} <- core_components(project),
         core_module when is_binary(core_module) <- Init.module_name(source),
         names when names != [] <- Init.collisions(source, registry_names(registry_dir)),
         except = Init.except_line(core_module, names),
         false <- String.contains?(web_source, except) do
      "#{rel} defines #{Enum.join(names, ", ")}, as MojaUI does. " <>
        "In html_helpers in #{web_rel}, replace\n\n" <>
        "        import #{core_module}\n\n     with\n\n        #{except}"
    else
      _ -> nil
    end
  end

  defp core_components(project) do
    default = "lib/#{project.web}/components/core_components.ex"
    module = project.web_module <> ".CoreComponents"

    rel =
      if Writer.read(project.root, default),
        do: default,
        else: find_module_file(project, module)

    rel && {rel, Writer.read(project.root, rel)}
  end

  defp registry_names(registry_dir) do
    case Registry.load(Path.join(registry_dir, "registry.json")) do
      {:ok, %{"components" => components}} -> Enum.map(components, & &1["name"])
      {:error, _} -> []
    end
  end

  # Decision M0-02: esbuild finds `moja_ui/<widget>` by folder name on
  # NODE_PATH, which the default Phoenix config points at the deps folder. A Hex
  # or git dependency lands in `deps/moja_ui`; a path dependency stays where it
  # is, whatever its folder is called, so it needs a link there.
  defp node_path_note(project) do
    mix_exs = Writer.read(project.root, "mix.exs") || ""
    deps = Init.deps_path(mix_exs)

    with path when is_binary(path) <- Init.path_dep(mix_exs),
         full = Path.expand(path, project.root),
         link = Path.expand(Path.join(deps, "moja_ui"), project.root),
         false <- full == link or File.exists?(link) do
      Mix.shell().info([
        :yellow,
        "\nmoja_ui is a path dependency, and esbuild looks for it in #{deps}/, so " <>
          ~s{`import "moja_ui/<widget>"` will not resolve. Link it there:\n\n} <>
          "    ln -s #{full} #{Path.join(deps, "moja_ui")}",
        :reset
      ])
    else
      _ -> :ok
    end
  end

  ## Errors

  defp ok!({:ok, value}), do: value
  defp ok!({:error, reason}), do: Mix.raise("moja_ui.init: " <> reason)

  defp ok3!({:ok, _, _} = ok), do: ok
  defp ok3!({:error, reason}), do: Mix.raise("moja_ui.init: " <> reason)
end
