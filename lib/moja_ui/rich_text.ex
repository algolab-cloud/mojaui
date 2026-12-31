defmodule MojaUI.RichText do
  @moduledoc """
  A text with headings, lists, links, pictures and tables, as `rich_text` writes it.

  The value is a document and not HTML: a map of nodes, which goes into a `:map` column, or the
  same as a JSON text, which is what the form sends. `cast/1` reads either, and keeps only what
  is on the list below, so a value that did not come from the editor can do no harm:

      def changeset(note, params) do
        note
        |> cast(params, [:title])
        |> put_change(:body, MojaUI.RichText.cast(params["body"]))
      end

  To show it take `rich_text_content`, or `to_html/1` in an e-mail. Both write the tags
  themselves and escape every text; nothing that was saved is ever put into a page as it is.

      MojaUI.RichText.to_text(note.body)   # for a search, a preview or a notification
      MojaUI.RichText.empty?(note.body)    # nothing was written
      MojaUI.RichText.mentions(note.body)  # the ids of the people to tell

  ## What a document holds

  `paragraph`, `heading` (level 1 to 3), `bulletList`, `orderedList`, `listItem`, `taskList`,
  `taskItem`, `blockquote`, `codeBlock`, `horizontalRule`, `hardBreak`, `image`, `table`,
  `tableRow`, `tableHeader`, `tableCell`, `mention` and `text`; on a text `bold`, `italic`,
  `underline`, `strike`, `code`, `highlight` and `link`.

  A link goes to `http`, `https`, `mailto` or `tel`, or to a path of your own site, and a
  picture comes from `http`, `https` or such a path. A link with another address loses it and
  keeps its text; such a picture is left out.
  """

  import Phoenix.HTML, only: [raw: 1]

  @typedoc "A document: `%{\"type\" => \"doc\", \"content\" => […]}`."
  @type doc :: %{String.t() => term()}

  @empty %{"type" => "doc", "content" => [%{"type" => "paragraph"}]}

  # Deeper than anyone writes. What is below is left out.
  @deepest 40

  @blocks ~w(paragraph heading bulletList orderedList taskList blockquote codeBlock
    horizontalRule image table)
  @inline ~w(text hardBreak mention)

  # What may stand in what. A node that is not here is left out, and what it holds with it.
  @children %{
    "doc" => @blocks,
    "paragraph" => @inline,
    "heading" => @inline,
    "blockquote" => @blocks,
    "bulletList" => ["listItem"],
    "orderedList" => ["listItem"],
    "listItem" => @blocks,
    "taskList" => ["taskItem"],
    "taskItem" => @blocks,
    "codeBlock" => ["text"],
    "table" => ["tableRow"],
    "tableRow" => ["tableHeader", "tableCell"],
    "tableHeader" => @blocks,
    "tableCell" => @blocks
  }

  @tags %{
    "bold" => "strong",
    "italic" => "em",
    "underline" => "u",
    "strike" => "s",
    "code" => "code",
    "highlight" => "mark"
  }
  # The order in which marks stand round a text, the outermost first.
  @marks ~w(link bold italic underline strike highlight code)

  @doc "The document of a map or a JSON text, with only what is allowed; `nil` when it is none."
  @spec cast(term()) :: doc() | nil
  def cast(json) when is_binary(json) do
    case Phoenix.json_library().decode(json) do
      {:ok, %{} = doc} -> cast(doc)
      _ -> nil
    end
  end

  def cast(%{"type" => "doc"} = doc) do
    case clean(doc, 0) do
      %{"content" => [_ | _]} = doc -> doc
      _ -> @empty
    end
  end

  # as a column with atom keys gives it
  def cast(%{type: _} = doc), do: doc |> Phoenix.json_library().encode!() |> cast()
  def cast(_other), do: nil

  @doc "A document of a plain text: an empty line starts a new paragraph."
  @spec from_text(String.t() | nil) :: doc()
  def from_text(text) do
    paragraphs =
      for part <- String.split(text || "", ~r/\R[ \t]*\R\s*/u, trim: true),
          String.trim(part) != "" do
        lines =
          for line <- part |> String.trim() |> String.split(~r/\R/u),
              do: if(line == "", do: [], else: [%{"type" => "text", "text" => line}])

        %{
          "type" => "paragraph",
          "content" => lines |> Enum.intersperse([%{"type" => "hardBreak"}]) |> Enum.concat()
        }
      end

    if paragraphs == [], do: @empty, else: %{"type" => "doc", "content" => paragraphs}
  end

  @doc "Whether nothing was written: no text, and no picture, line, table or mention either."
  @spec empty?(term()) :: boolean()
  def empty?(value) do
    case cast(value) do
      nil -> true
      doc -> not something?(doc)
    end
  end

  defp something?(%{"type" => type}) when type in ~w(image horizontalRule mention table), do: true
  defp something?(%{"type" => "text", "text" => text}), do: String.trim(text) != ""
  defp something?(node), do: Enum.any?(node["content"] || [], &something?/1)

  @doc "The words alone, one line for each paragraph, item or row."
  @spec to_text(term()) :: String.t()
  def to_text(value) do
    case cast(value) do
      nil -> ""
      doc -> doc |> plain() |> IO.iodata_to_binary() |> String.trim_trailing()
    end
  end

  defp plain(%{"type" => "text", "text" => text}), do: text
  defp plain(%{"type" => "hardBreak"}), do: "\n"
  defp plain(%{"type" => "mention", "attrs" => attrs}), do: "@" <> attrs["label"]
  defp plain(%{"type" => "image", "attrs" => %{"alt" => alt}}), do: [alt, "\n"]
  defp plain(%{"type" => type}) when type in ~w(image horizontalRule), do: ""

  defp plain(%{"type" => type} = node) when type in ~w(paragraph heading codeBlock),
    do: [Enum.map(node["content"] || [], &plain/1), "\n"]

  defp plain(%{"type" => "tableRow"} = node) do
    cells = for cell <- node["content"], do: cell |> to_cell() |> String.trim()
    [Enum.intersperse(cells, "\t"), "\n"]
  end

  defp plain(node), do: Enum.map(node["content"] || [], &plain/1)

  defp to_cell(cell), do: cell |> plain() |> IO.iodata_to_binary() |> String.replace("\n", " ")

  @doc "The ids that are mentioned, each once, in the order of the text."
  @spec mentions(term()) :: [String.t()]
  def mentions(value) do
    case cast(value) do
      nil -> []
      doc -> doc |> ids() |> Enum.uniq()
    end
  end

  defp ids(%{"type" => "mention", "attrs" => %{"id" => id}}), do: [id]
  defp ids(node), do: Enum.flat_map(node["content"] || [], &ids/1)

  @doc """
  Puts a text into the editor with the `id`, in place of what is there; `nil` empties it.

  An editor also follows its `value` when that changes. This is for a form whose value on the
  server stayed empty while a person wrote, such as a comment that was sent.
  """
  @spec put(Phoenix.LiveView.Socket.t(), String.t(), term()) :: Phoenix.LiveView.Socket.t()
  def put(socket, id, value) do
    json = if empty?(value), do: "", else: Phoenix.json_library().encode!(cast(value))
    Phoenix.LiveView.push_event(socket, "moja:rich-text-value", %{id: id, value: json})
  end

  @doc """
  Puts a stored picture into the editor with the `id`, where the cursor is. `alt` says what it shows.

  For `<.rich_text field={@form[:body]} />` the id is that of the field, such as `"note_body"`.
  """
  @spec put_image(Phoenix.LiveView.Socket.t(), String.t(), String.t(), String.t()) ::
          Phoenix.LiveView.Socket.t()
  def put_image(socket, id, src, alt \\ "") do
    Phoenix.LiveView.push_event(socket, "moja:rich-text-image", %{id: id, src: src, alt: alt})
  end

  @doc "The document as HTML that is safe to put into a page or an e-mail."
  @spec to_html(term()) :: Phoenix.HTML.safe()
  def to_html(value) do
    case cast(value) do
      nil -> raw("")
      doc -> {:safe, html(doc)}
    end
  end

  # ---- what is allowed

  defp clean(_node, depth) when depth > @deepest, do: nil

  defp clean(%{"type" => "text", "text" => text} = node, _depth)
       when is_binary(text) and text != "" do
    marks =
      for %{"type" => type} = mark <- list(node["marks"]),
          mark = mark(type, attrs(mark)),
          mark != nil,
          uniq: true,
          do: mark

    if String.valid?(text) do
      node = %{"type" => "text", "text" => text}
      if marks == [], do: node, else: Map.put(node, "marks", marks)
    end
  end

  defp clean(%{"type" => type} = node, _depth) when type in ~w(hardBreak horizontalRule),
    do: %{"type" => node["type"]}

  defp clean(%{"type" => "mention"} = node, _depth) do
    %{"id" => id, "label" => label} = Map.merge(%{"id" => nil, "label" => nil}, attrs(node))
    id = text(id)

    if id, do: %{"type" => "mention", "attrs" => %{"id" => id, "label" => text(label) || id}}
  end

  defp clean(%{"type" => "image"} = node, _depth) do
    attrs = attrs(node)

    if src = address(attrs["src"], ~w(http https)) do
      sizes =
        for key <- ~w(width height), size = size(attrs[key], 4000), into: %{}, do: {key, size}

      %{
        "type" => "image",
        "attrs" => Map.merge(%{"src" => src, "alt" => text(attrs["alt"]) || ""}, sizes)
      }
    end
  end

  defp clean(%{"type" => type} = node, depth) when is_map_key(@children, type) do
    allowed = @children[type]

    content =
      for %{"type" => child} = one <- list(node["content"]),
          child in allowed,
          one = clean(one, depth + 1),
          one != nil,
          do: one

    kept = kept(type, attrs(node))

    cond do
      # a list, a row or a table with nothing in it is no longer one
      content == [] and type in ~w(bulletList orderedList taskList table tableRow blockquote) ->
        nil

      # an item and a cell hold at least a line to write on
      content == [] and type in ~w(listItem taskItem tableHeader tableCell) ->
        made(type, kept, [%{"type" => "paragraph"}])

      true ->
        made(type, kept, content)
    end
  end

  defp clean(_other, _depth), do: nil

  defp made(type, attrs, content) do
    %{"type" => type}
    |> then(&if(attrs == %{}, do: &1, else: Map.put(&1, "attrs", attrs)))
    |> then(&if(content == [], do: &1, else: Map.put(&1, "content", content)))
  end

  defp kept("heading", attrs) do
    level = if attrs["level"] in 1..3, do: attrs["level"], else: 2
    Map.put(align(attrs), "level", level)
  end

  defp kept("paragraph", attrs), do: align(attrs)

  defp kept("orderedList", %{"start" => start}) when is_integer(start) and start in 2..9999,
    do: %{"start" => start}

  defp kept("taskItem", attrs), do: %{"checked" => attrs["checked"] == true}

  defp kept(type, attrs) when type in ~w(tableHeader tableCell),
    do: for(key <- ~w(colspan rowspan), n = size(attrs[key], 100), n > 1, into: %{}, do: {key, n})

  defp kept(_type, _attrs), do: %{}

  defp align(%{"textAlign" => align}) when align in ~w(center right left),
    do: %{"textAlign" => align}

  defp align(_attrs), do: %{}

  defp mark("link", attrs) do
    if href = address(attrs["href"], ~w(http https mailto tel)),
      do: %{"type" => "link", "attrs" => %{"href" => href}}
  end

  defp mark(type, _attrs) when is_map_key(@tags, type), do: %{"type" => type}
  defp mark(_type, _attrs), do: nil

  # A browser reads `java\nscript:` as `javascript:`, so the address is looked at without what
  # it leaves out. A path of this site starts with one `/`: `//` and `/\` go to another site.
  defp address(text, schemes) when is_binary(text) do
    address = String.trim(text)

    cond do
      not String.valid?(address) or address =~ ~r/[\x00-\x20\x7f"<>\\]/ -> nil
      String.starts_with?(address, "//") -> nil
      String.starts_with?(address, ["/", "#"]) -> address
      true -> with_scheme(address, schemes)
    end
  end

  defp address(_other, _schemes), do: nil

  defp with_scheme(address, schemes) do
    case String.split(address, ":", parts: 2) do
      [scheme, rest] when rest != "" -> if String.downcase(scheme) in schemes, do: address
      _ -> nil
    end
  end

  defp attrs(%{"attrs" => %{} = attrs}), do: attrs
  defp attrs(_node), do: %{}

  defp list(list) when is_list(list), do: list
  defp list(_other), do: []

  defp text(text) when is_binary(text), do: if(String.valid?(text) and text != "", do: text)
  defp text(number) when is_integer(number), do: Integer.to_string(number)
  defp text(_other), do: nil

  defp size(n, most) when is_integer(n) and n > 0 and n <= most, do: n
  defp size(_other, _most), do: nil

  # ---- HTML. Only ever given what `clean/2` let through.

  defp html(%{"type" => "text", "text" => text} = node) do
    marks = Map.new(node["marks"] || [], &{&1["type"], &1})

    @marks
    |> Enum.reverse()
    |> Enum.filter(&is_map_key(marks, &1))
    |> Enum.reduce(escape(text), fn
      "link", inner ->
        href = marks["link"]["attrs"]["href"]
        # the page that opens cannot reach this one, and search engines do not follow
        out = if href =~ ~r/^http/i, do: ~s( target="_blank" rel="noopener noreferrer nofollow")
        ["<a href=\"", escape(href), "\"", out || "", ">", inner, "</a>"]

      type, inner ->
        ["<", @tags[type], ">", inner, "</", @tags[type], ">"]
    end)
  end

  defp html(%{"type" => "hardBreak"}), do: "<br>"
  defp html(%{"type" => "horizontalRule"}), do: "<hr>"

  defp html(%{"type" => "mention", "attrs" => attrs}) do
    ["<span data-mention=\"", escape(attrs["id"]), "\">@", escape(attrs["label"]), "</span>"]
  end

  defp html(%{"type" => "image", "attrs" => attrs}) do
    sizes = for key <- ~w(width height), n = attrs[key], do: [" ", key, "=\"#{n}\""]

    [
      ["<img src=\"", escape(attrs["src"]), "\" alt=\"", escape(attrs["alt"]), "\""],
      [sizes, " loading=\"lazy\">"]
    ]
  end

  defp html(%{"type" => "taskItem"} = node) do
    done = node["attrs"]["checked"]
    box = ["<input type=\"checkbox\" disabled", if(done, do: " checked", else: ""), ">"]
    ["<li data-checked=\"#{done}\"><label>", box, "</label><div>", inner(node), "</div></li>"]
  end

  defp html(%{"type" => "taskList"} = node), do: ["<ul data-tasks>", inner(node), "</ul>"]
  defp html(%{"type" => "codeBlock"} = node), do: ["<pre><code>", inner(node), "</code></pre>"]
  defp html(%{"type" => "table"} = node), do: ["<table><tbody>", inner(node), "</tbody></table>"]
  defp html(%{"type" => "doc"} = node), do: inner(node)

  defp html(%{"type" => type} = node) do
    attrs = node["attrs"] || %{}

    tag =
      case type do
        "paragraph" -> "p"
        "heading" -> "h#{attrs["level"]}"
        "bulletList" -> "ul"
        "orderedList" -> "ol"
        "listItem" -> "li"
        "blockquote" -> "blockquote"
        "tableRow" -> "tr"
        "tableHeader" -> "th"
        "tableCell" -> "td"
      end

    extra =
      for {key, value} <- Enum.sort(attrs), key != "level" do
        if key == "textAlign",
          do: " style=\"text-align:#{value}\"",
          else: " #{key}=\"#{value}\""
      end

    ["<", tag, extra, ">", inner(node), "</", tag, ">"]
  end

  defp inner(node), do: Enum.map(node["content"] || [], &html/1)

  defp escape(text), do: text |> Phoenix.HTML.html_escape() |> Phoenix.HTML.safe_to_string()
end
