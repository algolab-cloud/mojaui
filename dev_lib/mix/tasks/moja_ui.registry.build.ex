defmodule Mix.Tasks.MojaUi.Registry.Build do
  @shortdoc "Builds registry.json, the merged .po files and sdk-contract.json from parts"

  @moduledoc """
  Builds the generated registry files from the per-component parts.

  This is a development task of the MojaUI repository. It is never shipped to
  hosts (it lives in `dev_lib/`).

      mix moja_ui.registry.build
      mix moja_ui.registry.build --check

  Reads:

    * `priv/registry/components/<name>.json`, one part per component, with
      `name`, `class` (`a` | `b` | `c`), `description`, `depends_on`, `js`,
      `sdk_strategy` (`ignore` | `attrs` | null), `examples`, `since` and
      `changed_in`, beside its source `priv/registry/components/<name>.ex`.
      A part with `"docs_only": true` is a reference entry and has no `.ex`.
      A part with `"block": true` is a block (CONVENTIONS.md, "Blocks"): built
      and copied like a component, and listed apart.
      A part with `"group": "ai"` stands in the group of that name in the docs.
    * `priv/registry/gettext/parts/<name>.<locale>.po` and
      `priv/registry/gettext/parts/examples/<name>.<locale>.po`
    * `priv/static/moja_ui/manifest.json`, for the widgets' gzipped sizes
    * `js/src/contract/<widget>.json`

  Writes:

    * `priv/registry/registry.json`, sorted by name, adding `files`, `gettext`
      (every msgid of `dgettext("moja_ui", …)` and `dngettext("moja_ui", …)` in
      the source), `js_gz_kb` and `sha256`
    * `priv/registry/gettext/moja_ui.pot` and
      `priv/registry/gettext/<locale>/LC_MESSAGES/moja_ui.po`
    * `priv/registry/gettext/<locale>/LC_MESSAGES/examples.po`
    * `js/src/sdk-contract.json` (when `js/` exists)

  Fails, writing nothing, on: a part that is not valid, an unknown `depends_on`
  name, a dependency cycle, a msgid used in a source (domain `moja_ui`) or an
  example (domain `examples`) that is not in its `en` part or has no Kiswahili
  translation in its `sw` part, a msgid with a context (`dpgettext`), parts that
  translate the same msgid differently (all of them are listed), or a `js` widget
  missing from the manifest.

  The output is deterministic: the same input gives the same bytes.

  ## Options

    * `--check`: writes nothing; exits 1 and lists the files that would change
    * `--root PATH`: the repository root (default: the current directory); used
      by the tests
  """

  use Mix.Task

  alias Expo.Message
  alias Expo.Messages

  @locales ["en", "sw"]
  @classes ["a", "b", "c"]
  @strategies ["ignore", "attrs", nil]
  @list_fields ["depends_on", "js", "examples", "changed_in"]
  @plural_forms "Plural-Forms: nplurals=2; plural=(n != 1);\n"

  @impl Mix.Task
  def run(argv) do
    {opts, _args} = OptionParser.parse!(argv, strict: [check: :boolean, root: :string])
    root = Path.expand(opts[:root] || File.cwd!())

    outputs =
      case build(root) do
        {:ok, outputs} -> outputs
        {:error, message} -> Mix.raise("moja_ui.registry.build: " <> message)
      end

    changed =
      for {path, content} <- outputs, File.read(Path.join(root, path)) != {:ok, content}, do: path

    cond do
      opts[:check] && changed == [] ->
        Mix.shell().info("moja_ui.registry.build: generated files are current")

      opts[:check] ->
        Mix.shell().error(
          "moja_ui.registry.build --check: these files are out of date " <>
            "(run mix moja_ui.registry.build):\n" <> Enum.map_join(changed, "\n", &("  " <> &1))
        )

        exit({:shutdown, 1})

      true ->
        for path <- changed do
          full = Path.join(root, path)
          File.mkdir_p!(Path.dirname(full))
          File.write!(full, Map.fetch!(outputs, path))
          Mix.shell().info("* wrote " <> path)
        end

        if changed == [], do: Mix.shell().info("moja_ui.registry.build: nothing to change")
    end
  end

  @doc false
  # Builds every output in memory. Returns `{:ok, %{relative_path => binary}}`.
  def build(root) do
    with {:ok, parts} <- read_parts(root),
         :ok <- check_graph(parts),
         {:ok, manifest} <- read_manifest(root),
         {:ok, entries} <- build_entries(root, parts, manifest),
         {:ok, gettext} <- build_gettext(root, entries),
         {:ok, contract} <- build_contract(root) do
      registry = %{"priv/registry/registry.json" => encode_registry(entries)}
      {:ok, registry |> Map.merge(gettext) |> Map.merge(contract)}
    end
  end

  ## Parts

  defp read_parts(root) do
    root
    |> Path.join("priv/registry/components/*.json")
    |> Path.wildcard()
    |> Enum.sort()
    |> reduce_ok(fn path -> read_part(root, path) end)
  end

  defp read_part(root, path) do
    rel = Path.relative_to(path, root)
    file_name = Path.basename(path, ".json")

    with {:ok, body} <- File.read(path),
         {:ok, %{} = part} <- JSON.decode(body),
         :ok <- validate_part(part, file_name) do
      {:ok, part}
    else
      {:ok, _} -> {:error, "#{rel}: not a JSON object"}
      {:error, message} when is_binary(message) -> {:error, "#{rel}: #{message}"}
      {:error, reason} -> {:error, "#{rel}: #{inspect(reason)}"}
    end
  end

  defp validate_part(part, file_name) do
    cond do
      part["name"] != file_name ->
        {:error, "\"name\" must be #{inspect(file_name)}, the file name"}

      part["class"] not in @classes ->
        {:error, "\"class\" must be one of a, b, c"}

      not is_binary(part["description"]) or part["description"] == "" ->
        {:error, "\"description\" must be a non-empty string"}

      Map.get(part, "sdk_strategy") not in @strategies ->
        {:error, "\"sdk_strategy\" must be \"ignore\", \"attrs\" or null"}

      field = Enum.find(@list_fields, &(not string_list?(Map.get(part, &1, [])))) ->
        {:error, "#{inspect(field)} must be a list of strings"}

      not (is_binary(part["since"]) or is_nil(part["since"])) ->
        {:error, "\"since\" must be a string or null"}

      not is_boolean(Map.get(part, "docs_only", false)) ->
        {:error, "\"docs_only\" must be a boolean"}

      not is_boolean(Map.get(part, "block", false)) ->
        {:error, "\"block\" must be a boolean"}

      Map.get(part, "group", "ai") != "ai" ->
        {:error, "\"group\" must be \"ai\", the only group there is"}

      part["block"] == true and part["docs_only"] == true ->
        {:error, "a block has a source, so it cannot be \"docs_only\""}

      true ->
        :ok
    end
  end

  defp string_list?(list), do: is_list(list) and Enum.all?(list, &is_binary/1)

  defp check_graph(parts) do
    case MojaUI.Registry.resolve(parts, Enum.map(parts, & &1["name"])) do
      {:ok, _} ->
        :ok

      {:error, {:unknown, name}} ->
        part = Enum.find(parts, &(name in (&1["depends_on"] || [])))
        {:error, "unknown component #{inspect(name)} in \"depends_on\" of #{part["name"]}"}

      {:error, {:cycle, names}} ->
        {:error, "dependency cycle: " <> Enum.join(names, " -> ")}
    end
  end

  ## Manifest and entries

  defp read_manifest(root) do
    path = Path.join(root, "priv/static/moja_ui/manifest.json")

    if File.exists?(path) do
      case path |> File.read!() |> JSON.decode() do
        {:ok, %{} = manifest} -> {:ok, manifest}
        _ -> {:error, "priv/static/moja_ui/manifest.json: not a JSON object"}
      end
    else
      {:ok, nil}
    end
  end

  defp build_entries(root, parts, manifest) do
    reduce_ok(parts, fn part ->
      name = part["name"]
      file = "components/#{name}.ex"
      rel = "priv/registry/" <> file
      docs_only? = Map.get(part, "docs_only", false)

      source_result = if docs_only?, do: {:ok, ""}, else: read_source(root, rel)

      with {:ok, source} <- source_result,
           {:ok, gz_kb} <- js_size(part, manifest) do
        {:ok,
         %{
           part: part,
           name: name,
           source_path: rel,
           source: source,
           fields: entry_fields(part, source, gz_kb, docs_only?)
         }}
      end
    end)
  end

  defp entry_fields(part, source, gz_kb, docs_only?) do
    name = part["name"]
    file = "components/#{name}.ex"

    head =
      [
        {"name", name},
        {"class", part["class"]}
      ] ++
        if(part["block"] == true, do: [{"block", true}], else: []) ++
        if(part["group"], do: [{"group", part["group"]}], else: []) ++
        if(docs_only?, do: [{"docs_only", true}], else: [])

    head ++
      [
        {"description", part["description"]},
        {"files", if(docs_only?, do: [], else: [file])},
        {"depends_on", list(part, "depends_on")},
        {"js", list(part, "js")},
        {"js_gz_kb", gz_kb},
        {"sdk_strategy", Map.get(part, "sdk_strategy")},
        {"examples", list(part, "examples")},
        {"gettext", source |> msgids("moja_ui") |> Enum.map(&elem(&1, 0))},
        {"since", Map.get(part, "since")},
        {"changed_in", list(part, "changed_in")},
        {"sha256", if(docs_only?, do: nil, else: MojaUI.Registry.hash(source))}
      ]
  end

  defp read_source(root, rel) do
    case File.read(Path.join(root, rel)) do
      {:ok, source} -> {:ok, source}
      {:error, _} -> {:error, "#{rel} is missing (its .json part exists)"}
    end
  end

  defp list(part, key), do: Map.get(part, key) || []

  defp js_size(%{"js" => [_ | _] = widgets} = part, %{} = manifest) do
    sizes = Map.get(manifest, "widgets") || %{}

    widgets
    |> reduce_ok(fn widget ->
      case sizes[widget] do
        %{"gz_kb" => kb} when is_number(kb) ->
          {:ok, kb}

        _ ->
          {:error,
           "widget #{inspect(widget)} of #{part["name"]} is not in " <>
             "priv/static/moja_ui/manifest.json (run cd js && pnpm build)"}
      end
    end)
    |> case do
      {:ok, kbs} -> {:ok, round_kb(Enum.sum(kbs))}
      error -> error
    end
  end

  defp js_size(_part, _manifest), do: {:ok, nil}

  defp round_kb(kb) when is_integer(kb), do: kb
  defp round_kb(kb), do: Float.round(kb, 2)

  defp encode_registry(entries) do
    components =
      entries
      |> Enum.sort_by(& &1.name)
      |> Enum.map(&Jason.OrderedObject.new(&1.fields))

    Jason.encode!(Jason.OrderedObject.new([{"components", components}]), pretty: true) <> "\n"
  end

  ## Gettext

  # Finds `dgettext("<domain>", "msgid"…)` and `dngettext("<domain>", "msgid",
  # "plural"…)` calls. Returns `[{msgid, plural_or_nil}]`, unique, sorted.
  @string ~S{"((?:[^"\\]|\\.)*)"}
  defp msgids(source, domain) do
    d = Regex.escape(domain)
    singular = Regex.compile!(~S{\bdgettext\(\s*"} <> d <> ~S{"\s*,\s*} <> @string)

    plural =
      Regex.compile!(
        ~S{\bdngettext\(\s*"} <> d <> ~S{"\s*,\s*} <> @string <> ~S{\s*,\s*} <> @string
      )

    singles = for [_, id] <- Regex.scan(singular, source), do: {unescape(id), nil}
    plurals = for [_, id, pl] <- Regex.scan(plural, source), do: {unescape(id), unescape(pl)}

    (singles ++ plurals) |> Enum.uniq_by(&elem(&1, 0)) |> Enum.sort()
  end

  defp unescape(string) do
    Regex.replace(~r/\\(.)/s, string, fn _, char ->
      case char do
        "n" -> "\n"
        "t" -> "\t"
        other -> other
      end
    end)
  end

  defp build_gettext(root, entries) do
    parts_dir = Path.join(root, "priv/registry/gettext/parts")

    sources =
      Enum.map(entries, fn entry -> {entry.name, entry.source_path, entry.source} end)

    examples =
      entries
      |> Enum.flat_map(fn entry ->
        root
        |> Path.join("priv/registry/examples/#{entry.name}/*.ex")
        |> Path.wildcard()
        |> Enum.sort()
        |> Enum.map(&{entry.name, Path.relative_to(&1, root), File.read!(&1)})
      end)

    with {:ok, component_parts} <- read_po_parts(root, Path.join(parts_dir, "*.po")),
         {:ok, example_parts} <- read_po_parts(root, Path.join(parts_dir, "examples/*.po")),
         :ok <- check_contexts(sources ++ examples),
         :ok <- check_translated(sources, "moja_ui", component_parts, "parts"),
         :ok <- check_translated(examples, "examples", example_parts, "parts/examples"),
         {:ok, moja_ui} <- merge_by_locale(component_parts),
         {:ok, example_messages} <- merge_by_locale(example_parts) do
      base = "priv/registry/gettext"
      locales = Enum.uniq(@locales ++ Map.keys(moja_ui) ++ Map.keys(example_messages))

      files =
        Enum.flat_map(Enum.sort(locales), fn locale ->
          [
            {"#{base}/#{locale}/LC_MESSAGES/moja_ui.po",
             compose(Map.get(moja_ui, locale, []), locale)},
            {"#{base}/#{locale}/LC_MESSAGES/examples.po",
             compose(Map.get(example_messages, locale, []), locale)}
          ]
        end)

      pot = {"#{base}/moja_ui.pot", compose(template(Map.get(moja_ui, "en", [])), nil)}
      {:ok, Map.new([pot | files])}
    end
  end

  # Returns `{:ok, [%{name, locale, path, messages}]}` for `<name>.<locale>.po`.
  defp read_po_parts(root, pattern) do
    pattern
    |> Path.wildcard()
    |> Enum.sort()
    |> reduce_ok(fn path ->
      rel = Path.relative_to(path, root)

      with [name, locale] <- path |> Path.basename(".po") |> String.split(".", parts: 2),
           {:ok, %Messages{messages: messages}} <- Expo.PO.parse_file(path) do
        {:ok, %{name: name, locale: locale, path: rel, messages: messages}}
      else
        list when is_list(list) -> {:error, "#{rel}: name it <component>.<locale>.po"}
        {:error, reason} -> {:error, "#{rel}: cannot parse (#{inspect(reason)})"}
      end
    end)
  end

  # The installer merges a host's translations by msgid alone, so a context would
  # be lost there. Two meanings take two English texts ("Missed", "Missed call").
  defp check_contexts(sources) do
    case Enum.find(sources, fn {_, _, source} -> source =~ ~r/\bd?p(?:n)?gettext\(/ end) do
      nil -> :ok
      {_, rel, _} -> {:error, "#{rel}: no gettext contexts; give each meaning its own text"}
    end
  end

  defp check_translated(sources, domain, po_parts, parts_rel) do
    Enum.reduce_while(sources, :ok, fn {name, rel, source}, :ok ->
      part = fn locale -> Enum.find(po_parts, &(&1.name == name and &1.locale == locale)) end
      translated = ids(part.("sw"), &translated?/1)
      listed = ids(part.("en"), fn _ -> true end)
      used = source |> msgids(domain) |> Enum.map(&elem(&1, 0))
      file = fn locale -> "priv/registry/gettext/#{parts_rel}/#{name}.#{locale}.po" end

      cond do
        id = Enum.find(used, &(&1 not in translated)) ->
          {:halt,
           {:error,
            "#{rel}: msgid #{inspect(id)} has no Kiswahili translation in " <> file.("sw")}}

        # The template a host starts from is made of the English parts.
        id = Enum.find(used, &(&1 not in listed)) ->
          {:halt, {:error, "#{rel}: msgid #{inspect(id)} is missing from " <> file.("en")}}

        true ->
          {:cont, :ok}
      end
    end)
  end

  defp ids(nil, _keep?), do: MapSet.new()

  defp ids(part, keep?) do
    for message <- part.messages, keep?.(message), into: MapSet.new() do
      message |> Message.key() |> elem(1)
    end
  end

  defp translated?(%Message.Singular{msgstr: msgstr}), do: IO.iodata_to_binary(msgstr) != ""

  defp translated?(%Message.Plural{msgstr: msgstr}),
    do: map_size(msgstr) > 0 and Enum.all?(msgstr, fn {_, s} -> IO.iodata_to_binary(s) != "" end)

  # Merges parts per locale. Returns `{:ok, %{locale => [message]}}`, each list
  # sorted by msgid then msgctxt. The same msgid in two parts must carry the same
  # translation.
  defp merge_by_locale(po_parts) do
    po_parts
    |> Enum.group_by(& &1.locale)
    |> Enum.sort()
    |> reduce_ok(fn {locale, parts} ->
      parts
      |> Enum.flat_map(fn part -> Enum.map(part.messages, &{part.path, clean(&1)}) end)
      |> Enum.reduce({%{}, []}, fn {path, message}, {merged, clashes} ->
        key = Message.key(message)

        case merged do
          %{^key => {_, ^message}} -> {merged, clashes}
          %{^key => {other, _}} -> {merged, [{elem(key, 1), other, path} | clashes]}
          _ -> {Map.put(merged, key, {path, message}), clashes}
        end
      end)
      |> case do
        {merged, []} ->
          sorted =
            merged
            |> Enum.sort_by(fn {{ctxt, id}, _} -> {id, ctxt} end)
            |> Enum.map(fn {_, {_, message}} -> message end)

          {:ok, {locale, sorted}}

        {_, clashes} ->
          {:error, clash_message(Enum.reverse(clashes))}
      end
    end)
    |> case do
      {:ok, pairs} -> {:ok, Map.new(pairs)}
      error -> error
    end
  end

  # Happens after a merge: each branch was right on its own.
  defp clash_message(clashes) do
    Enum.map_join(clashes, "\n", fn {id, one, other} ->
      "msgid #{inspect(id)} is translated differently in #{one} and #{other}"
    end) <>
      "\nUse one translation, or give each meaning its own English text."
  end

  # Keeps only what the generated files carry: context, ids and translations, as
  # flat binaries, so the same message from two parts compares equal.
  defp clean(%Message.Singular{} = m) do
    %Message.Singular{
      msgctxt: flat(m.msgctxt),
      msgid: [flat(m.msgid)],
      msgstr: [flat(m.msgstr)]
    }
  end

  defp clean(%Message.Plural{} = m) do
    %Message.Plural{
      msgctxt: flat(m.msgctxt),
      msgid: [flat(m.msgid)],
      msgid_plural: [flat(m.msgid_plural)],
      msgstr: Map.new(m.msgstr, fn {i, s} -> {i, [flat(s)]} end)
    }
  end

  defp flat(nil), do: nil
  defp flat(value), do: IO.iodata_to_binary(value)

  defp template(messages) do
    Enum.map(messages, fn
      %Message.Singular{} = m -> %{m | msgstr: [""]}
      %Message.Plural{} = m -> %{m | msgstr: %{0 => [""], 1 => [""]}}
    end)
  end

  defp compose(messages, locale) do
    headers =
      [
        "Content-Type: text/plain; charset=UTF-8\n",
        if(locale, do: "Language: #{locale}\n"),
        @plural_forms
      ]
      |> Enum.reject(&is_nil/1)

    comment = [" Generated by mix moja_ui.registry.build from gettext/parts. Do not edit."]

    %Messages{headers: headers, top_comments: [comment], messages: messages}
    |> Expo.PO.compose()
    |> IO.iodata_to_binary()
    |> String.trim_trailing()
    |> Kernel.<>("\n")
  end

  ## Contract

  defp build_contract(root) do
    if File.dir?(Path.join(root, "js")) do
      root
      |> Path.join("js/src/contract/*.json")
      |> Path.wildcard()
      |> Enum.sort()
      |> reduce_ok(fn path ->
        case path |> File.read!() |> Jason.decode(objects: :ordered_objects) do
          {:ok, part} -> {:ok, {Path.basename(path, ".json"), part}}
          {:error, _} -> {:error, "#{Path.relative_to(path, root)}: not valid JSON"}
        end
      end)
      |> case do
        {:ok, widgets} ->
          body =
            Jason.OrderedObject.new([{"widgets", Jason.OrderedObject.new(widgets)}])
            |> Jason.encode!(pretty: true)

          {:ok, %{"js/src/sdk-contract.json" => body <> "\n"}}

        error ->
          error
      end
    else
      {:ok, %{}}
    end
  end

  ## Helpers

  # Maps `fun` over `list`, stopping at the first `{:error, _}`.
  defp reduce_ok(list, fun) do
    list
    |> Enum.reduce_while({:ok, []}, fn item, {:ok, acc} ->
      case fun.(item) do
        {:ok, value} -> {:cont, {:ok, [value | acc]}}
        {:error, _} = error -> {:halt, error}
      end
    end)
    |> case do
      {:ok, acc} -> {:ok, Enum.reverse(acc)}
      error -> error
    end
  end
end
