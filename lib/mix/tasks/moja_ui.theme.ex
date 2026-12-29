defmodule Mix.Tasks.MojaUi.Theme do
  @shortdoc "Writes a preset's values into your theme file"

  @moduledoc """
  Gives an app that has mojaui another theme.

      mix moja_ui.theme CODE
      mix moja_ui.theme CODE --dry-run
      mix moja_ui.theme CODE --replace-edits

  `CODE` is a preset code from the theme builder of the docs. The task changes
  token values in `assets/css/moja_ui.css`, in `:root` and in the dark block, and
  nothing else in the file. `moja_ui.json` records the code.

  ## Your own edits

  A value that is neither the last preset's nor a shipped one is an edit of
  yours. Each is printed with the preset's value beside it, and **kept**, unless you
  give `--replace-edits`. A theme is checked for contrast as a whole, so look at
  the kept ones again.

  A file from an older version may not have every token. Then your file is left
  as it is, and the new one, with the preset and your edits, is written beside it
  as `assets/css/moja_ui.css.new`, as `mix moja_ui.update` does.

  ## Fonts

  A preset may name fonts. The task writes their names and prints what to do to
  serve them yourself: it does not download anything.

  ## Options

    * `--replace-edits`: the preset's values replace your edits too
    * `--dry-run`: print every change, write nothing
    * `--yes`: do not ask before writing
  """

  use Mix.Task

  alias MojaUI.Installer.{Manifest, Project, Writer}
  alias MojaUI.Theme
  alias MojaUI.Theme.Stylesheet

  @file_name "assets/css/moja_ui.css"
  @switches [replace_edits: :boolean, dry_run: :boolean, yes: :boolean, registry: :string]

  @impl Mix.Task
  def run(argv) do
    {opts, rest} = OptionParser.parse!(argv, strict: @switches)

    code =
      case rest do
        [code] -> code
        _ -> Mix.raise("Usage: mix moja_ui.theme CODE [--replace-edits] [--dry-run] [--yes]")
      end

    theme = decode!("moja_ui.theme", code)
    project = ok!(Project.detect(File.cwd!()))

    {manifest, _exists?} =
      case Manifest.load(project) do
        {:ok, manifest, exists?} -> {manifest, exists?}
        {:error, reason} -> Mix.raise("moja_ui.theme: " <> reason)
      end

    css =
      Writer.read(project.root, @file_name) ||
        Mix.raise("moja_ui.theme: no #{@file_name}. Run mix moja_ui.init --preset #{code}")

    current = read!(css, @file_name)
    shipped_css = File.read!(shipped(opts))
    wanted = Stylesheet.values(theme)
    shipped = read!(shipped_css, "the package's theme")
    edits = edits(current, [last(manifest), shipped, first_look()], wanted)
    values = if opts[:replace_edits], do: wanted, else: without(wanted, edits)

    print_edits(edits, opts)

    case Stylesheet.put(css, values) do
      {:ok, new, []} ->
        changed = count_changes(css, new)
        manifest = Map.put(manifest, "theme", code)

        if opts[:dry_run], do: Mix.shell().info("Dry run: nothing is written.")

        Mix.shell().info(
          "#{changed} #{if changed == 1, do: "value changes", else: "values change"} in #{@file_name}."
        )

        confirm!(changed, opts)

        Writer.apply(
          project.root,
          [{@file_name, new}, {Manifest.file_name(), Manifest.encode(manifest)}],
          dry_run: opts[:dry_run] || false
        )

        print_fonts(theme)

      {:ok, _partial, missing} ->
        propose(project, shipped_css, wanted, edits, missing, opts)
    end
  end

  # The file is too old for this preset: the new one goes beside it.
  defp propose(project, shipped_css, wanted, edits, missing, opts) do
    own = if opts[:replace_edits], do: [], else: edits

    wanted =
      Enum.reduce(own, wanted, fn {block, token, mine, _}, acc ->
        put_in(acc, [block, token], mine)
      end)

    names = missing |> Enum.map(&"--#{elem(&1, 1)}") |> Enum.uniq()
    {:ok, new, _} = Stylesheet.put(shipped_css, wanted)

    Mix.shell().info([
      :yellow,
      "#{@file_name} has no #{Enum.join(names, ", ")}: it is from another version of mojaui. " <>
        "Your file is untouched.",
      :reset
    ])

    Writer.apply(project.root, [{@file_name <> ".new", new}], dry_run: opts[:dry_run] || false)

    Mix.shell().info(
      "Compare the two. When you have moved over any rules of your own, put the .new file in place " <>
        "of the old one. Nothing was merged."
    )
  end

  defp shipped(opts) do
    dir = opts[:registry] && Path.expand(opts[:registry])

    [
      dir && Path.join(dir, "theme/moja_ui.css"),
      Application.app_dir(:moja_ui, "priv/registry/theme/moja_ui.css")
    ]
    |> Enum.find(&(&1 && File.regular?(&1))) ||
      Mix.raise("moja_ui.theme: the package has no priv/registry/theme/moja_ui.css")
  end

  # What `moja_ui.css` shipped with before "calm": nobody's edit either.
  defp first_look, do: Stylesheet.values(%Theme{style: "standard"})

  defp last(manifest) do
    case Theme.decode(manifest["theme"]) do
      {:ok, theme} -> Stylesheet.values(theme)
      {:error, _} -> %{root: %{}, dark: %{}}
    end
  end

  # `[{block, token, mine, wanted}]`: values that no known theme gave.
  defp edits(current, known, wanted) do
    for block <- [:root, :dark],
        {token, new} <- Enum.sort(wanted[block]),
        mine = current[block][token],
        mine != new,
        Enum.all?(known, &(&1[block][token] != mine)),
        do: {block, token, mine, new}
  end

  defp without(wanted, edits) do
    Enum.reduce(edits, wanted, fn {block, token, _, _}, acc ->
      Map.update!(acc, block, &Map.delete(&1, token))
    end)
  end

  defp print_edits([], _opts), do: :ok

  defp print_edits(edits, opts) do
    head =
      if opts[:replace_edits],
        do: "You have edited these values. The preset replaces them:",
        else: "You have edited these values. They are kept (--replace-edits takes the preset's):"

    Mix.shell().info([:yellow, head, :reset])

    for {block, token, mine, new} <- edits do
      place = if block == :root, do: "", else: " (dark)"
      Mix.shell().info("    --#{token}#{place}: #{mine}   preset: #{new}")
    end
  end

  defp count_changes(old, new) do
    {old, new} = {read!(old, @file_name), read!(new, @file_name)}

    Enum.sum(
      for block <- [:root, :dark],
          do: Enum.count(new[block], fn {token, value} -> old[block][token] != value end)
    )
  end

  defp confirm!(changed, opts) do
    if (changed == 0 or opts[:yes]) || opts[:dry_run] || Mix.shell().yes?("Continue?"),
      do: :ok,
      else: Mix.raise("moja_ui.theme: cancelled, nothing was written")
  end

  defp read!(css, name) do
    case Stylesheet.read(css) do
      {:ok, values} ->
        values

      {:error, block} ->
        rule = if block == :root, do: ":root { … }", else: ~s(.dark, [data-theme="dark"] { … })
        Mix.raise("moja_ui.theme: #{name} has no `#{rule}` block, so nothing was written")
    end
  end

  @doc false
  def decode!(task, code) do
    case Theme.decode(code) do
      {:ok, theme} ->
        theme

      {:error, :version} ->
        Mix.raise("#{task}: preset #{code} is from a newer version of mojaui. Update moja_ui")

      {:error, :invalid} ->
        Mix.raise("#{task}: #{inspect(code)} is not a preset code. Copy it again, whole")
    end
  end

  @doc false
  def print_fonts(theme) do
    case Theme.fonts(theme) do
      [] ->
        :ok

      fonts ->
        names = Enum.map_join(fonts, " and ", & &1.name)
        files = Enum.flat_map(fonts, &Theme.font_files/1)

        curls =
          Enum.map_join(files, "\n", fn {file, url} ->
            "        curl -fL -o priv/static/fonts/#{file} \\\n          #{url}"
          end)

        Mix.shell().info(
          "\nThis theme uses #{names} (SIL Open Font License 1.1). Until your app serves it, " <>
            "the system's font shows.\n\n  1. Fetch the files:\n\n" <>
            "        mkdir -p priv/static/fonts\n" <>
            curls <>
            "\n\n  2. Add to assets/css/app.css, after the imports:\n\n" <>
            indent(Theme.font_css(theme)) <>
            "\n  3. `static_paths` in your web module must have `fonts` (a new Phoenix app has it)."
        )
    end
  end

  defp indent(css) do
    css
    |> String.split("\n")
    |> Enum.map_join("\n", &if(&1 == "", do: "", else: "        " <> &1))
  end

  defp ok!({:ok, value}), do: value
  defp ok!({:error, reason}), do: Mix.raise("moja_ui.theme: " <> reason)
end
