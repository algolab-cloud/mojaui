defmodule MojaUIDocs.Static.Compiler do
  @moduledoc """
  Turns compiled Elixir modules into JavaScript, for the static export.

  The site's examples are LiveView code. On a server of files nobody runs it, so the
  export runs it in the browser: the same `mount`, `handle_event` and `render`, through
  the same `Phoenix.LiveView.Channel`, answered to LiveView's own client over a socket
  that never leaves the page (`docs/decisions/P1-01-static-site.md`).

  The input is Core Erlang, which the Erlang compiler makes from the debug information of
  a beam file. Only the functions that can be reached from the entries are written. What
  the browser does better, or what is part of the machine and not of a module, is written
  by hand in `assets/static/` (a "native").

  Terms in the browser:

    * a binary is a string with one character for each byte, an integer a number (a BigInt
      when it is large), a float a `Flt`, an atom an `Atom` (`true` and `false` are the
      booleans), a tuple an array, a list a chain of `Cons`, a map an `EMap`;
    * a function is a function.
  """

  alias MojaUIDocs.Static.{Emit, Runtime}

  @type mfargs :: {module(), atom(), arity()}

  # `mods` is every module looked at so far: its functions as JavaScript and its exports,
  # or nil when there is no such module.
  defstruct natives: MapSet.new(),
            replace: %{},
            absent: [],
            dynamic: nil,
            mods: %{},
            cache: nil

  @doc """
  A compiler. `natives` are the functions that the runtime has, as `{m, f, a}`; `replace`
  says which function stands for another; `absent` are modules (or `{m, f, a}`) of the server
  that are left out; `dynamic` says of a module whether a call by name may go to it; `cache`
  is a directory that keeps what was
  written, by the content of each module.
  """
  def new(opts) do
    c = %__MODULE__{
      natives: MapSet.new(opts[:natives] || []),
      replace: Map.new(opts[:replace] || %{}),
      absent: MapSet.new(opts[:absent] || []),
      dynamic: opts[:dynamic] || fn _module -> true end
    }

    if dir = opts[:cache] do
      key =
        {Enum.sort(c.natives), Enum.sort(c.replace), __MODULE__.module_info(:md5),
         Emit.module_info(:md5)}

      dir = Path.join(dir, hash(key))
      File.mkdir_p!(dir)
      %{c | cache: dir}
    else
      c
    end
  end

  defp hash(term),
    do: :crypto.hash(:md5, :erlang.term_to_binary(term)) |> Base.encode16(case: :lower)

  @doc "Compiles modules side by side, so that `reach/3` finds them ready."
  def warm(%__MODULE__{} = c, modules) do
    mods =
      modules
      |> Task.async_stream(&{&1, load(c, &1)},
        ordered: false,
        timeout: :infinity,
        max_concurrency: max(2, div(System.schedulers_online(), 2))
      )
      |> Map.new(fn {:ok, pair} -> pair end)

    %{c | mods: Map.merge(c.mods, mods)}
  end

  @doc """
  Everything reachable from `entries` (`{m, f, a}`).

  A call whose module is only known at run time (`component.render(assigns)`) reaches that
  function in every module whose name is mentioned by reachable code.
  Returns the compiler, which keeps what it has compiled, and the set of functions.
  """
  def reach(%__MODULE__{} = c, entries, modules \\ [], names \\ []),
    do: more(c, start(names), entries, modules)

  @doc "What is reached besides, from a state of `reach/4` or `more/4`."
  def more(%__MODULE__{} = c, state, entries, modules) do
    {c, state} = Enum.reduce(modules, {c, state}, &mention/2)
    {pending, state} = Map.pop(state, :pending, [])
    walk(pending ++ entries, c, state)
  end

  defp start(names) do
    %{
      seen: MapSet.new(),
      names: MapSet.new(names),
      modules: MapSet.new(),
      # The function that is missing, and the one that calls it.
      missing: %{},
      # The same for the functions that were left out on purpose.
      absent: [],
      from: %{},
      looked: MapSet.new()
    }
  end

  defp walk([], c, state), do: {c, state}

  defp walk([mfa | rest], c, state) do
    mfa = Map.get(c.replace, mfa, mfa)
    {m, f, a} = mfa

    cond do
      MapSet.member?(state.seen, mfa) or MapSet.member?(c.natives, mfa) ->
        walk(rest, c, state)

      absent?(c, mfa) ->
        walk(rest, c, %{state | absent: [{mfa, state.from[mfa]} | state.absent]})

      true ->
        {c, mod} = module(c, m)

        case mod && mod.funs[{f, a}] do
          nil ->
            walk(rest, c, %{state | missing: Map.put(state.missing, mfa, state.from[mfa])})

          fun ->
            state = %{state | seen: MapSet.put(state.seen, mfa)}
            {c, state} = Enum.reduce([m | fun.atoms], {c, state}, &mention/2)

            {state, more} =
              Enum.reduce(fun.names, {state, []}, fn {f, a} = name, {state, more} ->
                if MapSet.member?(state.names, name) do
                  {state, more}
                else
                  found = for m <- state.modules, exports?(c, m, name), do: {m, f, a}
                  {%{state | names: MapSet.put(state.names, name)}, found ++ more}
                end
              end)

            {pending, state} = Map.pop(state, :pending, [])
            next = pending ++ more ++ fun.calls ++ named(m, mod, fun)
            from = Enum.reduce(next, state.from, &Map.put_new(&2, &1, mfa))
            walk(next ++ rest, c, %{state | from: from})
        end
    end
  end

  # `module = Gettext; module.dngettext(…)`: a module that the site's own function names and
  # also calls by a variable counts as called, whatever module it is. The name may come from
  # another function of the same module.
  defp named(m, mod, fun) do
    if fun.names != [] and Runtime.own?(m) do
      near = for {^m, f, a} <- fun.calls, near = mod.funs[{f, a}], do: near

      for %{atoms: atoms} <- [fun | near],
          atom <- atoms,
          elixir?(atom),
          {f, a} <- fun.names,
          Code.ensure_loaded?(atom) and function_exported?(atom, f, a),
          do: {atom, f, a}
    else
      []
    end
  end

  @doc """
  The calls through a variable, in the site's own code, that no function answers:
  `[{name, {m, f, a}}]`.
  """
  def unanswered(%__MODULE__{} = c, state) do
    answered = for {_, f, a} <- Enum.concat(state.seen, c.natives), into: MapSet.new(), do: {f, a}

    for {m, f, a} = mfa <- state.seen,
        Runtime.own?(m),
        {_, mod} = module(c, m),
        # A function that asks first whether there is one takes no for an answer.
        {:erlang, :function_exported, 3} not in mod.funs[{f, a}].calls,
        name <- mod.funs[{f, a}].names,
        not MapSet.member?(answered, name),
        do: {name, mfa}
  end

  defp absent?(c, {m, _, _} = mfa),
    do: MapSet.member?(c.absent, m) or MapSet.member?(c.absent, mfa)

  # A module's name in reachable code: a call by name may go to it.
  defp mention(atom, {c, state}) do
    if MapSet.member?(state.looked, atom) do
      {c, state}
    else
      state = %{state | looked: MapSet.put(state.looked, atom)}
      # Erlang's own modules are only called by name in the code itself.
      {c, mod} =
        if elixir?(atom) and not MapSet.member?(c.absent, atom) and c.dynamic.(atom),
          do: module(c, atom),
          else: {c, nil}

      if mod do
        found =
          for {f, a} = name <- MapSet.to_list(state.names),
              MapSet.member?(mod.exports, name),
              do: {atom, f, a}

        state = %{state | modules: MapSet.put(state.modules, atom)}
        {c, Map.update(state, :pending, found, &(found ++ &1))}
      else
        {c, state}
      end
    end
  end

  defp elixir?(atom),
    do:
      match?("Elixir.Hex" <> _, Atom.to_string(atom)) == false and
        match?("Elixir." <> _, Atom.to_string(atom))

  defp exports?(c, m, name) do
    case c.mods do
      %{^m => %{exports: exports}} -> MapSet.member?(exports, name)
      _ -> false
    end
  end

  @doc "The way from an entry to a function, for a message: `[entry, …, mfa]`."
  def path(state, mfa, acc \\ []) do
    case state.from[mfa] do
      nil -> [mfa | acc]
      from -> if from in acc, do: [mfa | acc], else: path(state, from, [mfa | acc])
    end
  end

  @doc "A module as JavaScript: `%{funs: %{{f, a} => fun}, exports: names}`, or nil."
  def module(%__MODULE__{mods: mods} = c, m) do
    case mods do
      %{^m => mod} ->
        {c, mod}

      _ ->
        mod = load(c, m)
        {%{c | mods: Map.put(mods, m, mod)}, mod}
    end
  end

  defp load(c, m) do
    with path when is_list(path) <- beam(m), {:ok, bin} <- File.read(path) do
      file = c.cache && Path.join(c.cache, "#{m}-" <> hash(:erlang.md5(bin)))

      case file && File.read(file) do
        {:ok, saved} ->
          :erlang.binary_to_term(saved)

        _ ->
          mod = compile(c, m, bin)
          if file, do: keep(file, :erlang.term_to_binary(mod, [:compressed]))
          mod
      end
    else
      _ -> nil
    end
  end

  # Whole or not at all: others may be reading it.
  defp keep(file, text) do
    part = "#{file}.#{System.unique_integer([:positive])}"
    File.write!(part, text)
    File.rename!(part, file)
  end

  # Protocols come from where they were consolidated, as in the running app.
  defp beam(m) do
    with {:module, _} <- Code.ensure_loaded(m) do
      consolidated = Path.join(Mix.Project.consolidation_path(), "#{m}.beam")

      if elixir?(m) and File.exists?(consolidated),
        do: String.to_charlist(consolidated),
        else: :code.which(m)
    end
  end

  defp compile(c, m, bin) do
    with {:ok, {_, [debug_info: {:debug_info_v1, backend, data}]}} <-
           :beam_lib.chunks(bin, [:debug_info]),
         {:ok, forms} <- backend.debug_info(:erlang_v1, m, data, []) do
      forms = Enum.reject(forms, &match?({:attribute, _, :compile, _}, &1))

      core =
        case :compile.forms(forms, [:to_core, :binary, :return_errors, :nowarn_function]) do
          {:ok, _m, core} -> core
          {:ok, _m, core, _warnings} -> core
        end

      %{
        exports:
          MapSet.new(:cerl.module_exports(core), &{:cerl.fname_id(&1), :cerl.fname_arity(&1)}),
        funs:
          Map.new(:cerl.module_defs(core), fn {name, fun} ->
            {f, a} = key = {:cerl.fname_id(name), :cerl.fname_arity(name)}
            {key, Emit.function(m, f, a, fun, c.replace, c.natives)}
          end)
      }
    else
      _ -> nil
    end
  end

  @doc "The line of a function's text on which it first calls another, or nil."
  def line(%__MODULE__{} = c, {m, f, a}, called) do
    {_, mod} = module(c, m)
    mod && mod.funs[{f, a}] && mod.funs[{f, a}].lines[called]
  end

  @doc """
  The JavaScript of one module: the given functions of it (`{f, a}`), as a script that
  hands them to the runtime (`$.def`). The functions of the module that these call and that
  are not among them stand in a file that is loaded before.
  """
  def module_js(%__MODULE__{} = c, m, functions) do
    {_, mod} = module(c, m)
    here = MapSet.new(functions)

    outside =
      for name <- Enum.sort(functions),
          {^m, f, a} = mfa <- mod.funs[name].calls,
          not MapSet.member?(here, {f, a}),
          not MapSet.member?(c.natives, mfa),
          not is_map_key(c.replace, mfa),
          uniq: true,
          do: {f, a}

    Emit.module(m, for(name <- Enum.sort(functions), do: {name, mod.funs[name]}), outside)
  end
end
