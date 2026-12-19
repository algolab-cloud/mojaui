defmodule MojaUI.Installer.Doctor do
  @moduledoc """
  The checks behind `mix moja_ui.doctor`.

  `run/1` reads the host's files and returns a list of sections, each with its
  findings. It writes nothing and prints nothing; the task formats the result.

      %{title: "UI SDK stamps", findings: [%{level: :error, message: "..."}]}

  A finding is an `:error` (the task exits 1) or a `:warning`. The checks:

    * **Copies**: every file `moja_ui.json` records is still there
    * **UI SDK stamps**: a class C copy's `use MojaUI.Component, sdk: "..."`
      names the core's UI SDK build or one on its compatible list
    * **JavaScript imports**: `assets/js/moja_ui.js` has one `import
      "moja_ui/<widget>"` line for each widget an installed component needs
      (a missing line is an error), and no line for a widget nobody uses (a
      warning)
    * **Theme tokens**: `assets/css/moja_ui.css` defines every custom property
      the registry theme defines (values may change, names may not)
    * **Translations**: every msgid of the installed components is in each
      host locale's `moja_ui.po`; an empty `msgstr` is reported as "to
      translate" (not for `en`, whose msgid is the text)

  The browser floor is a constant of the plan (5.4); the task prints it.
  """

  alias MojaUI.Installer.{JsImports, Manifest}

  # Expo comes with :gettext, which is optional.
  @compile {:no_warn_undefined, [Expo.PO]}

  @css_file "assets/css/moja_ui.css"
  @po_dir "priv/gettext"
  @domain "moja_ui"
  @stamp ~r/use\s+MojaUI\.Component\s*,[^\n]*?\bsdk:\s*"([^"]+)"/
  @import_re ~r/^\s*import\s+["']moja_ui\/([\w-]+)["'];?\s*$/
  @app_js_import ~r/import\s+["']\.\/moja_ui(\.js)?["']/

  @browser_floor "Chrome 114, Safari 17, Firefox 125 (Popover API, ElementInternals)"

  @type finding :: %{level: :error | :warning, message: String.t()}
  @type section :: %{title: String.t(), findings: [finding()]}

  @doc "The browser floor the docs state (plan 5.4), as one line."
  @spec browser_floor() :: String.t()
  def browser_floor, do: @browser_floor

  @doc """
  Runs every check.

  Options:

    * `:root`: the host project's root (required)
    * `:manifest`: the loaded `moja_ui.json` (required)
    * `:registry`: the loaded registry, `%{"components" => [...]}` (required)
    * `:registry_dir`: the registry's directory, where `theme/moja_ui.css` is (required)
    * `:sdk`: `%{sdk_version: String.t() | nil, compatible: [String.t()]}`
      (default: the core's, from `MojaUI`)
    * `:app_js`: the host's `app.js`, relative to `:root`, or `nil`
  """
  @spec run(keyword()) :: [section()]
  def run(opts) do
    root = Keyword.fetch!(opts, :root)
    manifest = Keyword.fetch!(opts, :manifest)
    registry = Keyword.fetch!(opts, :registry)
    registry_dir = Keyword.fetch!(opts, :registry_dir)

    sdk =
      Keyword.get_lazy(opts, :sdk, fn ->
        %{sdk_version: MojaUI.sdk_version(), compatible: MojaUI.compatible_sdk_versions()}
      end)

    by_name = Map.new(registry["components"], &{&1["name"], &1})

    installed =
      for name <- Manifest.installed(manifest),
          do: %{name: name, recorded: Manifest.component(manifest, name), entry: by_name[name]}

    [
      %{title: "Copies", findings: copies(root, installed)},
      %{title: "UI SDK stamps", findings: stamps(root, installed, sdk)},
      %{
        title: "JavaScript imports",
        findings: imports(root, installed, Keyword.get(opts, :app_js))
      },
      %{title: "Theme tokens", findings: tokens(root, registry_dir)},
      %{title: "Translations", findings: translations(root, manifest, installed)}
    ]
  end

  @doc "Counts `{errors, warnings}` over sections."
  @spec counts([section()]) :: {non_neg_integer(), non_neg_integer()}
  def counts(sections) do
    findings = Enum.flat_map(sections, & &1.findings)
    {Enum.count(findings, &(&1.level == :error)), Enum.count(findings, &(&1.level == :warning))}
  end

  ## Copies

  defp copies(root, installed) do
    for %{name: name, recorded: recorded} <- installed,
        file <- List.wrap(recorded["files"]),
        not File.regular?(Path.join(root, file)) do
      error("#{name}: #{file} is missing (mix moja_ui.add #{name} copies it again)")
    end
  end

  ## UI SDK stamps

  defp stamps(root, installed, sdk) do
    class_c = Enum.filter(installed, &(&1.entry && &1.entry["class"] == "c"))

    cond do
      class_c == [] ->
        []

      is_nil(sdk.sdk_version) ->
        [
          warning(
            "the installed moja_ui carries no UI SDK build (priv/static/moja_ui/manifest.json), " <>
              "so the stamps of #{Enum.map_join(class_c, ", ", & &1.name)} cannot be checked"
          )
        ]

      true ->
        Enum.flat_map(class_c, &stamp_finding(root, &1, sdk))
    end
  end

  defp stamp_finding(root, %{name: name, recorded: recorded}, sdk) do
    found =
      Enum.find_value(List.wrap(recorded["files"]), fn file ->
        with {:ok, body} <- File.read(Path.join(root, file)),
             [_, version] <- Regex.run(@stamp, body) do
          {file, version}
        else
          _ -> nil
        end
      end)

    case found do
      nil ->
        [
          warning(
            "#{name}: no `use MojaUI.Component, sdk: \"…\"` stamp in its copy, " <>
              "so a UI SDK mismatch would go unnoticed"
          )
        ]

      {_file, version} ->
        if version == sdk.sdk_version or version in sdk.compatible do
          []
        else
          [
            error(
              "#{name}: copied for UI SDK #{version}, but the installed moja_ui carries " <>
                "UI SDK #{sdk.sdk_version} (compatible: #{Enum.join(sdk.compatible, ", ")}). " <>
                "Run `mix moja_ui.update #{name}`"
            )
          ]
        end
    end
  end

  ## JavaScript imports

  defp imports(root, installed, app_js) do
    needed =
      for %{name: name, entry: entry} <- installed,
          entry,
          widget <- List.wrap(entry["js"]),
          reduce: %{} do
        acc -> Map.update(acc, widget, [name], &(&1 ++ [name]))
      end

    file = JsImports.file()

    case File.read(Path.join(root, file)) do
      {:error, _} when needed == %{} ->
        []

      {:error, _} ->
        [
          error(
            "#{file} is missing, so no widget loads. It must import: " <>
              Enum.map_join(Enum.sort(Map.keys(needed)), ", ", &~s("moja_ui/#{&1}"))
          )
        ]

      {:ok, body} ->
        present =
          for line <- String.split(body, "\n"), match = Regex.run(@import_re, line), do: tl(match)

        present = present |> List.flatten() |> MapSet.new()

        missing =
          for {widget, names} <- Enum.sort(needed), widget not in present do
            error("#{Enum.join(names, ", ")}: #{file} has no `import \"moja_ui/#{widget}\"` line")
          end

        extra =
          for widget <- Enum.sort(present), not Map.has_key?(needed, widget) do
            warning("#{file} imports \"moja_ui/#{widget}\", which no installed component needs")
          end

        missing ++ extra ++ app_js_finding(root, app_js, needed)
    end
  end

  defp app_js_finding(_root, _app_js, needed) when needed == %{}, do: []
  defp app_js_finding(_root, nil, _needed), do: []

  defp app_js_finding(root, app_js, _needed) do
    case File.read(Path.join(root, app_js)) do
      {:ok, body} ->
        if body =~ @app_js_import,
          do: [],
          else: [warning(~s(#{app_js} does not `import "./moja_ui"`, so the widgets never load))]

      {:error, _} ->
        []
    end
  end

  ## Theme tokens

  defp tokens(root, registry_dir) do
    theme = Path.join(registry_dir, "theme/moja_ui.css")

    with {:theme, {:ok, theme_css}} <- {:theme, File.read(theme)},
         {:host, {:ok, host_css}} <- {:host, File.read(Path.join(root, @css_file))} do
      expected = token_names(theme_css)
      have = MapSet.new(token_names(host_css))
      missing = Enum.reject(expected, &MapSet.member?(have, &1))

      case missing do
        [] ->
          []

        _ ->
          [
            error(
              "#{@css_file} does not define #{length(missing)} token" <>
                "#{if length(missing) == 1, do: "", else: "s"} the components use: " <>
                "#{Enum.join(missing, ", ")}. Change a token's value, never its name"
            )
          ]
      end
    else
      {:theme, _} ->
        [warning("the registry has no theme/moja_ui.css, so the token names cannot be checked")]

      {:host, _} ->
        [error("#{@css_file} is missing (mix moja_ui.init writes it)")]
    end
  end

  # Every `--name:` declaration (also in minified CSS), comments removed, sorted
  # and unique. A `var(--name)` has no colon after the name, so it is not one.
  defp token_names(css) do
    css
    |> String.replace(~r{/\*.*?\*/}s, "")
    |> then(&Regex.scan(~r/(?<![\w-])(--[A-Za-z0-9_-]+)\s*:/, &1, capture: :all_but_first))
    |> List.flatten()
    |> Enum.uniq()
    |> Enum.sort()
  end

  ## Translations

  defp translations(_root, %{"gettext" => false}, _installed), do: []

  defp translations(root, _manifest, installed) do
    msgids =
      for %{name: name, entry: entry} <- installed,
          entry,
          id <- List.wrap(entry["gettext"]),
          reduce: %{} do
        acc -> Map.update(acc, id, [name], &(&1 ++ [name]))
      end

    cond do
      msgids == %{} ->
        []

      not Code.ensure_loaded?(Expo.PO) ->
        [warning("translations were not checked: this needs the :gettext dependency (Expo)")]

      true ->
        root
        |> Path.join(@po_dir <> "/*")
        |> Path.wildcard()
        |> Enum.filter(&File.dir?/1)
        |> Enum.map(&Path.basename/1)
        |> Enum.sort()
        |> Enum.flat_map(&locale_findings(root, &1, msgids))
    end
  end

  defp locale_findings(root, locale, msgids) do
    rel = Path.join([@po_dir, locale, "LC_MESSAGES", "#{@domain}.po"])

    case Expo.PO.parse_file(Path.join(root, rel)) do
      {:error, :enoent} ->
        [error("#{locale}: #{rel} is missing; none of the components' messages are translated")]

      {:error, reason} ->
        [error("#{locale}: #{rel} cannot be parsed: #{inspect(reason)}")]

      {:ok, %{messages: messages}} ->
        have = Map.new(messages, &{id_of(&1), translated?(&1)})
        wanted = msgids |> Map.keys() |> Enum.sort()

        missing = Enum.reject(wanted, &Map.has_key?(have, &1))
        blank = Enum.filter(wanted, &(Map.get(have, &1) == false))

        List.flatten([
          messages_finding(:error, locale, rel, missing, "missing from", msgids),
          if(source_locale?(locale),
            do: [],
            else: messages_finding(:warning, locale, rel, blank, "to translate in", msgids)
          )
        ])
    end
  end

  defp messages_finding(_level, _locale, _rel, [], _what, _msgids), do: []

  defp messages_finding(level, locale, rel, ids, what, msgids) do
    list =
      Enum.map_join(ids, "; ", fn id -> "\"#{id}\" (#{Enum.join(msgids[id], ", ")})" end)

    message = "#{locale}: #{length(ids)} message#{plural(ids)} #{what} #{rel}: #{list}"

    [%{level: level, message: message}]
  end

  defp plural([_]), do: ""
  defp plural(_), do: "s"

  defp source_locale?(locale), do: locale == "en" or String.starts_with?(locale, ["en_", "en-"])

  defp id_of(message), do: message |> Map.fetch!(:msgid) |> IO.iodata_to_binary()

  defp translated?(%{msgstr: msgstr}) when is_map(msgstr),
    do: Enum.all?(Map.values(msgstr), &(IO.iodata_to_binary(&1) != ""))

  defp translated?(%{msgstr: msgstr}), do: IO.iodata_to_binary(msgstr) != ""

  ## Findings

  defp error(message), do: %{level: :error, message: message}
  defp warning(message), do: %{level: :warning, message: message}
end
