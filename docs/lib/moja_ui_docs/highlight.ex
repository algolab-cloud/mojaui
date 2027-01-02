defmodule MojaUIDocs.Highlight do
  @moduledoc """
  Colours source code on the server, for the `highlight` attribute of the
  registry's `code_block`. No JavaScript and no dependency.

  `lines/2` returns the lines, each a list of `{class, text}` tokens. It knows
  Elixir with `~H` inside it, HEEx, Go and templ, shell, CSS, JavaScript, JSON and diffs. Any
  other language is plain text. It is a scanner, not a parser: a sample that it
  reads wrongly loses a colour, never a character.

  The classes (`hl-k`, `hl-s`, …) get their colours in `assets/css/app.css`.
  """

  @type token :: {String.t() | nil, String.t()}

  @elixir_words ~w(def defp defmodule defmacro defmacrop defstruct defdelegate defimpl defprotocol
    defexception defoverridable defguard do end fn if else unless case cond with for when and or
    not in after rescue catch raise try receive use import alias require quote unquote nil true
    false slot attr embed_templates)
  @script_words ~w(import from export default const let var function return if else for of in new
    class extends async await null true false undefined this throw try catch)

  @go_words ~w(package import func templ type struct interface map chan var const return if else
    for range switch case default break continue go defer select nil true false)

  @doc "The lines of `code`, each a list of `{class, text}`."
  @spec lines(String.t(), String.t() | nil) :: [[token()]]
  def lines(code, lang) do
    code
    |> String.replace("\r\n", "\n")
    |> tokens(lang)
    |> merge()
    |> split_lines()
  end

  defp tokens(code, lang) when lang in ["elixir", "ex", "exs"], do: scan(code, :elixir)
  defp tokens(code, lang) when lang in ["heex", "html", "eex"], do: scan(code, :heex)
  defp tokens(code, lang) when lang in ["bash", "sh", "shell", "console"], do: shell(code)
  defp tokens(code, lang) when lang in ["js", "javascript", "json"], do: script(code, [])
  defp tokens(code, lang) when lang in ["go", "templ"], do: go(code, [])
  defp tokens(code, "css"), do: css(code, [])
  defp tokens(code, "diff"), do: diff(code)
  defp tokens(code, _lang), do: [{nil, code}]

  defp scan(code, :elixir) do
    {acc, _rest} = elixir(code, [], nil, 0)
    Enum.reverse(acc)
  end

  defp scan(code, :heex) do
    {acc, _rest} = heex(code, [], nil)
    Enum.reverse(acc)
  end

  # ---------------------------------------------------------------------------
  # Elixir. `stop` is `"}"` inside a HEEx expression, `depth` its open braces.

  defp elixir("", acc, _stop, _depth), do: {acc, ""}
  defp elixir("}" <> _ = rest, acc, "}", 0), do: {acc, rest}

  defp elixir("{" <> rest, acc, stop, depth),
    do: elixir(rest, [{nil, "{"} | acc], stop, depth + 1)

  defp elixir("}" <> rest, acc, stop, depth),
    do: elixir(rest, [{nil, "}"} | acc], stop, depth - 1)

  defp elixir(~s(~H""") <> rest, acc, stop, depth) do
    {acc, rest} = heex(rest, [{"hl-s", ~s(~H""")} | acc], ~s("""))
    close(rest, acc, ~s("""), stop, depth)
  end

  defp elixir(~s(~H") <> rest, acc, stop, depth) do
    {acc, rest} = heex(rest, [{"hl-s", ~s(~H")} | acc], ~s("))
    close(rest, acc, ~s("), stop, depth)
  end

  defp elixir(code, acc, stop, depth) do
    {class, text} = elixir_token(code)
    elixir(after_text(code, text), [{class, text} | acc], stop, depth)
  end

  defp close(rest, acc, mark, stop, depth) do
    if String.starts_with?(rest, mark),
      do: elixir(after_text(rest, mark), [{"hl-s", mark} | acc], stop, depth),
      else: {acc, rest}
  end

  defp elixir_token(code) do
    cond do
      text = match(~r/\A\s+/, code) ->
        {nil, text}

      text = match(~r/\A#[^\n]*/, code) ->
        {"hl-c", text}

      text = match(~r/\A(?:~[a-zA-Z]+)?"""[\s\S]*?"""/, code) ->
        {"hl-s", text}

      text =
          match(
            ~r/\A~[a-zA-Z]+(?:\([^)]*\)|\[[^\]]*\]|\{[^}]*\}|"[^"]*"|\/(?:\\.|[^\/\\])*\/|\|[^|]*\|)[a-z]*/,
            code
          ) ->
        {"hl-s", text}

      text = match(~r/\A"(?:\\.|#\{(?:[^{}"]|"[^"]*"|\{[^{}]*\})*\}|[^"\\])*"/s, code) ->
        {"hl-s", text}

      text = match(~r/\A::/, code) ->
        {nil, text}

      text = match(~r/\A:(?:[a-zA-Z_][\w@]*[?!]?|"[^"]*")/, code) ->
        {"hl-n", text}

      text = match(~r/\A@[a-z_]\w*/, code) ->
        {"hl-n", text}

      text = match(~r/\A[A-Z]\w*(?:\.[A-Z]\w*)*/, code) ->
        {"hl-n", text}

      text = match(~r/\A[a-z_]\w*[?!]?:(?=\s)/, code) ->
        {"hl-n", text}

      text = match(~r/\A[a-z_]\w*[?!]?/u, code) ->
        word(text, code)

      text = match(~r/\A\d[\d_]*(?:\.\d+)?/, code) ->
        {"hl-n", text}

      true ->
        {nil, String.first(code)}
    end
  end

  defp word(text, code) do
    cond do
      text in @elixir_words -> {"hl-k", text}
      String.starts_with?(after_text(code, text), "(") -> {"hl-f", text}
      true -> {nil, text}
    end
  end

  # ---------------------------------------------------------------------------
  # HEEx. `stop` is what ends the sigil around it.

  defp heex("", acc, _stop), do: {acc, ""}

  defp heex(code, acc, stop) do
    cond do
      stop && String.starts_with?(code, stop) ->
        {acc, code}

      text = match(~r/\A(?:<%!--[\s\S]*?--%>|<!--[\s\S]*?-->)/, code) ->
        heex(after_text(code, text), [{"hl-c", text} | acc], stop)

      text = match(~r/\A<%[=#]?/, code) ->
        heex(after_text(code, text), [{"hl-k", text} | acc], stop)

      text = match(~r/\A<\/?[.:]?[A-Za-z][\w.:-]*/, code) ->
        {acc, rest} = tag(after_text(code, text), [{"hl-t", text} | acc])
        heex(rest, acc, stop)

      String.starts_with?(code, "{") ->
        {acc, rest} = expression(code, acc)
        heex(rest, acc, stop)

      text = match(~r/\A[^<{"]+/, code) ->
        heex(after_text(code, text), [{nil, text} | acc], stop)

      true ->
        text = String.first(code)
        heex(after_text(code, text), [{nil, text} | acc], stop)
    end
  end

  # The attributes, up to the end of the tag.
  defp tag("", acc), do: {acc, ""}

  defp tag(code, acc) do
    cond do
      text = match(~r/\A\/?>/, code) ->
        {[{"hl-t", text} | acc], after_text(code, text)}

      text = match(~r/\A\s+/, code) ->
        tag(after_text(code, text), [{nil, text} | acc])

      text = match(~r/\A"[^"]*"/, code) ->
        tag(after_text(code, text), [{"hl-s", text} | acc])

      text = match(~r/\A[:@]?[\w-]+(?:[:.][\w-]+)*/, code) ->
        tag(after_text(code, text), [{"hl-f", text} | acc])

      String.starts_with?(code, "{") ->
        code |> expression(acc) |> then(fn {acc, rest} -> tag(rest, acc) end)

      true ->
        tag(after_text(code, String.first(code)), [{nil, String.first(code)} | acc])
    end
  end

  defp expression("{" <> rest, acc) do
    case elixir(rest, [{nil, "{"} | acc], "}", 0) do
      {acc, "}" <> rest} -> {[{nil, "}"} | acc], rest}
      other -> other
    end
  end

  # ---------------------------------------------------------------------------
  # The small languages

  defp shell(code) do
    code
    |> String.split("\n")
    |> Enum.map(fn line ->
      case Regex.run(~r/\A(\s*(?:\$ )?)([^\s#]+)(.*)\z/, line) do
        [_, lead, command, rest] -> [{"hl-c", lead}, {"hl-f", command} | shell_rest(rest)]
        nil -> [{"hl-c", line}]
      end
    end)
    |> Enum.intersperse([{nil, "\n"}])
    |> List.flatten()
  end

  defp shell_rest(rest) do
    for [text] <- Regex.scan(~r/\s#.*|\s--?[\w-]+|"[^"]*"|'[^']*'|\s+|[^\s"']+|["']/, rest) do
      cond do
        text =~ ~r/\A\s#/ -> {"hl-c", text}
        text =~ ~r/\A\s-/ -> {"hl-n", text}
        text =~ ~r/\A["'].+/ -> {"hl-s", text}
        true -> {nil, text}
      end
    end
  end

  defp script("", acc), do: Enum.reverse(acc)

  defp script(code, acc) do
    token =
      cond do
        text = match(~r/\A\s+/, code) ->
          {nil, text}

        text = match(~r/\A(?:\/\/[^\n]*|\/\*[\s\S]*?\*\/)/, code) ->
          {"hl-c", text}

        text = match(~r/\A"(?:\\.|[^"\\])*"(?=\s*:)/, code) ->
          {"hl-n", text}

        text = match(~r/\A(?:"(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])*'|`(?:\\.|[^`\\])*`)/, code) ->
          {"hl-s", text}

        text = match(~r/\A[A-Za-z_$][\w$]*/, code) ->
          script_word(text, code)

        text = match(~r/\A\d[\d_.]*/, code) ->
          {"hl-n", text}

        true ->
          {nil, String.first(code)}
      end

    script(after_text(code, elem(token, 1)), [token | acc])
  end

  defp script_word(text, code) do
    cond do
      text in @script_words -> {"hl-k", text}
      String.starts_with?(after_text(code, text), "(") -> {"hl-f", text}
      true -> {nil, text}
    end
  end

  # Go, and templ: Go with HTML in it. `children...` and `{ name }` are Go as well.
  defp go("", acc), do: Enum.reverse(acc)

  defp go(code, acc) do
    token =
      cond do
        text = match(~r/\A\s+/, code) ->
          {nil, text}

        text = match(~r/\A(?:\/\/[^\n]*|\/\*[\s\S]*?\*\/|<!--[\s\S]*?-->)/, code) ->
          {"hl-c", text}

        text = match(~r/\A(?:"(?:\\.|[^"\\\n])*"|`[^`]*`|'(?:\\.|[^'\\\n])+')/, code) ->
          {"hl-s", text}

        text = match(~r/\A<\/?[A-Za-z][\w-]*/, code) ->
          {"hl-t", text}

        text = match(~r/\A\/?>/, code) ->
          {"hl-t", text}

        text = match(~r/\A@[A-Za-z_][\w.]*/, code) ->
          {"hl-t", text}

        text = match(~r/\A[a-z][\w-]*(?==[{"])/, code) ->
          {"hl-f", text}

        text = match(~r/\A[A-Za-z_]\w*/u, code) ->
          go_word(text, code)

        text = match(~r/\A\d[\w.]*/, code) ->
          {"hl-n", text}

        true ->
          {nil, String.first(code)}
      end

    go(after_text(code, elem(token, 1)), [token | acc])
  end

  defp go_word(text, code) do
    cond do
      # `templ` is a package as well: `templ.Attributes`.
      text in @go_words and not String.starts_with?(after_text(code, text), ".") -> {"hl-k", text}
      String.starts_with?(after_text(code, text), "(") -> {"hl-f", text}
      text =~ ~r/\A[A-Z]/ -> {"hl-n", text}
      true -> {nil, text}
    end
  end

  defp css("", acc), do: Enum.reverse(acc)

  defp css(code, acc) do
    token =
      cond do
        text = match(~r/\A\s+/, code) -> {nil, text}
        text = match(~r/\A\/\*[\s\S]*?\*\//, code) -> {"hl-c", text}
        text = match(~r/\A@[\w-]+/, code) -> {"hl-k", text}
        text = match(~r/\A"[^"]*"/, code) -> {"hl-s", text}
        text = match(~r/\A--?[\w-]+/, code) -> {"hl-f", text}
        text = match(~r/\A[\w-]+(?=\s*:\s)/, code) -> {"hl-f", text}
        text = match(~r/\A(?:#[0-9a-fA-F]{3,8}\b|\d[\w.%]*)/, code) -> {"hl-n", text}
        text = match(~r/\A[.#:]?[A-Za-z][\w-]*/, code) -> {nil, text}
        true -> {nil, String.first(code)}
      end

    css(after_text(code, elem(token, 1)), [token | acc])
  end

  defp diff(code) do
    code
    |> String.split("\n")
    |> Enum.map(fn
      "+" <> _ = line -> {"hl-t", line}
      "-" <> _ = line -> {"hl-k", line}
      "@@" <> _ = line -> {"hl-c", line}
      line -> {nil, line}
    end)
    |> Enum.intersperse({nil, "\n"})
  end

  # ---------------------------------------------------------------------------

  defp match(regex, code) do
    case Regex.run(regex, code) do
      [text | _] -> text
      nil -> nil
    end
  end

  defp after_text(code, text),
    do: binary_part(code, byte_size(text), byte_size(code) - byte_size(text))

  # Neighbours of one class are one token, and a space takes the class before it.
  defp merge(tokens) do
    tokens
    |> Enum.reduce([], fn
      {_class, ""}, acc -> acc
      {class, text}, [{class, before} | acc] -> [{class, before <> text} | acc]
      token, acc -> [token | acc]
    end)
    |> Enum.reverse()
  end

  defp split_lines(tokens) do
    tokens
    |> Enum.reduce([[]], fn {class, text}, [line | done] ->
      [first | rest] = String.split(text, "\n")
      line = push(line, class, first)
      Enum.reduce(rest, [line | done], fn part, acc -> [push([], class, part) | acc] end)
    end)
    |> Enum.map(&Enum.reverse/1)
    |> Enum.reverse()
  end

  defp push(line, _class, ""), do: line
  defp push(line, class, text), do: [{class, text} | line]
end
