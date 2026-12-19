defmodule MojaUI.Installer.PoMerge do
  @moduledoc """
  Merges a component's `moja_ui` messages into the host's Gettext files.

  For the msgids a component uses (its registry entry's `gettext` list):

    * `priv/gettext/moja_ui.pot` gets each missing msgid, with an empty `msgstr`
    * every host locale (each directory under `priv/gettext/`) gets
      `<locale>/LC_MESSAGES/moja_ui.po` with each missing msgid: the library's
      translation for the locales the library ships (`en`, `sw`), an empty
      `msgstr` for the others, for the host to fill

  A message the host file already has is never changed, translated or not. A
  file that would gain nothing is not rewritten.

  Uses `Expo`, which comes with `gettext`. A host without Gettext
  (`"gettext": false` in `moja_ui.json`) has no `.po` files to merge.
  """

  # Expo is optional (it comes with :gettext), so its structs are built with
  # `struct/2` and matched on `__struct__`: a struct literal would not compile
  # in a host without it.
  @compile {:no_warn_undefined, [Expo.PO, Expo.Message, Expo.Messages]}
  @singular Expo.Message.Singular
  @plural Expo.Message.Plural

  @host_dir "priv/gettext"
  @domain "moja_ui"
  @plural_forms "Plural-Forms: nplurals=2; plural=(n != 1);\n"

  @doc """
  Plans the writes that add `msgids` to the host in `root`, reading the
  library's files from `library_dir` (`priv/registry/gettext` of the package).

  Returns a `MojaUI.Installer.Writer` plan.
  """
  @spec plan(Path.t(), Path.t(), [String.t()]) :: [{Path.t(), String.t()}]
  def plan(_root, _library_dir, []), do: []

  def plan(root, library_dir, msgids) do
    unless Code.ensure_loaded?(Expo.PO) do
      Mix.raise("moja_ui: merging translations needs the :gettext dependency (it brings :expo)")
    end

    template =
      library_dir
      |> Path.join("#{@domain}.pot")
      |> parse()
      |> pick(msgids)
      |> Enum.map(&blank/1)

    pot = merge_file(root, Path.join(@host_dir, "#{@domain}.pot"), template, nil)

    locales =
      root
      |> Path.join(@host_dir <> "/*")
      |> Path.wildcard()
      |> Enum.filter(&File.dir?/1)
      |> Enum.map(&Path.basename/1)
      |> Enum.sort()

    po =
      Enum.map(locales, fn locale ->
        library = library_dir |> Path.join("#{locale}/LC_MESSAGES/#{@domain}.po") |> parse()
        translated = Map.new(library, &{Expo.Message.key(&1), &1})

        messages =
          Enum.map(template, fn message ->
            Map.get(translated, Expo.Message.key(message), message)
          end)

        rel = Path.join(@host_dir, "#{locale}/LC_MESSAGES/#{@domain}.po")
        merge_file(root, rel, messages, locale)
      end)

    Enum.reject([pot | po], &is_nil/1)
  end

  @doc """
  The locales the library translates at least one of `msgids` into (a non-empty
  `msgstr` in `<library_dir>/<locale>/LC_MESSAGES/moja_ui.po`) for which the host
  in `root` has no `priv/gettext/<locale>` folder, sorted. `plan/3` merges only
  into the host's own locale folders, so these locales get nothing.
  """
  @spec missing_locales(Path.t(), Path.t(), [String.t()]) :: [String.t()]
  def missing_locales(_root, _library_dir, []), do: []

  def missing_locales(root, library_dir, msgids) do
    if Code.ensure_loaded?(Expo.PO) do
      wanted = MapSet.new(msgids)

      library_dir
      |> Path.join("*/LC_MESSAGES/#{@domain}.po")
      |> Path.wildcard()
      |> Enum.map(fn path ->
        {path |> Path.dirname() |> Path.dirname() |> Path.basename(), path}
      end)
      |> Enum.reject(fn {locale, _} -> File.dir?(Path.join([root, @host_dir, locale])) end)
      |> Enum.filter(fn {_, path} -> path |> parse() |> Enum.any?(&translated?(&1, wanted)) end)
      |> Enum.map(&elem(&1, 0))
      |> Enum.sort()
    else
      []
    end
  end

  defp translated?(message, wanted) do
    MapSet.member?(wanted, IO.iodata_to_binary(message.msgid)) and
      case message.msgstr do
        %{} = forms -> Enum.any?(forms, fn {_, s} -> IO.iodata_to_binary(s) != "" end)
        s -> IO.iodata_to_binary(s) != ""
      end
  end

  # Adds the messages the host file lacks. Returns `{rel, content}`, or `nil`
  # when nothing would be added.
  defp merge_file(root, rel, messages, locale) do
    path = Path.join(root, rel)

    existing =
      if File.exists?(path) do
        case Expo.PO.parse_file(path) do
          {:ok, parsed} -> parsed
          {:error, reason} -> Mix.raise("moja_ui: cannot parse #{rel}: #{inspect(reason)}")
        end
      end

    have = MapSet.new((existing && existing.messages) || [], &Expo.Message.key/1)
    missing = Enum.reject(messages, &MapSet.member?(have, Expo.Message.key(&1)))

    cond do
      missing == [] ->
        nil

      existing ->
        {rel, compose(%{existing | messages: existing.messages ++ missing})}

      true ->
        headers =
          ["Content-Type: text/plain; charset=UTF-8\n"] ++
            if(locale, do: ["Language: #{locale}\n"], else: []) ++ [@plural_forms]

        {rel, compose(struct(Expo.Messages, headers: headers, messages: missing))}
    end
  end

  defp parse(path) do
    if File.exists?(path) do
      case Expo.PO.parse_file(path) do
        {:ok, %{messages: messages}} -> messages
        {:error, reason} -> Mix.raise("moja_ui: cannot parse #{path}: #{inspect(reason)}")
      end
    else
      []
    end
  end

  # The library's messages for `msgids`, in msgid order. A msgid the library
  # file lacks becomes a plain singular message.
  defp pick(messages, msgids) do
    index = Map.new(messages, &{IO.iodata_to_binary(&1.msgid), &1})

    msgids
    |> Enum.uniq()
    |> Enum.sort()
    |> Enum.map(fn id ->
      Map.get_lazy(index, id, fn -> struct(@singular, msgid: [id], msgstr: [""]) end)
    end)
  end

  defp blank(%{__struct__: @singular} = m), do: %{m | msgstr: [""], comments: []}
  defp blank(%{__struct__: @plural} = m), do: %{m | msgstr: %{0 => [""], 1 => [""]}, comments: []}

  defp compose(messages) do
    messages
    |> Expo.PO.compose()
    |> IO.iodata_to_binary()
    |> String.trim_trailing()
    |> Kernel.<>("\n")
  end
end
