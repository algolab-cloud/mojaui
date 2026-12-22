defmodule MojaUIDocsWeb.DocComponents do
  @moduledoc """
  Building blocks of the docs pages: a small Markdown renderer, code blocks,
  the attribute, slot and keyboard tables, the theme and language switches, and
  the few Lucide icons the site chrome draws itself.

  The renderer covers what moduledocs and the guide stubs use: headings,
  paragraphs, fenced and indented code, lists, tables, `code`, **bold** and links. The docs
  app has no Markdown dependency (`ex_doc` is not one of its dependencies).
  """
  use Phoenix.Component
  use Gettext, backend: MojaUIDocs.Gettext

  alias Phoenix.LiveView.JS

  # ---------------------------------------------------------------------------
  # Markdown

  @doc "Renders Markdown text as HTML."
  attr :text, :string, required: true
  attr :class, :any, default: nil
  attr :demote, :boolean, default: false, doc: "Headings one level down, under a page's own."

  def markdown(assigns) do
    ~H"""
    <div class={["space-y-4 leading-7 wrap-break-word", @class]}>
      {render_markdown(@text, if(@demote, do: 1, else: 0))}
    </div>
    """
  end

  @doc "Converts Markdown to safe HTML. Raw HTML in the input is escaped."
  @spec render_markdown(String.t() | nil, 0..1) :: Phoenix.HTML.safe()
  def render_markdown(text, demote \\ 0)
  def render_markdown(nil, _demote), do: {:safe, ""}

  def render_markdown(text, demote) when is_binary(text) do
    html =
      text
      |> String.split(~r/\r?\n/)
      |> blocks([])
      |> Enum.map_join("\n", fn
        {:heading, level, title} -> block_html({:heading, min(level + demote, 4), title})
        block -> block_html(block)
      end)

    {:safe, html}
  end

  defp blocks([], acc), do: Enum.reverse(acc)

  defp blocks([line | rest] = lines, acc) do
    trimmed = String.trim(line)

    cond do
      trimmed == "" ->
        blocks(rest, acc)

      indented?(line) ->
        {body, rest} = Enum.split_while(lines, &(indented?(&1) or String.trim(&1) == ""))
        blocks(rest, [{:code, "", dedent(body)} | acc])

      String.starts_with?(trimmed, "```") ->
        lang = trimmed |> String.trim_leading("`") |> String.trim()
        {body, rest} = Enum.split_while(rest, &(not String.starts_with?(String.trim(&1), "```")))
        blocks(Enum.drop(rest, 1), [{:code, lang, Enum.join(body, "\n")} | acc])

      match = Regex.run(~r/\A(\#{1,4})\s+(.*)\z/, trimmed) ->
        [_, hashes, title] = match
        blocks(rest, [{:heading, String.length(hashes), title} | acc])

      String.starts_with?(trimmed, "|") ->
        {rows, rest} = Enum.split_while(lines, &String.starts_with?(String.trim(&1), "|"))
        blocks(rest, [{:table, table_rows(rows)} | acc])

      list_item(trimmed) ->
        {kind, _} = list_item(trimmed)
        {texts, rest} = list_items(lines, kind, [])
        blocks(rest, [{kind, texts} | acc])

      true ->
        {para, rest} = Enum.split_while(lines, &paragraph_line?/1)
        text = Enum.map_join(para, " ", &String.trim/1)
        blocks(rest, [{:p, text} | acc])
    end
  end

  defp indented?(line), do: String.starts_with?(line, "    ") and String.trim(line) != ""

  # Without the indentation the lines share, and the blank lines at the end.
  defp dedent(lines) do
    indent =
      lines
      |> Enum.reject(&(String.trim(&1) == ""))
      |> Enum.map(&(String.length(&1) - String.length(String.trim_leading(&1, " "))))
      |> Enum.min()

    lines |> Enum.map_join("\n", &String.slice(&1, indent..-1//1)) |> String.trim_trailing()
  end

  # The items of one list. An indented line under an item goes on with its text.
  defp list_items([line | rest] = lines, kind, acc) do
    trimmed = String.trim(line)

    case {list_item(trimmed), acc} do
      {{^kind, text}, _} ->
        list_items(rest, kind, [text | acc])

      {nil, [last | done]} ->
        if trimmed != "" and String.starts_with?(line, "  ") and
             not String.starts_with?(trimmed, "```"),
           do: list_items(rest, kind, [last <> " " <> trimmed | done]),
           else: {Enum.reverse(acc), lines}

      _ ->
        {Enum.reverse(acc), lines}
    end
  end

  defp list_items([], _kind, acc), do: {Enum.reverse(acc), []}

  defp paragraph_line?(line) do
    t = String.trim(line)

    t != "" and not String.starts_with?(t, ["```", "|", "#"]) and is_nil(list_item(t))
  end

  defp list_item("- " <> text), do: {:ul, text}
  defp list_item("* " <> text), do: {:ul, text}

  defp list_item(line) do
    case Regex.run(~r/\A\d+\.\s+(.*)\z/, line) do
      [_, text] -> {:ol, text}
      nil -> nil
    end
  end

  @doc false
  def table_rows(lines) do
    lines
    |> Enum.map(&cells/1)
    |> Enum.reject(fn cells -> Enum.all?(cells, &(&1 =~ ~r/\A:?-+:?\z/)) end)
  end

  defp cells(line) do
    line
    |> String.trim()
    |> String.trim_leading("|")
    |> String.trim_trailing("|")
    |> String.split("|")
    |> Enum.map(&String.trim/1)
  end

  @heading_classes %{
    1 => "scroll-m-20 text-3xl font-semibold tracking-tight",
    2 => "mt-10 scroll-m-20 border-b pb-2 text-2xl font-semibold tracking-tight",
    3 => "mt-8 scroll-m-20 text-xl font-semibold tracking-tight",
    4 => "mt-6 scroll-m-20 text-lg font-semibold tracking-tight"
  }

  defp block_html({:heading, level, text}),
    do: "<h#{level} class=\"#{@heading_classes[level]}\">#{inline(text)}</h#{level}>"

  defp block_html({:p, text}), do: "<p>#{inline(text)}</p>"

  defp block_html({:code, _lang, body}) do
    ~s(<pre class="overflow-x-auto rounded-lg border bg-muted p-4 text-sm leading-6 text-foreground"><code>) <>
      escape(body) <> "</code></pre>"
  end

  defp block_html({:ul, items}),
    do: ~s(<ul class="ms-6 list-disc space-y-2">) <> list_html(items) <> "</ul>"

  defp block_html({:ol, items}),
    do: ~s(<ol class="ms-6 list-decimal space-y-2">) <> list_html(items) <> "</ol>"

  defp block_html({:table, []}), do: ""

  defp block_html({:table, [head | rows]}) do
    th =
      Enum.map_join(
        head,
        "",
        &~s(<th class="px-3 py-2 text-start font-medium">#{inline(&1)}</th>)
      )

    trs =
      Enum.map_join(rows, "", fn row ->
        "<tr class=\"border-t\">" <>
          Enum.map_join(row, "", &~s(<td class="px-3 py-2 align-top">#{inline(&1)}</td>)) <>
          "</tr>"
      end)

    ~s(<div class="overflow-x-auto rounded-lg border"><table class="w-full text-sm">) <>
      ~s(<thead class="bg-muted/50"><tr>#{th}</tr></thead><tbody>#{trs}</tbody></table></div>)
  end

  defp list_html(items), do: Enum.map_join(items, "", &"<li>#{inline(&1)}</li>")

  @doc "One line of Markdown (code, bold, links) as safe inline HTML, without a paragraph."
  @spec inline_markdown(String.t()) :: Phoenix.HTML.safe()
  def inline_markdown(text) when is_binary(text), do: {:safe, inline(text)}

  defp inline(text) do
    text
    |> String.split("`")
    |> Enum.with_index()
    |> Enum.map_join(fn
      {part, i} when rem(i, 2) == 1 ->
        ~s(<code class="rounded-sm bg-muted px-1 py-0.5 font-mono text-[0.85em]">) <>
          escape(part) <> "</code>"

      {part, _} ->
        part |> escape() |> bold() |> links()
    end)
  end

  defp bold(html), do: Regex.replace(~r/\*\*(.+?)\*\*/, html, "<strong>\\1</strong>")

  defp links(html) do
    Regex.replace(~r/\[([^\]]+)\]\(([^)\s]+)\)/, html, fn whole, label, url ->
      if String.starts_with?(url, ["/", "#", "https://", "http://"]),
        do:
          ~s(<a class="font-medium text-link underline underline-offset-4" href="#{url}">#{label}</a>),
        else: whole
    end)
  end

  defp escape(text), do: text |> Phoenix.HTML.html_escape() |> Phoenix.HTML.safe_to_string()

  # ---------------------------------------------------------------------------
  # Code

  @doc "A block of source code."
  attr :code, :string, required: true
  attr :id, :string, default: nil
  attr :class, :any, default: nil

  def code_block(assigns) do
    ~H"""
    <pre
      id={@id}
      class={["overflow-x-auto rounded-lg border bg-muted p-4 text-sm leading-6", @class]}
    ><code>{@code}</code></pre>
    """
  end

  # ---------------------------------------------------------------------------
  # Attribute, slot and keyboard tables

  @doc """
  The attribute table of one function component, from its `__components__/0`
  entry (`attrs`, a list of maps with `name`, `type`, `required`, `opts`, `doc`).
  """
  attr :id, :string, required: true
  attr :attrs, :list, required: true

  def attr_table(assigns) do
    ~H"""
    <div class="overflow-x-auto rounded-lg border">
      <table id={@id} class="w-full text-sm">
        <thead class="bg-muted/50">
          <tr>
            <th class="px-3 py-2 text-start font-medium">{dgettext("docs", "Attribute")}</th>
            <th class="px-3 py-2 text-start font-medium">{dgettext("docs", "Type")}</th>
            <th class="px-3 py-2 text-start font-medium">{dgettext("docs", "Default")}</th>
            <th class="px-3 py-2 text-start font-medium">{dgettext("docs", "Description")}</th>
          </tr>
        </thead>
        <tbody>
          <tr :for={a <- @attrs} class="border-t" data-attr={a.name}>
            <td class="px-3 py-2 align-top font-mono text-xs">
              {a.name}<span
                :if={a.required}
                class="text-destructive"
                title={dgettext("docs", "Required")}
              >*</span>
            </td>
            <td class="px-3 py-2 align-top font-mono text-xs text-muted-foreground">
              {type_text(a.type)}<span :if={values = a.opts[:values]}> ({Enum.map_join(
                values,
                " | ",
                &inspect/1
              )})</span>
            </td>
            <td class="px-3 py-2 align-top font-mono text-xs text-muted-foreground">
              {default_text(a)}
            </td>
            <td class="px-3 py-2 align-top">{doc_text(a)}</td>
          </tr>
        </tbody>
      </table>
    </div>
    """
  end

  @doc "The slot table of one function component, from its `__components__/0` entry."
  attr :id, :string, required: true
  attr :slots, :list, required: true

  def slot_table(assigns) do
    ~H"""
    <div class="overflow-x-auto rounded-lg border">
      <table id={@id} class="w-full text-sm">
        <thead class="bg-muted/50">
          <tr>
            <th class="px-3 py-2 text-start font-medium">{dgettext("docs", "Slot")}</th>
            <th class="px-3 py-2 text-start font-medium">{dgettext("docs", "Attributes")}</th>
            <th class="px-3 py-2 text-start font-medium">{dgettext("docs", "Description")}</th>
          </tr>
        </thead>
        <tbody>
          <tr :for={s <- @slots} class="border-t" data-slot={s.name}>
            <td class="px-3 py-2 align-top font-mono text-xs">
              {s.name}<span
                :if={s.required}
                class="text-destructive"
                title={dgettext("docs", "Required")}
              >*</span>
            </td>
            <td class="px-3 py-2 align-top font-mono text-xs text-muted-foreground">
              {Enum.map_join(s[:attrs] || [], ", ", &to_string(&1.name))}
            </td>
            <td class="px-3 py-2 align-top">{doc_text(s)}</td>
          </tr>
        </tbody>
      </table>
    </div>
    """
  end

  defp type_text({:struct, mod}), do: inspect(mod)
  defp type_text(type), do: inspect(type)

  defp default_text(%{required: true}), do: "—"

  defp default_text(%{opts: opts}) do
    if Keyword.has_key?(opts, :default), do: inspect(opts[:default]), else: "—"
  end

  defp doc_text(%{doc: doc}) when is_binary(doc), do: render_markdown(doc)
  defp doc_text(_), do: ""

  @doc """
  The keyboard table parsed from a moduledoc's `## Keyboard` section
  (format in `CONVENTIONS.md`, section 5.4).
  """
  attr :keyboard, :map,
    required: true,
    doc: "%{pattern: String.t(), rows: [[key, action]], note: String.t() | nil}"

  def keyboard_table(assigns) do
    ~H"""
    <div id="keyboard" class="space-y-3">
      <p class="text-sm text-muted-foreground">
        {dgettext("docs", "Pattern")}:
        <span class="font-medium text-foreground">{inline_markdown(@keyboard.pattern)}</span>
      </p>
      <div :if={@keyboard.rows != []} class="overflow-x-auto rounded-lg border">
        <table class="w-full text-sm">
          <thead class="bg-muted/50">
            <tr>
              <th class="px-3 py-2 text-start font-medium">{dgettext("docs", "Key")}</th>
              <th class="px-3 py-2 text-start font-medium">{dgettext("docs", "Action")}</th>
            </tr>
          </thead>
          <tbody>
            <tr :for={[key, action] <- @keyboard.rows} class="border-t">
              <td class="px-3 py-2 align-top">{render_markdown(key)}</td>
              <td class="px-3 py-2 align-top">{render_markdown(action)}</td>
            </tr>
          </tbody>
        </table>
      </div>
      <p :if={@keyboard.note} class="text-sm">{inline_markdown(@keyboard.note)}</p>
    </div>
    """
  end

  @doc """
  Splits a moduledoc into its text without the `## Keyboard` section, and the
  parsed section (`nil` when there is none).
  """
  @spec split_keyboard(String.t() | nil) :: {String.t(), map() | nil}
  def split_keyboard(nil), do: {"", nil}

  def split_keyboard(doc) do
    case Regex.split(~r/^## Keyboard[ \t]*$/m, doc, parts: 2) do
      [only] ->
        {only, nil}

      [before, rest] ->
        {section, after_section} =
          case Regex.split(~r/^## /m, rest, parts: 2) do
            [section] -> {section, ""}
            [section, tail] -> {section, "## " <> tail}
          end

        {String.trim_trailing(before) <> "\n\n" <> after_section, parse_keyboard(section)}
    end
  end

  defp parse_keyboard(section) do
    lines =
      section |> String.split(~r/\r?\n/) |> Enum.map(&String.trim/1) |> Enum.reject(&(&1 == ""))

    {pattern, lines} =
      case lines do
        ["Pattern:" <> pattern | rest] -> {String.trim(pattern), rest}
        rest -> {"none", rest}
      end

    rows =
      case lines |> Enum.filter(&String.starts_with?(&1, "|")) |> table_rows() do
        [["Key", "Action"] | rows] -> Enum.filter(rows, &match?([_, _], &1))
        _ -> []
      end

    note = Enum.find(lines, &String.starts_with?(&1, "No keys of its own."))
    %{pattern: pattern, rows: rows, note: note}
  end

  # ---------------------------------------------------------------------------
  # Theme and language switches

  @doc """
  The theme switch. It toggles `.dark` and `data-theme` on `<html>` and stores
  the choice in `localStorage` (the script is in the root layout).
  """
  def theme_toggle(assigns) do
    ~H"""
    <button
      type="button"
      id="theme-toggle"
      class="inline-flex size-9 items-center justify-center rounded-md text-foreground hover:bg-accent hover:text-accent-foreground"
      phx-click={JS.dispatch("moja-docs:toggle-theme")}
      data-theme-toggle
    >
      <.lucide name="sun" class="hidden size-4 dark:block" />
      <.lucide name="moon" class="size-4 dark:hidden" />
      <span class="sr-only">{dgettext("docs", "Toggle theme")}</span>
    </button>
    """
  end

  @doc """
  The language switch: one link per locale to the current page with
  `?locale=…`, which the locale plug stores in the session.
  """
  attr :locale, :string, required: true
  attr :path, :string, default: "/"

  def language_switch(assigns) do
    assigns = assign(assigns, :options, [{"en", "English"}, {"sw", "Kiswahili"}])

    ~H"""
    <nav
      id="language-switch"
      aria-label={dgettext("docs", "Language")}
      class="inline-flex h-9 items-center gap-1 rounded-md border p-0.5"
    >
      <.lucide name="languages" class="ms-1.5 size-4 text-muted-foreground" />
      <a
        :for={{code, name} <- @options}
        href={@path <> "?locale=" <> code}
        lang={code}
        hreflang={code}
        aria-current={@locale == code && "true"}
        class={[
          "inline-flex h-7 items-center rounded-sm px-2 text-sm font-medium",
          if(@locale == code,
            do: "bg-secondary text-secondary-foreground",
            else: "text-muted-foreground hover:bg-accent hover:text-accent-foreground"
          )
        ]}
      >
        {name}
      </a>
    </nav>
    """
  end

  # ---------------------------------------------------------------------------
  # Icons (Lucide, ISC). The site chrome draws these few itself, so it does not
  # depend on the registry's icon component.

  @doc "A Lucide icon used by the site chrome."
  attr :name, :string, required: true, values: ~w(sun moon languages menu)
  attr :class, :any, default: "size-4"

  def lucide(assigns) do
    ~H"""
    <svg
      xmlns="http://www.w3.org/2000/svg"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      stroke-width="2"
      stroke-linecap="round"
      stroke-linejoin="round"
      aria-hidden="true"
      class={["shrink-0", @class]}
    >
      <%= case @name do %>
        <% "sun" -> %>
          <circle cx="12" cy="12" r="4" /><path d="M12 2v2" /><path d="M12 20v2" /><path d="m4.93 4.93 1.41 1.41" /><path d="m17.66 17.66 1.41 1.41" /><path d="M2 12h2" /><path d="M20 12h2" /><path d="m6.34 17.66-1.41 1.41" /><path d="m19.07 4.93-1.41 1.41" />
        <% "moon" -> %>
          <path d="M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z" />
        <% "languages" -> %>
          <path d="m5 8 6 6" /><path d="m4 14 6-6 2-3" /><path d="M2 5h12" /><path d="M7 2h1" /><path d="m22 22-5-10-5 10" /><path d="M14 18h6" />
        <% "menu" -> %>
          <path d="M4 12h16" /><path d="M4 18h16" /><path d="M4 6h16" />
      <% end %>
    </svg>
    """
  end
end
