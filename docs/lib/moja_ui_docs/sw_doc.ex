defmodule MojaUIDocs.SwDoc do
  @moduledoc """
  The Kiswahili body of a component page: `priv/registry/docs/<name>.sw.md`.

  The English body of a component page (the moduledoc, the `doc:` text of every
  attribute and slot, the keyboard actions) comes from source code, so it cannot
  go through gettext paragraph by paragraph. On the `sw` locale the page reads
  this file instead. The format is plain Markdown with two fixed headings
  (`CONVENTIONS.md`, section 5.5):

      Paragraphs: what the moduledoc says, without its Keyboard section.

      ## Sifa

      - `name`: one line for the attribute or slot `name`.

      ### select_item

      - `value`: lines under `### <function>` belong to that function only.

      ## Kibodi

      Mtindo: the APG pattern, or `hakuna`.

      | Kitufe | Kitendo |
      | --- | --- |
      | `Enter` | What the key does. |

      A note, shown under the table.

  * The text before the first `## Sifa` or `## Kibodi` is the body. Any other
    `## ` heading stays in the body.
  * In `## Sifa`, the lines before the first `###` apply to every function of
    the component. A `### <function>` block replaces them for that function.
    Names of attributes, slots, keys and code stay as they are in the source.
  * `## Kibodi` is read like the English Keyboard section: the `Mtindo:` line (the word docs.po uses; files write it, and an older `Muundo:` is still read),
    the table (its heading row is skipped), and the lines after it as the note.
  * A missing file or a missing line falls back to the English text. The test in
    `pages_test.exs` fails when a registry component has no file, so the
    fallback is for components that are not in the registry yet.

  The directory is `docs/` next to the registry file in use, so a test that
  points `:registry_path` elsewhere gets its own files.
  """

  alias MojaUIDocs.{Examples, Registry}

  @type t :: %{
          intro: String.t(),
          attrs: %{(String.t() | :default) => %{String.t() => String.t()}},
          keyboard: map() | nil
        }

  @doc "The directory of the `.sw.md` files."
  @spec dir() :: Path.t()
  def dir, do: Path.join(Path.dirname(Registry.path()), "docs")

  @doc "The path of a component's Kiswahili file (`-` and `_` are the same)."
  @spec path(String.t()) :: Path.t()
  def path(name), do: Path.join(dir(), Examples.normalize(name) <> ".sw.md")

  @doc "The parsed file of a component, or `nil` when there is none."
  @spec load(String.t()) :: t() | nil
  def load(name) do
    case File.read(path(name)) do
      {:ok, text} -> parse(text)
      {:error, _} -> nil
    end
  end

  @doc "Parses the text of a `.sw.md` file."
  @spec parse(String.t()) :: t()
  def parse(text) do
    sections = sections(text)

    intro =
      sections
      |> Enum.reject(fn {title, _} -> title in ["Sifa", "Kibodi"] end)
      |> Enum.map_join("\n\n", fn
        {nil, body} -> body
        {title, body} -> "## " <> title <> "\n\n" <> body
      end)
      |> String.trim()

    %{
      intro: intro,
      attrs: sections |> find("Sifa") |> parse_attrs(),
      keyboard: sections |> find("Kibodi") |> parse_keyboard()
    }
  end

  @doc """
  The Kiswahili line of an attribute or slot of the function `fun`, or `nil`.
  """
  @spec attr_doc(t() | nil, atom() | String.t(), atom() | String.t()) :: String.t() | nil
  def attr_doc(nil, _fun, _name), do: nil

  def attr_doc(%{attrs: attrs}, fun, name) do
    block = Map.get(attrs, to_string(fun)) || Map.get(attrs, :default, %{})
    Map.get(block, to_string(name))
  end

  # [{title | nil, body}] split on `## ` headings outside fenced code.
  defp sections(text) do
    {sections, current, _fence} =
      text
      |> String.split(~r/\r?\n/)
      |> Enum.reduce({[], {nil, []}, false}, fn line, {done, {title, lines}, fence} ->
        cond do
          String.starts_with?(String.trim(line), "```") ->
            {done, {title, [line | lines]}, not fence}

          not fence and Regex.match?(~r/^## \S/, line) ->
            {[finish(title, lines) | done], {String.trim(String.slice(line, 3..-1//1)), []},
             fence}

          true ->
            {done, {title, [line | lines]}, fence}
        end
      end)

    {title, lines} = current
    Enum.reverse([finish(title, lines) | sections])
  end

  defp finish(title, lines),
    do: {title, lines |> Enum.reverse() |> Enum.join("\n") |> String.trim()}

  defp find(sections, title) do
    Enum.find_value(sections, fn {t, body} -> if t == title, do: body end)
  end

  defp parse_attrs(nil), do: %{}

  defp parse_attrs(body) do
    {blocks, _key} =
      body
      |> String.split(~r/\r?\n/)
      |> Enum.reduce({%{default: %{}}, :default}, fn line, {blocks, key} ->
        line = String.trim(line)

        cond do
          match = Regex.run(~r/^###\s+(?:<\.)?([a-z_0-9]+)>?\s*$/, line) ->
            [_, fun] = match
            {Map.put_new(blocks, fun, %{}), fun}

          match = Regex.run(~r/^[-*]\s+`([^`]+)`\s*:\s*(.+)$/, line) ->
            [_, name, text] = match
            {put_in(blocks, [key, name], text), key}

          true ->
            {blocks, key}
        end
      end)

    blocks
  end

  defp parse_keyboard(nil), do: nil

  defp parse_keyboard(body) do
    lines =
      body |> String.split(~r/\r?\n/) |> Enum.map(&String.trim/1) |> Enum.reject(&(&1 == ""))

    {pattern, lines} =
      case lines do
        ["Mtindo:" <> pattern | rest] -> {String.trim(pattern), rest}
        ["Muundo:" <> pattern | rest] -> {String.trim(pattern), rest}
        rest -> {"hakuna", rest}
      end

    {table, other} = Enum.split_with(lines, &String.starts_with?(&1, "|"))

    rows =
      case MojaUIDocsWeb.DocComponents.table_rows(table) do
        [_heading | rows] -> Enum.filter(rows, &match?([_, _], &1))
        [] -> []
      end

    note = if other == [], do: nil, else: Enum.join(other, " ")
    %{pattern: pattern, rows: rows, note: note}
  end
end
