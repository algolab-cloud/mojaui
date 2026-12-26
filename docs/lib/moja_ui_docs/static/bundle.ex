defmodule MojaUIDocs.Static.Bundle do
  @moduledoc """
  The JavaScript files of the static site: one with what most pages need (LiveView itself), and
  for each set of modules that are alive together on a page one with the rest
  (`MojaUIDocs.Static.Compiler`).

  A set is a list of module names: the live components of a page, or its LiveView.
  """

  alias MojaUIDocs.Static.{Address, Browser, Compiler, Page, Runtime}
  alias Phoenix.LiveView.Channel

  # A function that this part of the sets needs is in the file that they share.
  @shared 0.4

  @doc "The compiler with every module of the app ready."
  def compiler(cache) do
    {:ok, modules} = :application.get_key(:moja_ui_docs, :modules)

    [
      natives: Runtime.natives() ++ translated() ++ Map.keys(Browser.recorded()),
      replace: Browser.replaced(),
      absent: Runtime.absent(),
      dynamic: &Runtime.dynamic?/1,
      cache: cache
    ]
    |> Compiler.new()
    |> Compiler.warm(Enum.filter(modules, &Runtime.own?/1))
  end

  # The functions of the Gettext backends stand for texts, which come beside the code.
  defp translated do
    for backend <- backends(), {f, a} <- [lgettext: 5, lngettext: 7], do: {backend, f, a}
  end

  def backends, do: [MojaUIDocs.Gettext, MojaUI.Host.Gettext]

  @doc """
  The scripts for `sets`: `{shared, %{set => script}}`, or `{:error, messages}` when code of the
  site asks for something that no browser has.
  """
  def build(c, sets) do
    {c, base} =
      Compiler.reach(
        c,
        [{Channel, :handle_info, 2}, {Channel, :handle_call, 3}, {Browser, :request, 2}] ++
          for(name <- [:site, :local, :html, :css], do: {Address, name, 2}),
        [Page],
        Runtime.names()
      )

    # Side by side, each from what LiveView itself has reached.
    reached =
      sets
      |> Task.async_stream(
        fn set ->
          {_, state} = Compiler.more(c, base, [], set)
          {set, Map.take(state, [:seen, :missing, :absent, :from])}
        end,
        timeout: :infinity,
        max_concurrency: workers()
      )
      |> Enum.map(fn {:ok, pair} -> pair end)

    case Enum.flat_map([{[], base} | reached], &faults(c, &1)) |> Enum.uniq() do
      [] -> {:ok, scripts(c, base, reached)}
      faults -> {:error, faults}
    end
  end

  defp scripts(c, base, reached) do
    uses =
      Enum.reduce(reached, %{}, fn {_, state}, uses ->
        state.seen
        |> MapSet.difference(base.seen)
        |> Enum.reduce(uses, fn mfa, uses -> Map.update(uses, mfa, 1, &(&1 + 1)) end)
      end)

    most = max(2, @shared * length(reached))
    shared = for {mfa, n} <- uses, n >= most, into: base.seen, do: mfa

    files =
      reached
      |> Task.async_stream(
        fn {set, state} -> {set, script(c, MapSet.difference(state.seen, shared))} end,
        timeout: :infinity,
        max_concurrency: workers()
      )
      |> Map.new(fn {:ok, pair} -> pair end)

    {script(c, shared), files}
  end

  defp script(c, functions) do
    functions
    |> Enum.group_by(&elem(&1, 0), fn {_, f, a} -> {f, a} end)
    |> Enum.sort()
    |> Enum.map(fn {m, functions} -> Compiler.module_js(c, m, functions) end)
    |> IO.iodata_to_binary()
  end

  defp workers, do: max(2, div(System.schedulers_online(), 2))

  # --- what cannot be -------------------------------------------------------------------

  defp faults(c, {set, state}) do
    missing = for {mfa, from} <- state.missing, do: {mfa, from || mfa}

    left_out =
      for {mfa, from} <- state.absent, from && Runtime.own?(elem(from, 0)), do: {mfa, from}

    by_name =
      for {{f, a}, {m, own, arity}} <- Compiler.unanswered(c, state) do
        "#{where({m, own, arity})}: #{show({m, own, arity})} calls #{f}/#{a} of a module that " <>
          "it has in a variable, and no module of the page has such a function"
      end

    for {mfa, from} <- missing ++ left_out do
      own = own_caller(state, mfa) || from
      called = next(state, mfa, own)

      "#{where(own)}#{line(c, own, called)}: #{show(own)} calls #{show(called)}" <>
        if(called == mfa, do: "", else: ", which needs #{show(mfa)}") <>
        ", and a browser has no such thing" <>
        if(set == [], do: "", else: " (used by #{Enum.map_join(set, ", ", &inspect/1)})")
    end ++ by_name
  end

  # The last function of the site itself on the way to the fault, and what it calls there.
  defp own_caller(state, mfa) do
    state |> Compiler.path(mfa) |> Enum.reverse() |> tl() |> Enum.find(&Runtime.own?(elem(&1, 0)))
  end

  defp next(state, mfa, own) do
    state |> Compiler.path(mfa) |> Enum.drop_while(&(&1 != own)) |> Enum.at(1) || mfa
  end

  defp where({m, _, _}) do
    source = m.module_info(:compile)[:source]
    Path.relative_to(to_string(source), Path.expand("../../../..", __DIR__))
  rescue
    _ -> inspect(m)
  end

  defp line(c, own, called) do
    case Compiler.line(c, own, called) do
      nil -> ""
      n -> ":#{n}"
    end
  end

  defp show({:unsupported, what, _}), do: "“#{what}”"
  defp show({m, f, a}), do: "#{inspect(m)}.#{f}/#{a}"

  # --- translations ---------------------------------------------------------------------

  @doc "Every text of a language that is not its own id: `[{domain, context, id, forms}]`."
  def texts(locale) do
    for backend <- backends(),
        dir = backend.__gettext__(:priv),
        file <- Path.wildcard(Path.join([dir, locale, "LC_MESSAGES", "*.po"])),
        message <- Expo.PO.parse_file!(file).messages,
        forms = forms(message),
        do: {Path.basename(file, ".po"), text(message.msgctxt || ""), text(message.msgid), forms}
  end

  defp forms(%Expo.Message.Singular{obsolete: false, msgid: id, msgstr: one}),
    do: if(text(one) not in ["", text(id)], do: [text(one)])

  defp forms(%Expo.Message.Plural{obsolete: false, msgstr: %{0 => one, 1 => more}} = message) do
    forms = [text(one), text(more)]
    if "" not in forms and forms != [text(message.msgid), text(message.msgid_plural)], do: forms
  end

  defp forms(_), do: nil

  defp text(parts), do: IO.iodata_to_binary(parts)

  @doc "The script with the texts that a script names, in one language."
  def texts_js(script, locale, texts) do
    said =
      ~r/"((?:\\.|[^"\\])*)"/ |> Regex.scan(script, capture: :all_but_first) |> MapSet.new(&hd/1)

    texts
    |> Enum.filter(fn {_, _, id, _} -> MapSet.member?(said, literal(id)) end)
    |> Enum.group_by(&elem(&1, 0), fn {_, context, id, forms} -> [context, id | forms] end)
    |> Enum.sort()
    |> Enum.map(fn {domain, rows} ->
      rows =
        Enum.map_intersperse(
          rows,
          ",",
          &["[", Enum.map_intersperse(&1, ",", fn t -> [?", literal(t), ?"] end), "]"]
        )

      ["MojaRT.texts(\"", locale, "\",\"", domain, "\",[", rows, "]);\n"]
    end)
    |> IO.iodata_to_binary()
  end

  defp literal(text) do
    quoted = MojaUIDocs.Static.Emit.value(text) |> IO.iodata_to_binary()
    binary_part(quoted, 1, byte_size(quoted) - 2)
  end
end
