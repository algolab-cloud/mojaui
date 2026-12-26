defmodule MojaUI.Lint do
  @moduledoc """
  The grep gates for component source files.

  This is the engine behind `mix moja_ui.lint`. It reads `.ex` and `.heex`
  files and reports every line that breaks a rule of `CONVENTIONS.md`
  (sections 5.6 and 6.1 of the plan). It does not compile anything and it
  needs no dependency: it works on text.

  ## Rules

  Each hit carries a short rule id.

    * `palette`: a Tailwind palette colour with a shade (`bg-red-500`).
      Use a token (`bg-primary`).
    * `hex`: a hex colour (`#fff`) in a class value or in a `~H` string.
    * `radius-arbitrary`: `rounded-[…]`. Use a radius token.
    * `radius-bare`: `rounded` with no size. Use `rounded-md` and so on.
    * `radius-pill`: `rounded-full` and side padding (`px-…`) in one class
      string. That is a text label drawn as a pill; use `rounded-sm`. Round
      things (an avatar, a dot, a track) have a size, not side padding.
    * `ring-opacity`: `ring-ring/…`. The focus ring is full opacity.
    * `focus-pair`: `outline-none` and a `ring-*` utility in one class
      string, unless the string also has `ring-inset` (the text-field recipe).
    * `ui-tag-outside-sdk-root`: a `<ui-…>` tag in a file that never calls
      `sdk_root`. A file of parts that only ever sit inside another component's
      wrapper (the dropdown menu's checkbox and radio items) says so with
      `@moja_ui_parts_of "dropdown_menu"`, and is read as if it called it.
    * `ui-tag-outside-components`: a `<ui-…>` tag in an examples file, or in a
      file outside `priv/registry/components` and `components/ui`.
    * `verified-route`: `~p"…"`. A component never knows the host's routes.
    * `hook-name`: `phx-hook="Name"`. Hooks are colocated: `phx-hook=".Name"`.
    * `bare-text`: text in a `~H` template that is not inside `{…}`, so not
      passed through `dgettext`.

  ## What is not read

  Comments, `@moduledoc`, `@doc` and `@typedoc` are ignored by every rule. So
  are strings that are the arguments of `gettext`, `dgettext`, `ngettext` and
  `dngettext`, because they are prose and not class names. The `bare-text`
  rule skips `<code>`, `<script>` and `<style>` content, HEEx comments, and
  anything inside braces.

  The rules look at the text of the file, so they are heuristics. A class
  string split across two Elixir strings is not seen as one string by
  `focus-pair`, and a `#abc` anchor in a `~H` string looks like a hex colour.
  Rewrite such a line rather than adding an exception.
  """

  defmodule Hit do
    @moduledoc "One lint finding."
    @enforce_keys [:path, :line, :id, :message]
    defstruct [:path, :line, :id, :message]

    @type t :: %__MODULE__{
            path: String.t(),
            line: pos_integer(),
            id: String.t(),
            message: String.t()
          }
  end

  @palette_colors ~w(slate gray zinc neutral stone red orange amber yellow lime green
                     emerald teal cyan sky blue indigo violet purple fuchsia pink rose)
  @palette_prefixes ~w(bg text border border-[tblrxyse] ring ring-offset fill stroke outline
                       from to via shadow decoration divide placeholder caret accent)

  @palette_re Regex.compile!(
                "(?<![\\w-])(?:" <>
                  Enum.join(@palette_prefixes, "|") <>
                  ")-(?:" <> Enum.join(@palette_colors, "|") <> ")-\\d"
              )
  @hex_re ~r/(?<![&\w#])#(?:[0-9a-fA-F]{8}|[0-9a-fA-F]{6}|[0-9a-fA-F]{4}|[0-9a-fA-F]{3})(?![\w-])/
  @radius_arbitrary_re ~r/(?<![\w-])rounded(?:-[a-z]+)?-\[/
  @radius_bare_re ~r/(?<![\w-])rounded(?![\w-])/
  @radius_full_re ~r/(?<![\w-])rounded-full(?![\w-])/
  @side_padding_re ~r/(?<![\w-])(?:px|ps|pe)-(?!0(?![\w.])|px(?![\w-]))/
  @ring_opacity_re ~r/(?<![\w-])ring-ring\//
  @outline_none_re ~r/(?<![\w-])outline-none(?![\w-])/
  @ring_re ~r/(?<![\w-])ring-/
  @ring_inset_re ~r/(?<![\w-])ring-inset(?![\w-])/

  @ui_tag_re ~r/<ui-[a-z]/
  @sdk_root_re ~r/sdk_root\b|@moja_ui_parts_of\b/
  @route_re ~r/~p"/
  @hook_re ~r/phx-hook="[A-Z]/

  @string_re ~r/"(?:[^"\\]|\\.)*"/s
  @gettext_prefix_re ~r/n?gettext\(\s*(?:"(?:[^"\\]|\\.)*"\s*,\s*)*\z/

  @rules [
    {"palette", "a Tailwind palette colour; use a token such as bg-primary"},
    {"hex", "a hex colour in a class or template string; use a token"},
    {"radius-arbitrary", "an arbitrary radius; use a radius token (rounded-md, rounded-xs)"},
    {"radius-bare", "a bare `rounded`; use a sized one (rounded-md, rounded-lg)"},
    {"radius-pill", "a text label drawn as a pill; use rounded-sm, which follows the theme"},
    {"ring-opacity", "`ring-ring/…`; the focus ring is drawn by moja_ui.css at full opacity"},
    {"focus-pair",
     "`outline-none` with a ring utility; only text fields do this, with `ring-inset`"},
    {"ui-tag-outside-sdk-root", "a <ui-…> tag in a file that never calls sdk_root"},
    {"ui-tag-outside-components",
     "a <ui-…> tag outside priv/registry/components and components/ui"},
    {"verified-route", "a verified route (~p\"…\"); a component never knows the host's routes"},
    {"hook-name", "a global hook name; colocated hooks are written phx-hook=\".Name\""},
    {"bare-text", "text in a template outside {…}; use dgettext(\"moja_ui\", \"…\")"}
  ]

  @doc "All rule ids, in the order they are documented."
  @spec rule_ids() :: [String.t()]
  def rule_ids, do: Enum.map(@rules, &elem(&1, 0))

  @doc """
  Lists the `.ex` and `.heex` files under `paths`, sorted.

  A path may be a file or a directory. Returns `{:error, path}` for the first
  path that does not exist.
  """
  @spec files([Path.t()]) :: {:ok, [Path.t()]} | {:error, Path.t()}
  def files(paths) do
    Enum.reduce_while(paths, {:ok, []}, fn path, {:ok, acc} ->
      cond do
        File.dir?(path) ->
          found = Path.wildcard(Path.join(path, "**/*.{ex,heex}"))
          {:cont, {:ok, acc ++ found}}

        File.regular?(path) ->
          {:cont, {:ok, acc ++ [path]}}

        true ->
          {:halt, {:error, path}}
      end
    end)
    |> case do
      {:ok, found} -> {:ok, found |> Enum.uniq() |> Enum.sort()}
      error -> error
    end
  end

  @doc "Lints every file under `paths`. Returns the hits, sorted by path and line."
  @spec lint_paths([Path.t()]) :: {:ok, [Hit.t()]} | {:error, Path.t()}
  def lint_paths(paths) do
    with {:ok, found} <- files(paths) do
      {:ok, Enum.flat_map(found, &lint_file/1)}
    end
  end

  @doc "Lints one file."
  @spec lint_file(Path.t()) :: [Hit.t()]
  def lint_file(path), do: lint_source(File.read!(path), path)

  @doc """
  Lints `source` as if it were the file at `path`.

  The path matters for two rules: it decides whether a `<ui-…>` tag is allowed.
  """
  @spec lint_source(String.t(), Path.t()) :: [Hit.t()]
  def lint_source(source, path) do
    heex? = Path.extname(path) == ".heex"
    {code, regions} = prepare(source, heex?)
    shown = Path.relative_to_cwd(path)

    code
    |> collect(regions, shown)
    |> Enum.uniq_by(&{&1.line, &1.id})
    |> Enum.sort_by(&{&1.line, &1.id})
  end

  @doc "Formats a hit as `path:line: [id] message`."
  @spec format_hit(Hit.t()) :: String.t()
  def format_hit(%Hit{} = hit), do: "#{hit.path}:#{hit.line}: [#{hit.id}] #{hit.message}"

  # ---------------------------------------------------------------------------
  # Rules

  defp collect(code, regions, path) do
    string_hits = Enum.flat_map(strings(code, regions), &string_hits(&1, code, path))
    tag_hits = tag_hits(code, path)
    text_hits = for {:h, from, to} <- regions, hit <- bare_text(code, from, to, path), do: hit
    string_hits ++ tag_hits ++ text_hits
  end

  defp string_hits({off, text, kind}, code, path) do
    if gettext_argument?(code, off) do
      []
    else
      line_text = line_at(code, off)
      class_like? = kind == :h or line_text =~ "class" or text =~ "[#"

      palette =
        for {m, _} <- scan(@palette_re, text),
            do: hit(code, path, off + m, "palette", "palette colour; use a token")

      hex =
        if class_like? do
          for {m, _} <- scan(@hex_re, text),
              do: hit(code, path, off + m, "hex", "hex colour; use a token")
        else
          []
        end

      arbitrary =
        for {m, _} <- scan(@radius_arbitrary_re, text),
            do: hit(code, path, off + m, "radius-arbitrary", "arbitrary radius; use a token")

      bare =
        for {m, _} <- scan(@radius_bare_re, text),
            do: hit(code, path, off + m, "radius-bare", "bare `rounded`; use a sized radius")

      pill =
        if Regex.match?(@side_padding_re, text) do
          for {m, _} <- scan(@radius_full_re, text),
              do:
                hit(code, path, off + m, "radius-pill", "a label drawn as a pill; use rounded-sm")
        else
          []
        end

      opacity =
        for {m, _} <- scan(@ring_opacity_re, text),
            do:
              hit(
                code,
                path,
                off + m,
                "ring-opacity",
                "`ring-ring/…`; the focus ring is full opacity"
              )

      pair =
        case scan(@outline_none_re, text) do
          [{m, _} | _] ->
            if Regex.match?(@ring_re, text) and not Regex.match?(@ring_inset_re, text) do
              [
                hit(
                  code,
                  path,
                  off + m,
                  "focus-pair",
                  "`outline-none` with a ring; only text fields use it, with `ring-inset`"
                )
              ]
            else
              []
            end

          [] ->
            []
        end

      palette ++ hex ++ arbitrary ++ bare ++ pill ++ opacity ++ pair
    end
  end

  defp tag_hits(code, path) do
    tags = scan(@ui_tag_re, code)

    sdk =
      if tags != [] and not Regex.match?(@sdk_root_re, code) do
        for {m, _} <- tags,
            do:
              hit(
                code,
                path,
                m,
                "ui-tag-outside-sdk-root",
                "<ui-…> tag in a file that does not call sdk_root"
              )
      else
        []
      end

    outside =
      if tags != [] and not ui_tag_allowed?(path) do
        for {m, _} <- tags,
            do:
              hit(
                code,
                path,
                m,
                "ui-tag-outside-components",
                "<ui-…> tag outside priv/registry/components and components/ui"
              )
      else
        []
      end

    routes =
      for {m, _} <- scan(@route_re, code),
          do:
            hit(code, path, m, "verified-route", "verified route; take the path as an attribute")

    hooks =
      for {m, _} <- scan(@hook_re, code),
          do:
            hit(
              code,
              path,
              m,
              "hook-name",
              "global hook name; colocated hooks are written phx-hook=\".Name\""
            )

    sdk ++ outside ++ routes ++ hooks
  end

  defp ui_tag_allowed?(path) do
    norm = "/" <> (path |> Path.relative_to_cwd() |> String.replace("\\", "/"))

    cond do
      String.contains?(norm, "/examples/") -> false
      String.contains?(norm, "/priv/registry/components/") -> true
      String.contains?(norm, "/components/ui/") -> true
      true -> false
    end
  end

  defp gettext_argument?(code, off) do
    start = max(off - 1 - 80, 0)
    before = binary_part(code, start, off - 1 - start)
    Regex.match?(@gettext_prefix_re, before)
  end

  defp hit(code, path, offset, id, message) do
    %Hit{path: path, line: line_of(code, offset), id: id, message: message}
  end

  defp scan(regex, text), do: Regex.scan(regex, text, return: :index) |> Enum.map(&hd/1)

  # The 1-based line number of a byte offset.
  defp line_of(code, offset) do
    length(:binary.matches(binary_part(code, 0, offset), "\n")) + 1
  end

  defp line_at(code, offset) do
    start =
      case :binary.matches(binary_part(code, 0, offset), "\n") do
        [] -> 0
        matches -> elem(List.last(matches), 0) + 1
      end

    rest = binary_part(code, start, byte_size(code) - start)
    hd(String.split(rest, "\n", parts: 2))
  end

  # ---------------------------------------------------------------------------
  # Bare text in ~H templates

  defp bare_text(code, from, to, path) do
    text =
      code
      |> binary_part(from, to - from)
      |> blank(~r/<!--.*?-->/s)
      |> blank(~r/<%!--.*?--%>/s)
      |> blank(~r/<(code|script|style)\b.*?<\/\1>/s)
      |> blank(~r/<%.*?%>/s)
      |> blank_braces()
      |> blank(~r/<\/?[:.A-Za-z][\w.:-]*(?:"[^"]*"|'[^']*'|[^>"'])*>/s)
      |> blank(~r/&[#\w]+;/)

    base = line_of(code, from) - 1

    text
    |> String.split("\n")
    |> Enum.with_index(1)
    |> Enum.filter(fn {line, _} -> line =~ ~r/\p{L}/u end)
    |> Enum.map(fn {_, n} ->
      %Hit{
        path: path,
        line: base + n,
        id: "bare-text",
        message: "text outside {…}; use dgettext(\"moja_ui\", \"…\")"
      }
    end)
  end

  defp blank(text, regex), do: Regex.replace(regex, text, &blank_match/1)
  defp blank_match(match), do: blank_bytes(match)

  defp blank_bytes(bin) do
    for <<b <- bin>>, into: "", do: if(b == ?\n, do: "\n", else: " ")
  end

  # Blanks every `{…}` expression, keeping newlines, so line numbers hold.
  defp blank_braces(text), do: braces(text, 0, false, [])

  defp braces(<<>>, _depth, _str, acc), do: acc |> Enum.reverse() |> IO.iodata_to_binary()

  defp braces(<<"{", rest::binary>>, depth, str, acc),
    do: braces(rest, if(str, do: depth, else: depth + 1), str, [" " | acc])

  defp braces(<<"}", rest::binary>>, depth, str, acc) when depth > 0,
    do: braces(rest, if(str, do: depth, else: depth - 1), str, [" " | acc])

  defp braces(<<"\\", c, rest::binary>>, depth, str, acc) when depth > 0,
    do: braces(rest, depth, str, [blank_bytes(<<"\\", c>>) | acc])

  defp braces(<<"\"", rest::binary>>, depth, str, acc) when depth > 0,
    do: braces(rest, depth, not str, [" " | acc])

  defp braces(<<c, rest::binary>>, depth, str, acc) when depth > 0,
    do: braces(rest, depth, str, [blank_bytes(<<c>>) | acc])

  defp braces(<<c, rest::binary>>, 0, str, acc), do: braces(rest, 0, str, [<<c>> | acc])

  # ---------------------------------------------------------------------------
  # Preparing the source: hide comments and docs, find the templates

  # Returns `{code, regions}`. `code` is the source with comments and doc
  # strings replaced by spaces, same byte length, so offsets still hold.
  # `regions` is a list of `{kind, from, to}` byte ranges: `:h` for the inside
  # of a `~H` template, `:str` for the inside of any other heredoc.
  defp prepare(source, true), do: {source, [{:h, 0, byte_size(source)}]}

  defp prepare(source, false) do
    lines = String.split(source, "\n")

    {out, regions, _state, _offset} =
      Enum.reduce(lines, {[], [], :code, 0}, fn line, {out, regions, state, offset} ->
        {text, regions, state} = step(line, offset, state, regions)
        {[text | out], regions, state, offset + byte_size(line) + 1}
      end)

    {out |> Enum.reverse() |> Enum.join("\n"), Enum.sort_by(regions, &elem(&1, 1))}
  end

  @doc_start_re ~r/^\s*@(?:moduledoc|doc|typedoc)\s+(?:~[sS])?"""/
  @doc_line_re ~r/^\s*@(?:moduledoc|doc|typedoc)\s+(?:~[sS])?"/
  @close_re ~r/^\s*"""/
  @heredoc_open_re ~r/"""\s*$/
  @inline_h_re ~r/~H"((?:[^"\\]|\\.)*)"/

  defp step(line, offset, :code, regions) do
    cond do
      Regex.match?(@doc_start_re, line) ->
        {blank_bytes(line), regions, :doc}

      Regex.match?(@doc_line_re, line) ->
        {blank_bytes(line), regions, :code}

      Regex.match?(@heredoc_open_re, line) ->
        kind = if String.contains?(line, "~H\"\"\""), do: :h, else: :str
        start = offset + byte_size(line) + 1
        {blank_last_quotes(line), regions, {kind, start}}

      true ->
        text = strip_comment(line)

        inline =
          for [{from, len}, _] <- Regex.scan(@inline_h_re, text, return: :index),
              do: {:h, offset + from + 3, offset + from + len - 1}

        {text, inline ++ regions, :code}
    end
  end

  defp step(line, _offset, :doc, regions) do
    if Regex.match?(@close_re, line),
      do: {blank_bytes(line), regions, :code},
      else: {blank_bytes(line), regions, :doc}
  end

  defp step(line, offset, {kind, start}, regions) do
    if Regex.match?(@close_re, line) do
      {blank_first_quotes(line), [{kind, start, offset} | regions], :code}
    else
      {line, regions, {kind, start}}
    end
  end

  defp blank_last_quotes(line) do
    idx = last_index(line, ~s("""))
    binary_part(line, 0, idx) <> "   " <> binary_part(line, idx + 3, byte_size(line) - idx - 3)
  end

  defp blank_first_quotes(line) do
    {idx, _} = :binary.match(line, ~s("""))
    binary_part(line, 0, idx) <> "   " <> binary_part(line, idx + 3, byte_size(line) - idx - 3)
  end

  defp last_index(line, pattern) do
    {idx, _} = line |> :binary.matches(pattern) |> List.last()
    idx
  end

  # Replaces a trailing `# comment` with spaces. A `#` inside a string, or the
  # start of an interpolation, is not a comment.
  defp strip_comment(line) do
    case comment_start(line, 0, false) do
      nil ->
        line

      idx ->
        binary_part(line, 0, idx) <> blank_bytes(binary_part(line, idx, byte_size(line) - idx))
    end
  end

  defp comment_start(<<>>, _i, _str), do: nil
  defp comment_start(<<"\\", _, rest::binary>>, i, str), do: comment_start(rest, i + 2, str)
  defp comment_start(<<"\"", rest::binary>>, i, str), do: comment_start(rest, i + 1, not str)
  defp comment_start(<<"\#{", rest::binary>>, i, true), do: comment_start(rest, i + 2, true)
  defp comment_start(<<"#", _::binary>>, i, false), do: i
  defp comment_start(<<_, rest::binary>>, i, str), do: comment_start(rest, i + 1, str)

  # ---------------------------------------------------------------------------
  # Finding the strings

  # Returns `{offset, inner_text, kind}` for every string literal: the inside of
  # a heredoc counts as one string; elsewhere a string is a `"…"` pair (several
  # lines long inside a `~H` template, one line long in plain code).
  defp strings(code, regions) do
    {items, pos} =
      Enum.reduce(regions, {[], 0}, fn {kind, from, to}, {items, pos} ->
        plain = if from > pos, do: plain_strings(code, pos, from), else: []

        inner =
          case kind do
            :str -> [{from, binary_part(code, from, to - from), :str}]
            :h -> region_strings(code, from, to)
          end

        {items ++ plain ++ inner, max(to, pos)}
      end)

    items ++ plain_strings(code, pos, byte_size(code))
  end

  defp plain_strings(code, from, to) when to > from do
    chunk = binary_part(code, from, to - from)

    {items, _} =
      chunk
      |> String.split("\n")
      |> Enum.reduce({[], from}, fn line, {acc, off} ->
        found =
          for [{s, len}] <- Regex.scan(@string_re, line, return: :index),
              do: {off + s + 1, binary_part(line, s + 1, len - 2), :code}

        {acc ++ found, off + byte_size(line) + 1}
      end)

    items
  end

  defp plain_strings(_code, _from, _to), do: []

  defp region_strings(code, from, to) do
    chunk = binary_part(code, from, to - from)

    for [{s, len}] <- Regex.scan(@string_re, chunk, return: :index),
        do: {from + s + 1, binary_part(chunk, s + 1, len - 2), :h}
  end
end
