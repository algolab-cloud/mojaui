defmodule MojaUIDocs.StaticTest do
  @moduledoc """
  The site's code gives the same in the browser's language as in Elixir
  (`MojaUIDocs.Static.Compiler`). What it does in a page is tested on the exported site
  (`scripts/pages-check.sh`).
  """
  use ExUnit.Case, async: true

  alias MojaUI.Theme
  alias MojaUIDocs.Static.{Bundle, Compiler, Emit}
  alias MojaUIDocsWeb.Plugs.SiteTheme

  @node Path.expand("../../assets/static/node.mjs", __DIR__)

  setup_all do
    dir = Path.join(System.tmp_dir!(), "moja-static-#{System.unique_integer([:positive])}")
    File.mkdir_p!(dir)
    on_exit(fn -> File.rm_rf!(dir) end)
    {:ok, dir: dir, compiler: Bundle.compiler(Path.join(dir, "compiled"))}
  end

  # Runs `script` with `$`, the compiled modules, and `input`; what it returns comes back.
  defp run(context, name, entries, input, script) do
    {c, state} = Compiler.reach(context.compiler, entries)

    code =
      state.seen
      |> Enum.group_by(&elem(&1, 0), fn {_, f, a} -> {f, a} end)
      |> Enum.map(fn {m, functions} -> Compiler.module_js(c, m, functions) end)

    file = Path.join(context.dir, name <> ".mjs")

    File.write!(file, [
      "globalThis.location = {}\n",
      "const { $, utf8, A, T, NIL, Flt, mnew } = await import(#{JSON.encode!("file://" <> @node)});\n",
      code,
      "\nconst input = ",
      input,
      "\nconst text = (x) => utf8.to(x), bytes = (x) => utf8.from(x)\n",
      "process.stdout.write(JSON.stringify(await (async () => {",
      script,
      "})()))"
    ])

    {out, 0} = System.cmd("node", ["--no-warnings", file])
    JSON.decode!(out)
  end

  @hexes ~w(#000000 #ffffff #ff0000 #00ff00 #0000ff #010101 #fefefe #7f7f7f #ffff00 #123456)

  # Every choice of every field once, every token with a colour of its own in both modes, and
  # themes by chance, some with own colours.
  defp themes do
    :rand.seed(:exsss, {2026, 12, 26})

    each =
      for field <- Theme.fields(), value <- Theme.options(field) do
        {:ok, theme} = Theme.put(%Theme{}, field, value)
        theme
      end

    all =
      for hex <- @hexes do
        for mode <- [:light, :dark],
            token <- Theme.colour_tokens(),
            reduce: Theme.shuffle(%Theme{}) do
          theme -> own(theme, mode, token, hex)
        end
      end

    chance =
      for i <- 1..220 do
        for _ <- 1..rem(i, 5)//1, reduce: Theme.shuffle(%Theme{}) do
          theme ->
            hex =
              Integer.to_string(:rand.uniform(0x1000000) - 1, 16) |> String.pad_leading(6, "0")

            own(
              theme,
              Enum.random([:light, :dark]),
              Enum.random(Theme.colour_tokens()),
              "#" <> hex
            )
        end
      end

    each ++ all ++ chance
  end

  defp own(theme, mode, token, hex) do
    {:ok, theme} = Theme.put_own(theme, mode, token, hex)
    theme
  end

  @tag timeout: 180_000
  test "a theme has the same code and the same CSS in both", context do
    themes = themes()
    assert length(themes) >= 280

    input = [
      "[",
      Enum.map_intersperse(themes, ",", fn theme ->
        ["[", Emit.value(theme), ",", JSON.encode!(Theme.encode(theme)), "]"]
      end),
      "]"
    ]

    entries = [
      {Theme, :encode, 1},
      {Theme, :decode, 1},
      {Theme, :css, 1},
      {SiteTheme, :style, 1},
      {MojaUIDocs.ThemeBuilder, :file, 1}
    ]

    there =
      run(context, "themes", entries, input, """
        const Theme = $.M("Elixir.MojaUI.Theme")
        return input.map(([theme, code]) => {
          const [, again] = Theme["decode/1"](bytes(code))
          return [
            text(Theme["encode/1"](theme)),
            text(Theme["encode/1"](again)),
            text(Theme["css/1"](again)),
            text($.M("Elixir.MojaUIDocsWeb.Plugs.SiteTheme")["style/1"](theme)),
            text($.M("Elixir.MojaUIDocs.ThemeBuilder")["file/1"](theme)),
          ]
        })
      """)

    for {theme, got} <- Enum.zip(themes, there) do
      code = Theme.encode(theme)

      wanted =
        [
          code,
          code,
          Theme.css(theme),
          SiteTheme.style(theme),
          MojaUIDocs.ThemeBuilder.file(theme)
        ]
        |> Enum.map(&IO.iodata_to_binary/1)

      assert got == wanted, "the theme #{code} differs"
    end
  end

  test "codes that are none are refused in the same way", context do
    codes = [
      "",
      "a",
      "a1",
      "b1HvWXNBcL",
      "zzzzzzzz",
      "a1HvWXNBcM",
      "a!",
      String.duplicate("a9", 400)
    ]

    there =
      run(context, "codes", [{Theme, :decode, 1}], JSON.encode!(codes), """
        return input.map((code) => {
          const [ok, why] = $.M("Elixir.MojaUI.Theme")["decode/1"](bytes(code))
          return [ok, why].map((x) => x.name ?? "a theme")
        })
      """)

    for {code, got} <- Enum.zip(codes, there) do
      {ok, why} = Theme.decode(code)
      assert got == [to_string(ok), if(ok == :ok, do: "a theme", else: to_string(why))], code
    end
  end

  test "a hash of a term is the same, as ids are made of it", context do
    terms =
      ["", "é", "a longer text than twelve bytes", nil, true, :é, :"ne—w", [], {}, %{}, 0, -5] ++
        [1.5, 0.0, -2.25e10, 134_217_727, 134_217_728, -134_217_728, 2 ** 40, 2 ** 64, -(2 ** 70)] ++
        [
          {nil, "", [%{value: "", label: "Any"}]},
          ["a", "b", 1],
          [[1, 2], [3]],
          %{"a" => {1, 2.5}}
        ]

    there =
      run(context, "hashes", [], ["[", Enum.map_intersperse(terms, ",", &Emit.value/1), "]"], """
        return input.map((term) => $.M("erlang")["phash2/1"](term))
      """)

    assert there == Enum.map(terms, &:erlang.phash2/1)
  end

  test "the pretend chat gives the browser reply on the static site", context do
    assert MojaUIDocs.PretendChat.other_reply() =~ "reload the page or turn off your connection"

    entries = [{Gettext, :put_locale, 2}, {MojaUIDocs.PretendChat, :other_reply, 0}]

    there =
      run(context, "chat-reply", entries, "null", """
        $.gettext_backend("Elixir.MojaUIDocs.Gettext")
        $.M("Elixir.Gettext")["put_locale/2"](A("Elixir.MojaUIDocs.Gettext"), bytes("en"))
        return text($.M("Elixir.MojaUIDocs.Static.Browser")["other_reply/0"]())
      """)

    assert there =~ "This copy runs in your browser, so a reload starts a new conversation"
    refute there =~ "reload the page or turn off your connection"
  end

  # The stack of a browser is small: what goes round once for each sign of a text has to be a
  # loop there. The code of an example is such a text.
  test "a long text with many signs is made safe and coloured", context do
    signs = String.duplicate(~s|<b title="é & 'ŵ'">|, 4_000)
    {_, code} = "chart" |> MojaUIDocs.GoEdition.examples() |> Enum.max_by(&byte_size(elem(&1, 1)))
    code = String.duplicate(code, 5)
    texts = ["", "no signs", "<", "a<", "<a", signs, code]

    entries = [
      {Phoenix.HTML.Safe, :to_iodata, 1},
      {Plug.HTML, :html_escape_to_iodata, 1},
      {MojaUIDocs.Highlight, :lines, 2}
    ]

    there =
      run(context, "escape", entries, JSON.encode!([code | texts]), """
        const [code, ...texts] = input
        const safe = $.M("Elixir.Phoenix.HTML.Safe")["to_iodata/1"]
        const attribute = $.M("Elixir.Plug.HTML")["html_escape_to_iodata/1"]
        const lines = $.M("Elixir.MojaUIDocs.Highlight")["lines/2"]
        const { "iolist_to_binary/1": flat, "phash2/1": hash } = $.M("erlang")
        const all = (f) => texts.map((t) => text(flat(f(bytes(t)))))
        return [...all(safe), ...all(attribute), hash(lines(bytes(code), bytes("templ")))]
      """)

    safe = Enum.map(texts, &(&1 |> Phoenix.HTML.Safe.to_iodata() |> IO.iodata_to_binary()))
    hash = code |> MojaUIDocs.Highlight.lines("templ") |> :erlang.phash2()
    assert there == safe ++ safe ++ [hash]
  end

  test "code that no browser can run stops the export, with its file and line", context do
    line =
      File.read!(Path.expand("../support/static_needs_a_server.ex", __DIR__))
      |> String.split("\n")
      |> Enum.find_index(&(&1 =~ "File.read"))
      |> Kernel.+(1)

    assert {:error, faults} = Bundle.build(context.compiler, [[MojaUIDocs.Test.NeedsAServer]])

    assert Enum.any?(faults, fn fault ->
             fault =~ "docs/test/support/static_needs_a_server.ex:#{line}: " and
               fault =~ "MojaUIDocs.Test.NeedsAServer.handle_event/3 calls File.read/1"
           end),
           Enum.join(faults, "\n")
  end
end
