defmodule MojaUIDocs.Static.Emit do
  @moduledoc """
  Writes one Core Erlang function as JavaScript (`MojaUIDocs.Static.Compiler`).

  An expression is written for a target: returned (`:return`), put in variables
  (`{:vars, names}`) or only done. What JavaScript cannot say in an expression becomes
  statements before it.

  Constants and names of functions are written as marks (`\\x01…\\x02`) that `module/2`
  replaces, so that a function is written once and may stand in any file.
  """

  # Calls that answer true or false.
  @tests ~w(is_atom is_binary is_bitstring is_boolean is_float is_function is_integer is_list
           is_map is_number is_pid is_port is_reference is_tuple =:= =/= == /= < > =< >= and or
           not is_map_key)a
  # Those of them that fail when they are not given a truth value, or a map. The others never
  # do, so a guard made of them needs no `try`.
  @choosy ~w(and or not)a

  # What LiveView asks before each part of a template. They answer true or false too.
  @changed [
    {Phoenix.LiveView.Engine, :changed_assign?, 2},
    {Phoenix.LiveView.Engine, :nested_changed_assign?, 4}
  ]

  # A path in the code (`__ENV__.file`) says where the site was built. It starts here instead.
  @root Path.expand("../../../..", __DIR__) <> "/"

  # Modules that ask a function where it was written (`Function.info/2`).
  @named [TwMerge.Config]

  @doc """
  The function's text and what it reaches: calls (and the first line of each), names called on
  an unknown module, atoms.
  """
  def function(m, f, a, core, replace, natives) do
    Process.put(:emit, %{
      n: 0,
      m: m,
      calls: MapSet.new(),
      names: MapSet.new(),
      atoms: MapSet.new(),
      lines: %{},
      line: nil,
      tests: MapSet.new(),
      replace: replace,
      natives: natives
    })

    js = fun_text(core, name({f, a}), {f, a}, %{})
    st = Process.delete(:emit)

    %{
      js: IO.iodata_to_binary(js),
      calls: MapSet.to_list(st.calls),
      names: MapSet.to_list(st.names),
      atoms: MapSet.to_list(st.atoms),
      lines: st.lines
    }
  end

  @doc """
  The script of a module, from its functions. `outside` are functions of the same module that
  another file has, which was loaded before.
  """
  def module(m, funs, outside \\ []) do
    text = Enum.map(funs, fn {_, fun} -> fun.js end) |> IO.iodata_to_binary()

    marks = Regex.scan(~r/\x01([^\x02]*)\x02/, text) |> Enum.map(&Enum.at(&1, 1)) |> Enum.uniq()

    names = marks |> Enum.with_index() |> Map.new(fn {mark, i} -> {mark, "$" <> base(i)} end)

    decls =
      Enum.map(marks, fn mark -> ["const ", names[mark], "=", mark, ";\n"] end)

    text = Regex.replace(~r/\x01([^\x02]*)\x02/, text, fn _, mark -> names[mark] end)

    exports =
      Enum.map_intersperse(funs, ",", fn {{f, a}, _} ->
        [string("#{f}/#{a}"), ":", name({f, a})]
      end)

    ["(($)=>{const ", runtime(), "=$;\n", decls, others(m, outside), text]
    |> Kernel.++(["$.def(", string(Atom.to_string(m)), ",{", exports, "});\n})(MojaRT);\n"])
    |> IO.iodata_to_binary()
  end

  defp others(_m, []), do: []

  defp others(m, names) do
    list =
      Enum.map_intersperse(names, ",", fn {f, a} -> [string("#{f}/#{a}"), ":", name({f, a})] end)

    ["const {", list, "}=M(", string(Atom.to_string(m)), ");\n"]
  end

  defp runtime do
    "{A,M,Cons,NIL,Flt,EMap,eq,eqn,cmp,add,sub,mul,neg,fail,err,raise,guard,mget,mput,mnew,mupd," <>
      "utf8,bin,bits,bsize,u8at,tail,isInt,isNum,isMap,isAtom,isPid,isRef,isBin,not,big,ext,call," <>
      "L,T,S,re,bool,elem,hd,tl}"
  end

  defp base(i), do: i |> Integer.to_string(36) |> String.downcase()

  # --- the state of one function ---------------------------------------------------------

  # No word of JavaScript starts with an underscore.
  defp fresh do
    st = Process.get(:emit)
    Process.put(:emit, %{st | n: st.n + 1})
    "_" <> base(st.n)
  end

  defp note(kind, value) do
    st = Process.get(:emit)
    st = if kind == :calls, do: %{st | lines: Map.put_new(st.lines, value, st.line)}, else: st
    Process.put(:emit, Map.update!(st, kind, &MapSet.put(&1, value)))
  end

  defp here, do: Process.get(:emit).m

  defp mark(text), do: ["\x01", text, "\x02"]

  @doc false
  def name({f, a}) do
    safe = f |> to_string() |> String.replace(~r/[^A-Za-z0-9_]/u, fn <<c::utf8>> -> "$#{c}" end)
    "f_#{safe}_#{a}"
  end

  # --- functions -------------------------------------------------------------------------

  # `self` is the name by which the function calls itself: such a call at the end is a loop.
  defp fun_text(core, js_name, self, env) do
    {params, body, env} = params(core, env)
    env = Map.put(env, :self, {self, js_name, length(params)})

    if loops?(body, self) do
      outer = Enum.map(params, &(&1 <> "_"))
      env = Map.put(env, :loop, {self, outer})
      copy = Enum.zip_with(params, outer, fn p, o -> [p, "=", o] end) |> Enum.intersperse(",")

      [
        ["function ", js_name, "(", Enum.intersperse(outer, ","), "){for(;;){"],
        if(params == [], do: [], else: ["const ", copy, ";"]),
        gen(body, :return, env),
        "}}\n"
      ]
    else
      env = Map.delete(env, :loop)

      [
        "function ",
        js_name,
        "(",
        Enum.intersperse(params, ","),
        "){",
        gen(body, :return, env),
        "}\n"
      ]
    end
  end

  defp params(core, env) do
    vars = :cerl.fun_vars(core)
    names = Enum.map(vars, fn _ -> fresh() end)
    env = Enum.zip(vars, names) |> Enum.reduce(env, fn {v, n}, env -> bind(env, v, n) end)
    {names, :cerl.fun_body(core), env}
  end

  defp bind(env, var, js) do
    known(var, false)
    Map.put(env, :cerl.var_name(var), js)
  end

  # Notes whether a variable is known to be true or false (`test?/1`).
  defp known(var, yes?) do
    st = Process.get(:emit)
    change = if yes?, do: &MapSet.put/2, else: &MapSet.delete/2
    Process.put(:emit, %{st | tests: change.(st.tests, :cerl.var_name(var))})
  end

  # The answer of `ask`, asked while the variable of a `let` is known as a test, if it is one.
  defp with_let(core, ask) do
    before = Process.get(:emit).tests

    case :cerl.let_vars(core) do
      [var] -> known(var, test?(:cerl.let_arg(core)))
      vars -> Enum.each(vars, &known(&1, false))
    end

    answer = ask.(:cerl.let_body(core))
    Process.put(:emit, %{Process.get(:emit) | tests: before})
    answer
  end

  # Whether a call to `self` stands at the end of the body.
  defp loops?(core, self) do
    case :cerl.type(core) do
      :apply -> callee(core) == self
      :let -> loops?(:cerl.let_body(core), self)
      :seq -> loops?(:cerl.seq_body(core), self)
      :case -> Enum.any?(:cerl.case_clauses(core), &loops?(:cerl.clause_body(&1), self))
      :letrec -> loops?(:cerl.letrec_body(core), self)
      _ -> false
    end
  end

  defp callee(core) do
    op = :cerl.apply_op(core)

    if :cerl.type(op) == :var do
      case :cerl.var_name(op) do
        {f, a} -> {f, a}
        _ -> nil
      end
    end
  end

  # --- statements -----------------------------------------------------------------------

  defp gen(core, target, env) do
    core = simpler(core)

    case :cerl.type(core) do
      :let ->
        vars = :cerl.let_vars(core)
        arg = :cerl.let_arg(core)

        case {vars, simple?(arg)} do
          {[var], true} ->
            {pre, inner} = keep(var, arg, :cerl.let_body(core), env)
            [pre, gen(:cerl.let_body(core), target, inner)]

          _ ->
            names = Enum.map(vars, fn _ -> fresh() end)
            inner = Enum.zip(vars, names) |> Enum.reduce(env, fn {v, n}, e -> bind(e, v, n) end)

            [
              if(names == [], do: [], else: ["let ", Enum.intersperse(names, ","), ";"]),
              gen(arg, {:vars, names}, env),
              gen(:cerl.let_body(core), target, inner)
            ]
        end

      :seq ->
        [gen(:cerl.seq_arg(core), :none, env), gen(:cerl.seq_body(core), target, env)]

      :values ->
        {pre, list} = exs(:cerl.values_es(core), env)

        case target do
          :return -> [pre, "return [", Enum.intersperse(list, ","), "];"]
          {:vars, names} -> [pre, Enum.zip_with(names, list, fn n, js -> [n, "=", js, ";"] end)]
          :none -> [pre, Enum.map(list, &[&1, ";"])]
        end

      :case ->
        gen_case(core, target, env)

      :letrec ->
        gen_letrec(core, target, env)

      :try ->
        gen_try(core, target, env)

      :catch ->
        body = :cerl.catch_body(core)
        v = fresh()

        [
          ["let ", v, ";try{", gen(body, {:vars, [v]}, no_loop(env)), "}catch(e){", v],
          "=err.caught(e)}",
          put(v, target)
        ]

      :apply ->
        with :return <- target,
             {self, outer} <- env[:loop],
             ^self <- callee(core) do
          {pre, args} = exs(:cerl.apply_args(core), env)

          [
            pre,
            if(args == [], do: [], else: assign_all(outer, args)),
            "continue;"
          ]
        else
          _ -> plain(core, target, env)
        end

      :primop ->
        case :cerl.atom_val(:cerl.primop_name(core)) do
          :match_fail ->
            {pre, [arg]} = exs(:cerl.primop_args(core), env)
            [pre, "throw fail(", arg, ");"]

          name when name in [:raise, :raw_raise] ->
            {pre, args} = exs(:cerl.primop_args(core), env)
            [pre, "throw raise(", Enum.intersperse(args, ","), ");"]

          _ ->
            plain(core, target, env)
        end

      _ ->
        plain(core, target, env)
    end
  end

  # The variable of a `let`: a name for its value, or the value itself where that is as good.
  defp keep(var, arg, body, env) do
    test? = test?(arg)
    {pre, js} = ex(arg, env)

    {pre, js} =
      if atomic?(js) or (pre == [] and test? and safe?(arg) and uses(body, var) <= 1) do
        {pre, js}
      else
        name = fresh()
        {[pre, "const ", name, "=", js, ";"], name}
      end

    env = bind(env, var, js)
    known(var, test?)
    {pre, env}
  end

  defp uses(core, var) do
    :cerl_trees.fold(fn node, n -> if same?(node, var), do: n + 1, else: n end, 0, core)
  end

  # The new values are all made before the first is put in its place.
  defp assign_all([one], [arg]), do: [one, "=", arg, ";"]

  defp assign_all(outer, args) do
    names = Enum.map(args, fn _ -> fresh() end)

    [
      "const ",
      Enum.zip_with(names, args, fn n, a -> [n, "=", a] end) |> Enum.intersperse(","),
      ";",
      Enum.zip_with(outer, names, fn o, n -> [o, "=", n, ";"] end)
    ]
  end

  defp plain(core, target, env) do
    {pre, js} = ex(core, env)
    [pre, put(js, target)]
  end

  defp put(js, :return), do: ["return ", js, ";"]
  defp put(js, {:vars, [name]}), do: [name, "=", js, ";"]
  defp put(js, {:vars, names}), do: ["[", Enum.intersperse(names, ","), "]=", js, ";"]
  defp put(js, :none), do: if(atomic?(js), do: [], else: [js, ";"])

  defp no_loop(env), do: Map.delete(env, :loop)

  defp gen_letrec(core, target, env) do
    defs = :cerl.letrec_defs(core)

    {env, named} =
      Enum.reduce(defs, {env, []}, fn {name, fun}, {env, named} ->
        js = fresh()
        {bind(env, name, js), [{:cerl.var_name(name), js, fun} | named]}
      end)

    [
      Enum.map(Enum.reverse(named), fn {self, js, fun} ->
        [fun_text(fun, js, self, no_loop(env))]
      end),
      gen(:cerl.letrec_body(core), target, env)
    ]
  end

  defp gen_try(core, target, env) do
    vars = :cerl.try_vars(core)
    names = Enum.map(vars, fn _ -> fresh() end)
    evars = :cerl.try_evars(core)
    enames = Enum.map(evars, fn _ -> fresh() end)
    done = fresh()
    inner = Enum.zip(vars, names) |> Enum.reduce(env, fn {v, n}, e -> bind(e, v, n) end)
    handler = Enum.zip(evars, enames) |> Enum.reduce(env, fn {v, n}, e -> bind(e, v, n) end)

    [
      if(names == [], do: [], else: ["let ", Enum.intersperse(names, ","), ";"]),
      [done, ":{try{", gen(:cerl.try_arg(core), {:vars, names}, no_loop(env)), "}"],
      ["catch(e){const [", Enum.intersperse(enames, ","), "]=err.parts(e);"],
      [gen(:cerl.try_handler(core), target, handler), "break ", done, ";}"],
      [gen(:cerl.try_body(core), target, inner), "}"]
    ]
  end

  defp gen_case(core, target, env) do
    cond do
      match?({_, _}, field(core)) ->
        plain(core, target, env)

      parts = choice(core) ->
        {arg, yes, no} = parts
        {pre, test} = ex(arg, env)
        test = if test?(arg), do: test, else: [test, "===true"]
        [pre, "if(", test, "){", gen(yes, target, env), "}else{", gen(no, target, env), "}"]

      true ->
        gen_clauses(core, target, env)
    end
  end

  # `map.field`: the value in the map, or what Elixir does when there is none.
  defp field(core) do
    with :case <- :cerl.type(core),
         [found, other] <- :cerl.case_clauses(core),
         [pat] <- :cerl.clause_pats(found),
         :map <- :cerl.type(pat),
         [pair] <- :cerl.map_es(pat),
         true <- plain_guard?(found) and plain_guard?(other),
         value = :cerl.map_pair_val(pair),
         :var <- :cerl.type(value),
         true <- same?(:cerl.clause_body(found), value),
         inner = :cerl.clause_body(other),
         :case <- :cerl.type(inner),
         call = :cerl.case_arg(inner),
         :call <- :cerl.type(call),
         true <- literal?(:cerl.call_module(call), :elixir_erl_pass),
         true <- literal?(:cerl.call_name(call), :no_parens_remote) do
      {:cerl.case_arg(core), :cerl.map_pair_key(pair)}
    else
      _ -> nil
    end
  end

  defp gen_clauses(core, target, env) do
    arg = :cerl.case_arg(core)
    clauses = :cerl.case_clauses(core)

    {pre, subjects} =
      if :cerl.type(arg) == :values do
        exs(:cerl.values_es(arg), env)
      else
        arity = :cerl.clause_arity(hd(clauses))

        if arity == 1 do
          {pre, js} = ex(arg, env)
          {pre, [js]}
        else
          names = Enum.map(List.duplicate(0, arity), fn _ -> fresh() end)
          {["let ", Enum.intersperse(names, ","), ";", gen(arg, {:vars, names}, env)], names}
        end
      end

    {keep, subjects} =
      Enum.map_reduce(subjects, [], fn js, acc ->
        if atomic?(js) do
          {[], [js | acc]}
        else
          name = fresh()
          {["const ", name, "=", js, ";"], [name | acc]}
        end
      end)

    subjects = Enum.reverse(subjects)
    out = fresh()
    {body, open?} = clauses(clauses, subjects, target, env, out)

    [
      pre,
      keep,
      [out, ":{", body],
      if(open?, do: ["throw fail(", mark(~S|A("case_clause")|), ");"], else: []),
      "}"
    ]
  end

  # The clauses one after the other. The second value says whether the last may not match.
  defp clauses(clauses, subjects, target, env, out) do
    Enum.reduce_while(clauses, {[], true}, fn clause, {acc, _} ->
      no = fresh()

      {tests, env2} =
        Enum.zip(:cerl.clause_pats(clause), subjects)
        |> Enum.reduce({[], env}, fn {pat, js}, {tests, env} ->
          {more, env} = pat(pat, js, no, env)
          {[tests, more], env}
        end)

      guard = :cerl.clause_guard(clause)
      true? = :cerl.is_literal(guard) and :cerl.concrete(guard) == true
      guard = if true?, do: [], else: guard(guard, no, env2)
      body = gen(:cerl.clause_body(clause), target, env2)
      certain? = true? and not mentions?(tests, no)
      leave = if target == :return, do: [], else: ["break ", out, ";"]
      text = [acc, if(certain?, do: "{", else: [no, ":{"]), tests, guard, body, leave, "}"]
      if certain?, do: {:halt, {text, false}}, else: {:cont, {text, true}}
    end)
  end

  defp mentions?(tests, no), do: IO.iodata_to_binary(tests) =~ "break " <> no <> ";"

  # A guard fails when a test in it does. One that cannot fail is the test itself.
  defp simpler(core) do
    with :try <- :cerl.type(core),
         [var] <- :cerl.try_vars(core),
         arg = :cerl.try_arg(core),
         true <- safe?(arg),
         body = :cerl.try_body(core),
         true <- same?(body, var) or truth?(body, var) do
      arg
    else
      _ -> core
    end
  end

  defp same?(core, var),
    do: :cerl.type(core) == :var and :cerl.var_name(core) == :cerl.var_name(var)

  # `V =:= true` of a test is the test.
  defp truth?(core, var) do
    :cerl.type(core) == :call and :cerl.is_literal(:cerl.call_name(core)) and
      :cerl.concrete(:cerl.call_name(core)) == :"=:=" and
      match?([_, _], :cerl.call_args(core)) and same?(hd(:cerl.call_args(core)), var) and
      literal?(List.last(:cerl.call_args(core)), true)
  end

  # `a and b`, `a or b`, `if`: a case of true, false and (never) something else.
  defp choice(core) do
    with :case <- :cerl.type(core),
         [one, two | rest] <- :cerl.case_clauses(core),
         [p, q] <- :cerl.clause_pats(one) ++ :cerl.clause_pats(two),
         true <- plain_guard?(one) and plain_guard?(two),
         {yes, no} <- sides(p, q, one, two),
         true <- rest == [] or (length(rest) == 1 and test?(:cerl.case_arg(core))),
         # Without a third clause, something else than true and false is an error to be told.
         true <- rest != [] or literal?(p, true) or test?(:cerl.case_arg(core)) do
      {:cerl.case_arg(core), :cerl.clause_body(yes), :cerl.clause_body(no)}
    else
      _ -> nil
    end
  end

  defp sides(p, q, one, two) do
    cond do
      literal?(p, true) and literal?(q, false) -> {one, two}
      literal?(p, false) and literal?(q, true) -> {two, one}
      true -> nil
    end
  end

  defp plain_guard?(clause), do: literal?(:cerl.clause_guard(clause), true)

  # Whether an expression can only be true or false.
  defp test?(core) do
    core = simpler(core)

    case :cerl.type(core) do
      :literal ->
        is_boolean(:cerl.concrete(core))

      :var ->
        MapSet.member?(Process.get(:emit).tests, :cerl.var_name(core))

      :call ->
        {m, f} = {:cerl.call_module(core), :cerl.call_name(core)}

        :cerl.is_literal(m) and :cerl.is_literal(f) and
          ((:cerl.concrete(m) == :erlang and :cerl.concrete(f) in @tests) or
             {:cerl.concrete(m), :cerl.concrete(f), length(:cerl.call_args(core))} in @changed)

      :let ->
        with_let(core, &test?/1)

      :case ->
        case choice(core) do
          {_, yes, no} -> test?(yes) and test?(no)
          _ -> false
        end

      _ ->
        false
    end
  end

  defp guard(core, no, env) do
    core = simpler(core)

    if safe?(core) do
      {pre, js} = ex(core, env)
      [pre, "if(", unless_true(js, test?(core)), ")break ", no, ";"]
    else
      ["if(guard(()=>{", gen(core, :return, no_loop(env)), "})!==true)break ", no, ";"]
    end
  end

  defp safe?(core) do
    core = simpler(core)

    case :cerl.type(core) do
      :let ->
        safe?(:cerl.let_arg(core)) and with_let(core, &safe?/1)

      :case ->
        case choice(core) do
          {a, b, c} -> safe?(a) and safe?(b) and safe?(c)
          _ -> false
        end

      type when type in [:literal, :var] ->
        true

      :call ->
        m = :cerl.call_module(core)
        f = :cerl.call_name(core)

        :cerl.is_literal(m) and :cerl.concrete(m) == :erlang and :cerl.is_literal(f) and
          :cerl.concrete(f) in (@tests -- [:is_map_key]) and
          Enum.all?(
            :cerl.call_args(core),
            &(safe?(&1) and (:cerl.concrete(f) not in @choosy or test?(&1)))
          )

      type when type in [:tuple, :cons] ->
        Enum.all?(:lists.concat(:cerl.subtrees(core)), &safe?/1)

      _ ->
        false
    end
  end

  defp unless_true(js, true), do: ["!", js]
  defp unless_true(js, false), do: [js, "!==true"]

  # --- patterns -------------------------------------------------------------------------

  # Statements that leave the clause (`break no`) when `js` does not match, and the names.
  defp pat(core, js, no, env) do
    case :cerl.type(core) do
      :var ->
        {[], bind(env, core, js)}

      :alias ->
        pat(:cerl.alias_pat(core), js, no, bind(env, :cerl.alias_var(core), js))

      :literal ->
        {["if(", differs(js, :cerl.concrete(core)), ")break ", no, ";"], env}

      :cons ->
        {h, t} = {fresh(), fresh()}
        {hs, env} = part(:cerl.cons_hd(core), h, [js, ".h"], no, env)
        {ts, env} = part(:cerl.cons_tl(core), t, [js, ".t"], no, env)
        {[["if(!(", js, " instanceof Cons))break ", no, ";"], hs, ts], env}

      :tuple ->
        es = :cerl.tuple_es(core)
        test = ["if(!Array.isArray(", js, ")||", js, ".length!==", "#{length(es)}", ")break ", no]

        {parts, env} =
          es
          |> Enum.with_index()
          |> Enum.map_reduce(env, fn {e, i}, env ->
            part(e, fresh(), [js, "[", "#{i}", "]"], no, env)
          end)

        {[test, ";", parts], env}

      :map ->
        {parts, env} =
          Enum.map_reduce(:cerl.map_es(core), env, fn pair, env ->
            {pre, key} = ex(:cerl.map_pair_key(pair), env)
            v = fresh()

            {more, env} = pat(:cerl.map_pair_val(pair), v, no, env)

            {[
               pre,
               ["const ", v, "=mget(", js, ",", key, ");if(", v, "===undefined)break ", no, ";"],
               more
             ], env}
          end)

        {[["if(!(", js, " instanceof EMap))break ", no, ";"], parts], env}

      :binary ->
        binary_pat(:cerl.binary_segments(core), js, no, env)
    end
  end

  # A part of a pattern: nothing is read for `_`, which the compiler writes as an unused name.
  defp part(core, name, read, no, env) do
    {more, env} = pat(core, name, no, env)
    {["const ", name, "=", read, ";", more], env}
  end

  defp differs(js, []), do: [js, "!==NIL"]

  defp differs(js, value)
       when is_atom(value) or is_binary(value) or
              (is_integer(value) and abs(value) < 1_000_000_000),
       do: [js, "!==", literal(value)]

  defp differs(js, value), do: ["!eq(", js, ",", literal(value), ")"]

  # The place in the bytes is a number while it is known, and a variable (in bits) after a
  # part that has no fixed length.
  defp binary_pat(segments, js, no, env) do
    p = fresh()

    # Bits that are no whole number of bytes need a look inside (`Bits`), bytes do not.
    {head, js, all} =
      if Enum.any?(segments, &loose?/1) do
        [open, inner, size] = [fresh(), fresh(), fresh()]

        {[
           ["const ", open, "=bits.of(", js, ");if(!", open, ")break ", no, ";"],
           ["const ", inner, "=", open, ".s,", size, "=", open, ".size;let ", p, "=0;"]
         ], inner, size}
      else
        {["if(typeof ", js, "!==\"string\")break ", no, ";let ", p, "=0;"], js,
         IO.iodata_to_binary([js, ".length*8"])}
      end

    {parts, {env, ended?}} =
      Enum.map_reduce(segments, {env, false}, fn seg, {env, _} ->
        val = :cerl.bitstr_val(seg)
        type = :cerl.concrete(:cerl.bitstr_type(seg))
        flags = :cerl.concrete(:cerl.bitstr_flags(seg))
        unit = concrete(:cerl.bitstr_unit(seg))
        size = :cerl.bitstr_size(seg)
        v = fresh()

        {read, ended?} =
          cond do
            type in [:utf8, :utf16, :utf32] ->
              if type != :utf8, do: note(:calls, {:unsupported, :"pattern of #{type}", 0})
              pair = fresh()

              {[
                 ["const ", pair, "=utf8.at(", js, ",", p, ">>3);if(!", pair, ")break ", no, ";"],
                 ["const ", v, "=", pair, "[0];", p, "+=", pair, "[1]*8;"]
               ], false}

            type == :binary and literal?(size, :all) ->
              rest = [all, "-", p]

              odd =
                if unit == 1, do: [], else: ["if((", rest, ")%", "#{unit}", ")break ", no, ";"]

              {[odd, "const ", v, "=tail(", js, ",", p, ",", all, ");", p, "=", all, ";"], true}

            type == :integer and literal?(size, 8) and unit == 1 and flags == [:unsigned, :big] ->
              {[
                 ["if(", p, "+8>", all, ")break ", no, ";"],
                 ["const ", v, "=u8at(", js, ",", p, ");", p, "+=8;"]
               ], false}

            true ->
              {pre, n} = ex(size, env)
              bits = fresh()

              {[
                 [pre, "const ", bits, "=bsize(", n, ",", "#{unit}", ");"],
                 ["if(", bits, "<0||", p, "+", bits, ">", all, ")break ", no, ";"],
                 ["const ", v, "=bits.", "#{type}", "(", js, ",", p, ",", bits],
                 [
                   ",",
                   "#{:little in flags}",
                   ",",
                   "#{:signed in flags}",
                   ");",
                   p,
                   "+=",
                   bits,
                   ";"
                 ],
                 if(type == :float, do: ["if(", v, "===undefined)break ", no, ";"], else: [])
               ], false}
          end

        {more, env} = pat(val, v, no, env)
        {[read, more], {env, ended?}}
      end)

    last = if ended?, do: [], else: ["if(", p, "!==", all, ")break ", no, ";"]
    {[head, parts, last], env}
  end

  # A part that may have any number of bits: `rest::bitstring`, `x::3`, `x::size(n)`.
  defp loose?(seg) do
    type = :cerl.concrete(:cerl.bitstr_type(seg))
    unit = concrete(:cerl.bitstr_unit(seg))
    size = :cerl.bitstr_size(seg)

    cond do
      type in [:utf8, :utf16, :utf32] ->
        false

      :cerl.is_literal(size) and is_integer(:cerl.concrete(size)) ->
        rem(:cerl.concrete(size) * unit, 8) != 0

      true ->
        rem(unit, 8) != 0
    end
  end

  defp literal?(core, value), do: :cerl.is_literal(core) and :cerl.concrete(core) == value
  defp concrete(core), do: if(:cerl.is_literal(core), do: :cerl.concrete(core), else: 1)

  # --- expressions ----------------------------------------------------------------------

  # Expressions with no statements of their own can be put where the value is used.
  defp simple?(core) do
    :cerl.type(core) not in [:case, :letrec, :try, :catch, :let, :seq, :values, :receive] or
      match?({_, _}, field(core))
  end

  defp atomic?(js), do: IO.iodata_to_binary(js) =~ ~r/\A(?:[\w$]+|\x01[^\x02]*\x02)\z/

  # Several values from left to right. When a later one needs statements, the earlier ones
  # are kept in names first, so that they are still made before it.
  defp exs(cores, env) do
    parts = Enum.map(cores, &ex(&1, env))
    last = parts |> Enum.with_index() |> Enum.filter(fn {{pre, _}, _} -> pre != [] end)
    last = if last == [], do: -1, else: last |> List.last() |> elem(1)

    {pre, list} =
      parts
      |> Enum.with_index()
      |> Enum.map_reduce([], fn {{pre, js}, i}, acc ->
        if i < last and not atomic?(js) do
          name = fresh()
          {[pre, "const ", name, "=", js, ";"], [name | acc]}
        else
          {pre, [js | acc]}
        end
      end)

    {if(last == -1, do: [], else: pre), Enum.reverse(list)}
  end

  defp ex(core, env) do
    core = simpler(core)

    case field(core) do
      {map, key} ->
        {pre, [map, key]} = exs([map, key], env)
        # Reached only when the map has no such field, but reached.
        _ = remote({:elixir_erl_pass, :no_parens_remote, 2})
        {pre, ["$.dot(", map, ",", key, ")"]}

      nil ->
        choose(core, env)
    end
  end

  defp choose(core, env) do
    with {arg, yes, no} <- choice(core),
         {pre, test} <- ex(arg, env),
         {[], a} <- ex(yes, no_loop(env)),
         {[], b} <- ex(no, no_loop(env)) do
      {pre, ternary(test, IO.iodata_to_binary(a), IO.iodata_to_binary(b), test?(arg))}
    else
      _ -> whole(core, env)
    end
  end

  defp ternary(test, a, "false", true) when a != "true", do: ["(", test, "&&", a, ")"]
  defp ternary(test, "true", b, true), do: ["(", test, "||", b, ")"]
  defp ternary(test, a, b, true), do: ["(", test, "?", a, ":", b, ")"]
  defp ternary(test, a, b, false), do: ["(", test, "===true?", a, ":", b, ")"]

  defp whole(core, env) do
    if line = Enum.find_value(:cerl.get_ann(core), &line/1),
      do: Process.put(:emit, %{Process.get(:emit) | line: line})

    case :cerl.type(core) do
      :literal ->
        {[], literal(:cerl.concrete(core))}

      :var ->
        case :cerl.var_name(core) do
          {f, a} = local ->
            {[], Map.get(env, local) || local_ref(f, a)}

          name ->
            {[], Map.fetch!(env, name)}
        end

      :cons ->
        {pre, [h, t]} = exs([:cerl.cons_hd(core), :cerl.cons_tl(core)], env)
        {pre, ["new Cons(", h, ",", t, ")"]}

      :tuple ->
        {pre, list} = exs(:cerl.tuple_es(core), env)
        {pre, ["[", Enum.intersperse(list, ","), "]"]}

      :map ->
        map_ex(core, env)

      :binary ->
        binary_ex(:cerl.binary_segments(core), env)

      :fun ->
        {names, body, env} = params(core, no_loop(env))
        env = Map.delete(env, :self)
        js = ["((", Enum.intersperse(names, ","), ")=>{", gen(body, :return, env), "})"]

        if here() in @named,
          do:
            {[], ["$.named(", js, ",", string("#{here()}"), ",", string("fun" <> fresh()), ")"]},
          else: {[], js}

      :apply ->
        op = :cerl.apply_op(core)
        {pre, [f | args]} = exs([op | :cerl.apply_args(core)], env)
        local? = match?({_, _}, :cerl.type(op) == :var && :cerl.var_name(op))

        if local?,
          do: {pre, [f, "(", Enum.intersperse(args, ","), ")"]},
          else: {pre, ["call(", Enum.intersperse([f | args], ","), ")"]}

      :call ->
        call(core, env)

      :primop ->
        name = :cerl.atom_val(:cerl.primop_name(core))
        {pre, args} = exs(:cerl.primop_args(core), env)

        # A page can look at what has come, but not wait for more.
        if name == :recv_wait_timeout and args != ["0"] and MojaUIDocs.Static.Runtime.own?(here()),
          do: note(:calls, {:unsupported, :receive, 0})

        {pre, ["$.primop.", "#{name}", "(", Enum.intersperse(args, ","), ")"]}

      :receive ->
        note(:calls, {:unsupported, :receive, 0})
        {[], "$.primop.receive()"}

      :let ->
        case :cerl.let_vars(core) do
          [var] ->
            {pre, env} = keep(var, :cerl.let_arg(core), :cerl.let_body(core), no_loop(env))
            {more, js} = ex(:cerl.let_body(core), env)
            {tidy([pre, more]), js}

          _ ->
            stated(core, env)
        end

      _ ->
        stated(core, env)
    end
  end

  defp stated(core, env) do
    name = fresh()
    {["let ", name, ";", gen(core, {:vars, [name]}, no_loop(env))], name}
  end

  defp line(n) when is_integer(n) and n > 0, do: n
  defp line({n, column}) when is_integer(n) and is_integer(column), do: n
  defp line(_), do: nil

  defp local_ref(f, a) do
    m = here()

    case Process.get(:emit).replace do
      %{{^m, ^f, ^a} => mfa} ->
        remote(mfa)

      _ ->
        note(:calls, {m, f, a})
        # A native may stand in for a private function too.
        if native?({m, f, a}), do: remote({m, f, a}), else: name({f, a})
    end
  end

  defp native?(mfa), do: MapSet.member?(Process.get(:emit).natives, mfa)

  # A function of another module. It is looked up when it is called: files come in any order.
  defp remote({m, f, a}) do
    note(:calls, {m, f, a})
    [mark(["M(", string(Atom.to_string(m)), ")"]), "[", string("#{f}/#{a}"), "]"]
  end

  defp map_ex(core, env) do
    arg = :cerl.map_arg(core)
    pairs = :cerl.map_es(core)

    flat = Enum.flat_map(pairs, &[:cerl.map_pair_key(&1), :cerl.map_pair_val(&1)])

    if :cerl.is_literal(arg) and :cerl.concrete(arg) == %{} do
      {pre, list} = exs(flat, env)
      {pre, ["mnew([", Enum.intersperse(list, ","), "])"]}
    else
      {pre, [m | list]} = exs([arg | flat], env)
      exact = Enum.map(pairs, &:cerl.concrete(:cerl.map_pair_op(&1)))

      Enum.zip(Enum.chunk_every(list, 2), exact)
      |> Enum.reduce({pre, m}, fn {[k, v], op}, {pre, m} ->
        {pre, [if(op == :exact, do: "mupd(", else: "mput("), m, ",", k, ",", v, ")"]}
      end)
    end
  end

  defp binary_ex(segments, env) do
    {pre, vals} = exs(Enum.map(segments, &:cerl.bitstr_val/1), env)

    {pres, parts} =
      Enum.zip(segments, vals)
      |> Enum.map(fn {seg, js} ->
        type = :cerl.concrete(:cerl.bitstr_type(seg))
        flags = :cerl.concrete(:cerl.bitstr_flags(seg))
        unit = concrete(:cerl.bitstr_unit(seg))
        size = :cerl.bitstr_size(seg)

        value =
          if(:cerl.is_literal(:cerl.bitstr_val(seg)), do: :cerl.concrete(:cerl.bitstr_val(seg)))

        cond do
          type == :utf8 ->
            {[], {:bytes, ["utf8.enc(", js, ")"]}}

          type in [:utf16, :utf32] ->
            {[], {:bytes, ["utf8.", "#{type}", "(", js, ")"]}}

          type == :binary and literal?(size, :all) and unit == 1 and not is_binary(value) ->
            {[], {:bits, ["[\"bits\",", js, ",null,1]"]}}

          type == :binary and literal?(size, :all) ->
            {[], {:bytes, ["S(", js, ")"]}}

          type == :integer and is_integer(value) and literal?(size, 8) and unit == 1 ->
            {[], {:bytes, literal(<<value>>)}}

          true ->
            {pre, n} = ex(size, env)
            opts = ["#{:little in flags}"]
            {pre, {:bits, ["[\"", "#{type}", "\",", js, ",", n, ",", "#{unit}", ",", opts, "]"]}}
        end
      end)
      |> Enum.unzip()

    js =
      if Enum.all?(parts, &match?({:bytes, _}, &1)) do
        case Enum.map(parts, &elem(&1, 1)) do
          [] -> literal("")
          [one] -> one
          many -> ["(", Enum.intersperse(many, "+"), ")"]
        end
      else
        parts =
          Enum.map(parts, fn
            {:bytes, js} -> ["[\"binary\",", js, ",0,0]"]
            {:bits, js} -> js
          end)

        ["bin([", Enum.intersperse(parts, ","), "])"]
      end

    {[pre, Enum.reject(pres, &(&1 == []))] |> tidy(), js}
  end

  defp tidy([[], []]), do: []
  defp tidy(pre), do: pre

  # --- calls ----------------------------------------------------------------------------

  defp call(core, env) do
    m = :cerl.call_module(core)
    f = :cerl.call_name(core)
    args = :cerl.call_args(core)
    a = length(args)

    cond do
      :cerl.is_literal(m) and :cerl.is_literal(f) ->
        mfa = {:cerl.concrete(m), :cerl.concrete(f), a}
        mfa = Map.get(Process.get(:emit).replace, mfa, mfa)
        {pre, js} = exs(args, env)
        {pre, bif(mfa, js, args)}

      :cerl.is_literal(f) ->
        note(:names, {:cerl.concrete(f), a})
        {pre, [mod | js]} = exs([m | args], env)

        {pre,
         [
           "$.dyn(",
           mod,
           ",",
           string("#{:cerl.concrete(f)}/#{a}"),
           ")(",
           Enum.intersperse(js, ","),
           ")"
         ]}

      true ->
        {pre, [mod, fun | js]} = exs([m, f | args], env)
        {pre, ["$.apply(", mod, ",", fun, ",[", Enum.intersperse(js, ","), "])"]}
    end
  end

  # `Module.concat(["Gettext"])`, the name of a module that may not be there.
  defp bif({Module, :concat, 1} = mfa, [_] = js, [names]) do
    if :cerl.is_literal(names),
      do: literal(Module.concat(:cerl.concrete(names))),
      else: [remote(mfa), "(", js, ")"]
  end

  defp bif({:erlang, op, 2}, [a, b], [ca, cb]) when op in [:"=:=", :"=/="] do
    plain? = Enum.any?([ca, cb], &(:cerl.is_literal(&1) and identical?(:cerl.concrete(&1))))

    case {op, plain?} do
      {:"=:=", true} -> ["(", a, "===", b, ")"]
      {:"=/=", true} -> ["(", a, "!==", b, ")"]
      {:"=:=", false} -> ["eq(", a, ",", b, ")"]
      {:"=/=", false} -> ["!eq(", a, ",", b, ")"]
    end
  end

  defp bif({:erlang, op, 2}, [a, b], _) when op in [:==, :"/=", :<, :>, :"=<", :>=] do
    case op do
      :== -> ["eqn(", a, ",", b, ")"]
      :"/=" -> ["!eqn(", a, ",", b, ")"]
      :"=<" -> ["(cmp(", a, ",", b, ")<=0)"]
      _ -> ["(cmp(", a, ",", b, ")", "#{op}", "0)"]
    end
  end

  defp bif({:erlang, :+, 2}, [a, b], _), do: ["add(", a, ",", b, ")"]
  defp bif({:erlang, :-, 2}, [a, b], _), do: ["sub(", a, ",", b, ")"]
  defp bif({:erlang, :*, 2}, [a, b], _), do: ["mul(", a, ",", b, ")"]
  defp bif({:erlang, :is_binary, 1}, [a], _), do: ["(typeof ", a, "===\"string\")"]
  defp bif({:erlang, :is_bitstring, 1}, [a], _), do: ["$.isBits(", a, ")"]
  defp bif({:erlang, :is_list, 1}, [a], _), do: ["L(", a, ")"]
  defp bif({:erlang, :is_map, 1}, [a], _), do: ["(", a, " instanceof EMap)"]
  defp bif({:erlang, :is_float, 1}, [a], _), do: ["(", a, " instanceof Flt)"]
  defp bif({:erlang, :is_tuple, 1}, [a], _), do: ["Array.isArray(", a, ")"]
  defp bif({:erlang, :is_atom, 1}, [a], _), do: ["isAtom(", a, ")"]
  defp bif({:erlang, :is_integer, 1}, [a], _), do: ["isInt(", a, ")"]
  defp bif({:erlang, :is_number, 1}, [a], _), do: ["isNum(", a, ")"]
  defp bif({:erlang, :is_boolean, 1}, [a], _), do: ["(typeof ", a, "===\"boolean\")"]
  defp bif({:erlang, :is_function, 1}, [a], _), do: ["(typeof ", a, "===\"function\")"]
  defp bif({:erlang, :hd, 1}, [a], _), do: ["hd(", a, ")"]
  defp bif({:erlang, :tl, 1}, [a], _), do: ["tl(", a, ")"]

  # `&Mod.fun/1`: the same function each time, so two of them are equal.
  defp bif({:erlang, :make_fun, 3} = mfa, js, args) do
    if Enum.all?(args, &:cerl.is_literal/1) do
      [m, f, a] = Enum.map(args, &:cerl.concrete/1)
      external(m, f, a)
    else
      [remote(mfa), "(", Enum.intersperse(js, ","), ")"]
    end
  end

  # `apply(mod, fun, [a, b])` and `function_exported?(mod, :fun, 1)` name a function too.
  defp bif({:erlang, :apply, 3} = mfa, js, [_, f, list]) do
    with true <- :cerl.is_literal(f), n when is_integer(n) <- list_length(list) do
      note(:names, {:cerl.concrete(f), n})
    end

    [remote(mfa), "(", Enum.intersperse(js, ","), ")"]
  end

  defp bif(mfa, js, _args), do: [remote(mfa), "(", Enum.intersperse(js, ","), ")"]

  defp list_length(core) do
    if :cerl.is_c_list(core), do: :cerl.list_length(core)
  end

  defp identical?(v),
    do: is_atom(v) or is_binary(v) or (is_integer(v) and abs(v) < 1_000_000_000) or v == []

  defp external(m, f, a) do
    {m, f, a} = Map.get(Process.get(:emit).replace, {m, f, a}, {m, f, a})
    note(:calls, {m, f, a})
    note(:atoms, m)
    mark(["ext(", string(Atom.to_string(m)), ",", string("#{f}"), ",", "#{a}", ")"])
  end

  # --- constants ------------------------------------------------------------------------

  @doc "A term as JavaScript, as a mark that `module/2` puts in a constant."
  def literal([]), do: "NIL"
  def literal(true), do: "true"
  def literal(false), do: "false"

  def literal(n) when is_integer(n) and abs(n) < 1_000_000_000,
    do: Integer.to_string(n) |> paren()

  def literal(term), do: mark(value(term))

  defp paren("-" <> _ = n), do: ["(", n, ")"]
  defp paren(n), do: n

  @doc "A term as a JavaScript expression."
  def value(true), do: "true"
  def value(false), do: "false"

  def value(atom) when is_atom(atom) do
    if Process.get(:emit), do: note(:atoms, atom)
    ["A(", string(Atom.to_string(atom)), ")"]
  end

  def value(n) when is_integer(n) and abs(n) <= 9_007_199_254_740_991, do: Integer.to_string(n)
  def value(n) when is_integer(n), do: [Integer.to_string(n), "n"]
  def value(f) when is_float(f), do: ["new Flt(", Float.to_string(f), ")"]
  def value(@root <> file), do: bytes(file)
  def value(b) when is_binary(b), do: bytes(b)
  def value([]), do: "NIL"

  def value(list) when is_list(list) do
    {proper, tail} = split(list, [])
    tail = if tail == [], do: [], else: [",", value(tail)]
    ["T([", proper |> Enum.map(&value/1) |> Enum.intersperse(","), "]", tail, ")"]
  end

  # What the machine made of a pattern is of no use to a browser (`re` in `natives.js`).
  def value({:re_pattern, _, _, _, made} = pattern) when made != "",
    do: pattern |> put_elem(4, "") |> value()

  def value(tuple) when is_tuple(tuple),
    do: ["[", tuple |> Tuple.to_list() |> Enum.map(&value/1) |> Enum.intersperse(","), "]"]

  # A compiled pattern belongs to the machine that made it: its text goes to the browser.
  def value(%Regex{} = r) do
    opts = Regex.opts(r) |> Enum.map(&value/1) |> Enum.intersperse(",")
    ["re(", bytes(Regex.source(r)), ",T([", opts, "]))"]
  end

  def value(map) when is_map(map) do
    # In the order of the names, so that the same code gives the same file.
    pairs = map |> Map.to_list() |> Enum.sort()
    ["mnew([", Enum.map_intersperse(pairs, ",", fn {k, v} -> [value(k), ",", value(v)] end), "])"]
  end

  def value(fun) when is_function(fun) do
    {:external, true} = {:external, Function.info(fun)[:type] == :external}
    info = Function.info(fun)
    {m, f, a} = mfa = {info[:module], info[:name], info[:arity]}

    {m, f, a} =
      if st = Process.get(:emit) do
        mfa = Map.get(st.replace, mfa, mfa)
        note(:calls, mfa)
        note(:atoms, elem(mfa, 0))
        mfa
      else
        {m, f, a}
      end

    ["ext(", string("#{m}"), ",", string("#{f}"), ",#{a})"]
  end

  defp split([h | t], acc) when is_list(t), do: split(t, [h | acc])
  defp split([h | t], acc), do: {Enum.reverse([h | acc]), t}
  defp split([], acc), do: {Enum.reverse(acc), []}

  # A text (a name) as a string, and bytes as a string of bytes.
  defp string(text), do: ["\"", for(<<c::utf8 <- text>>, do: char(c)), "\""]
  defp bytes(bin), do: ["\"", for(<<c <- bin>>, do: char(c)), "\""]

  defp char(?"), do: "\\\""
  defp char(?\\), do: "\\\\"
  defp char(?\n), do: "\\n"
  defp char(c) when c in 32..126, do: <<c>>
  defp char(c) when c < 256, do: ["\\x", c |> Integer.to_string(16) |> String.pad_leading(2, "0")]
  defp char(c), do: ["\\u{", Integer.to_string(c, 16), "}"]
end
