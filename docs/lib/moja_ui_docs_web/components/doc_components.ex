defmodule MojaUIDocsWeb.DocComponents do
  @moduledoc """
  Building blocks of the docs pages: the page's frame (`doc_page/1`), a small
  Markdown renderer, coloured code (`source/1`), the attribute, slot and keyboard
  tables, the theme and language switches, and the few Lucide icons the site
  chrome draws itself.

  The renderer covers what moduledocs and the guide stubs use: headings,
  paragraphs, fenced and indented code, lists, tables, `code`, **bold** and links. The docs
  app has no Markdown dependency (`ex_doc` is not one of its dependencies).
  """
  use Phoenix.Component
  use Gettext, backend: MojaUIDocs.Gettext

  import MojaUI.CN, only: [cn: 1]
  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Icon, only: [icon: 1]

  alias MojaUI.Components.{CodeBlock, DropdownMenu, Kbd}
  alias MojaUIDocs.Highlight
  alias Phoenix.LiveView.JS

  # ---------------------------------------------------------------------------
  # Markdown

  @doc """
  Renders Markdown text. Code is coloured and has a copy button; `##` and `###`
  headings have ids and link to themselves (`toc/2` lists the same ids).
  """
  attr :text, :string, required: true
  attr :id, :string, default: "md", doc: "Prefix of the code blocks' ids."
  attr :class, :any, default: nil
  attr :demote, :boolean, default: false, doc: "Headings one level down, under a page's own."
  attr :prefix, :string, default: "", doc: "Put before the headings' ids."

  def markdown(assigns) do
    assigns = assign(assigns, :chunks, chunks(assigns))

    ~H"""
    <div class={["wrap-break-word", @class]}>
      <%= for {chunk, i} <- @chunks do %>
        <%= case chunk do %>
          <% {:code, lang, body} -> %>
            <.source id={"#{@id}-code-#{i}"} code={body} lang={lang} class="mt-5" />
          <% html -> %>
            {html}
        <% end %>
      <% end %>
    </div>
    """
  end

  defp chunks(%{text: text, demote: demote, prefix: prefix}) do
    text
    |> parse()
    |> with_ids(prefix)
    |> Enum.map(fn
      {:code, "", body} -> {:code, guess(body), body}
      {:code, _, _} = code -> code
      {:heading, level, title, id} -> {:safe, heading_html(level, title, id, demote)}
      block -> {:safe, block_html(block)}
    end)
    |> Enum.with_index()
  end

  # The language of a sample that does not say it, as in a moduledoc.
  defp guess(body) do
    cond do
      body =~ ~r/\A\s*</ -> "heex"
      body =~ ~r/^\s*(?:def|use|import|alias|config|\w+ = |@\w+ |\{:|\|>|%|\w+\()/m -> "elixir"
      true -> nil
    end
  end

  defp heading_html(1, title, _id, false), do: block_html({:heading, 1, title})

  defp heading_html(level, title, id, demote) do
    level = min(level + if(demote, do: 1, else: 0), 4)

    ~s(<h#{level} id="#{id}" class="#{heading_class(level)} mt-10 first:mt-0">) <>
      ~s(<a href="##{id}" class="underline-offset-4 hover:underline">#{inline(title)}</a></h#{level}>)
  end

  @doc "The `##` and `###` headings of a Markdown text, for \"On this page\"."
  @spec toc(String.t(), String.t()) :: [%{level: 2 | 3, id: String.t(), title: String.t()}]
  def toc(text, prefix \\ "") do
    for {:heading, level, title, id} <- text |> parse() |> with_ids(prefix), level in 2..3 do
      %{level: level, id: id, title: String.replace(title, ~r/`|\*\*|\]\([^)]*\)|\[/, "")}
    end
  end

  defp parse(text), do: text |> String.split(~r/\r?\n/) |> blocks([])

  # A heading said twice gets a number, as `usage-2`.
  defp with_ids(blocks, prefix) do
    {blocks, _seen} =
      Enum.map_reduce(blocks, %{}, fn
        {:heading, level, title}, seen ->
          slug = prefix <> slug(title)
          count = Map.get(seen, slug, 0) + 1
          id = if count == 1, do: slug, else: "#{slug}-#{count}"
          {{:heading, level, title, id}, Map.put(seen, slug, count)}

        block, seen ->
          {block, seen}
      end)

    blocks
  end

  defp slug(title) do
    title
    |> String.downcase()
    |> String.replace(~r/[^\p{L}\p{N}]+/u, "-")
    |> String.trim("-")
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

  defp heading_class(1), do: "scroll-m-20 text-3xl font-semibold tracking-tight"
  defp heading_class(2), do: "scroll-m-20 text-xl font-semibold tracking-tight"
  defp heading_class(3), do: "scroll-m-20 text-base font-semibold tracking-tight"
  defp heading_class(4), do: "scroll-m-20 text-sm font-semibold"

  defp block_html({:heading, level, text}),
    do: ~s(<h#{level} class="#{heading_class(level)}">#{inline(text)}</h#{level}>)

  defp block_html({:p, text}),
    do: ~s(<p class="mt-5 leading-7 first:mt-0">#{inline(text)}</p>)

  defp block_html({:code, _lang, body}) do
    ~s(<pre tabindex="0" class="overflow-x-auto rounded-lg border bg-muted p-4 text-sm leading-6 text-foreground"><code>) <>
      escape(body) <> "</code></pre>"
  end

  defp block_html({:ul, items}),
    do:
      ~s(<ul class="mt-5 ms-6 list-disc space-y-2 leading-7 first:mt-0">) <>
        list_html(items) <> "</ul>"

  defp block_html({:ol, items}),
    do:
      ~s(<ol class="mt-5 ms-6 list-decimal space-y-2 leading-7 first:mt-0">) <>
        list_html(items) <> "</ol>"

  defp block_html({:table, []}), do: ""

  defp block_html({:table, [head | rows]}) do
    th =
      Enum.map_join(
        head,
        "",
        &~s(<th class="py-2 pe-4 text-start font-medium">#{inline(&1)}</th>)
      )

    trs =
      Enum.map_join(rows, "", fn row ->
        "<tr class=\"border-t\">" <>
          Enum.map_join(row, "", &~s(<td class="py-2.5 pe-4 align-top">#{inline(&1)}</td>)) <>
          "</tr>"
      end)

    ~s(<div class="mt-5 overflow-x-auto" tabindex="0"><table class="w-full text-sm">) <>
      ~s(<thead><tr>#{th}</tr></thead><tbody>#{trs}</tbody></table></div>)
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
        ~s(<code class="rounded-xs bg-muted px-1 py-0.5 font-mono text-[0.85em]">) <>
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

  @doc """
  A block of source code: the registry's `code_block`, coloured on the server
  (`MojaUIDocs.Highlight`), with a copy button.
  """
  attr :code, :string, required: true
  attr :lang, :string, default: nil, doc: "`elixir`, `heex`, `bash`, `css`, `js`, `diff`…"

  attr :id, :string,
    default: nil,
    doc: "Defaults to a hash of the code. Give one when the same code is on the page twice."

  attr :title, :string, default: nil
  attr :line_numbers, :boolean, default: false
  attr :wrap, :boolean, default: false
  attr :max_lines, :integer, default: nil, doc: "The height, in lines. The rest scrolls."
  attr :class, :any, default: nil
  attr :rest, :global

  def source(assigns) do
    assigns =
      assign_new(assigns, :block_id, fn ->
        assigns.id || "source-#{:erlang.phash2({assigns.code, assigns.lang})}"
      end)

    ~H"""
    <CodeBlock.code_block
      id={@block_id}
      code={String.trim_trailing(@code)}
      language={@lang}
      title={@title}
      line_numbers={@line_numbers}
      wrap={@wrap}
      max_lines={@max_lines}
      highlight={&Highlight.lines/2}
      class={
        cn([
          # On a phone the code scrolls beside the copy button, not under it.
          is_nil(@title) &&
            "max-sm:[&>[data-slot=code-block-pre]]:me-12 max-sm:[&>[data-slot=code-block-pre]]:pe-2",
          @class
        ])
      }
      {@rest}
    />
    """
  end

  @doc "A block of source code with no colours. Use `source/1` where the language is known."
  attr :code, :string, required: true
  attr :id, :string, default: nil
  attr :class, :any, default: nil

  def code_block(assigns),
    do:
      source(
        assign(assigns, %{
          lang: nil,
          title: nil,
          line_numbers: false,
          wrap: false,
          max_lines: nil,
          rest: %{}
        })
      )

  # ---------------------------------------------------------------------------
  # The page: head, body, "On this page", previous and next

  @doc """
  One page of the docs: its title and description, the buttons beside them
  (copy the page, previous, next), the body, the links to the pages before and
  after it, and "On this page".

  `path` is the page's own address. The buttons follow from it
  (`MojaUIDocs.Nav`, `MojaUIDocs.Markdown`).
  """
  attr :id, :string, required: true
  attr :title, :string, required: true
  attr :description, :string, default: nil
  attr :path, :string, required: true
  attr :toc, :list, default: [], doc: "`[%{level: 2 | 3, id: id, title: title}]`"
  attr :wide, :boolean, default: false, doc: "The whole width, with no list on the right."
  attr :rest, :global
  slot :inner_block, required: true

  def doc_page(assigns) do
    {previous, next} = MojaUIDocs.Nav.neighbours(assigns.path)
    assigns = assign(assigns, previous: previous, next: next)

    ~H"""
    <%!-- The column of "On this page" has its width before it arrives, so the text does not move. --%>
    <div class={["min-w-0", !@wide && "xl:grid xl:grid-cols-[minmax(0,1fr)_14rem] xl:gap-10"]}>
      <article
        id={@id}
        class={[
          "mx-auto w-full min-w-0 pt-8 pb-16 lg:pt-10",
          if(@wide, do: "max-w-5xl", else: "max-w-160")
        ]}
        {@rest}
      >
        <header>
          <div class="flex items-start justify-between gap-4">
            <h1 class="min-w-0 scroll-m-20 text-3xl font-semibold tracking-tight wrap-break-word">
              {@title}
            </h1>
            <div class="flex shrink-0 items-center gap-2 pt-0.5">
              <.page_menu :if={MojaUIDocs.Markdown.page?(@path)} path={@path} />
              <.button
                :if={@previous}
                navigate={@previous.path}
                variant="secondary"
                size="icon-sm"
                label={dgettext("docs", "Previous page: %{title}", title: @previous.title)}
                title={@previous.title}
              >
                <.icon name="arrow-left" class="rtl:-scale-x-100" />
              </.button>
              <.button
                :if={@next}
                navigate={@next.path}
                variant="secondary"
                size="icon-sm"
                label={dgettext("docs", "Next page: %{title}", title: @next.title)}
                title={@next.title}
              >
                <.icon name="arrow-right" class="rtl:-scale-x-100" />
              </.button>
            </div>
          </div>
          <p
            :if={@description}
            id={"#{@id}-description"}
            class="mt-2 text-base text-balance text-muted-foreground"
          >
            {inline_markdown(@description)}
          </p>
        </header>

        <div class="mt-8">{render_slot(@inner_block)}</div>

        <nav
          :if={@previous || @next}
          aria-label={dgettext("docs", "Previous and next page")}
          class="mt-16 flex items-center justify-between gap-4"
        >
          <.button
            :if={@previous}
            navigate={@previous.path}
            variant="secondary"
            size="sm"
            class="min-w-0 shrink"
          >
            <.icon name="arrow-left" class="rtl:-scale-x-100" />
            <span class="truncate">{@previous.title}</span>
          </.button>
          <.button
            :if={@next}
            navigate={@next.path}
            variant="secondary"
            size="sm"
            class="ms-auto min-w-0 shrink"
          >
            <span class="truncate">{@next.title}</span>
            <.icon name="arrow-right" class="rtl:-scale-x-100" />
          </.button>
        </nav>
      </article>

      <aside :if={!@wide} class="hidden xl:block">
        <div class="sticky top-14 flex max-h-[calc(100svh-3.5rem)] flex-col gap-6 overflow-y-auto overscroll-contain py-10">
          <.toc_rail :if={@toc != []} entries={@toc} />
          <div class="rounded-xl border border-border/70 bg-muted/40 p-4 text-sm">
            <p class="font-semibold text-foreground">
              {dgettext("docs", "Build your theme")}
            </p>
            <p class="mt-1.5 text-xs leading-5 text-muted-foreground">
              {dgettext(
                "docs",
                "Pick colours, fonts and corners live, then copy one command into your Phoenix app."
              )}
            </p>
            <.button navigate="/themes" variant="outline" size="sm" class="mt-3 bg-background">
              {dgettext("docs", "Open Theme builder")}
            </.button>
          </div>
        </div>
      </aside>
    </div>
    """
  end

  @doc "\"Copy page\", with a menu: copy as Markdown, view as Markdown."
  attr :path, :string, required: true

  def page_menu(assigns) do
    assigns =
      assign(
        assigns,
        :markdown,
        MojaUIDocs.Markdown.path(assigns.path) <>
          "?locale=" <> Gettext.get_locale(MojaUIDocs.Gettext)
      )

    ~H"""
    <div
      id="copy-page"
      phx-hook=".CopyPage"
      phx-mounted={JS.ignore_attributes("data-copied")}
      data-markdown={@markdown}
      data-copied-text={dgettext("docs", "Page copied")}
      data-failed-text={dgettext("docs", "Could not copy the page")}
      class="group/copy hidden items-center rounded-md bg-secondary text-secondary-foreground sm:flex"
    >
      <.button variant="ghost" size="sm" class="rounded-e-none px-2.5" data-copy-page>
        <span class="inline-flex">
          <.icon name="copy" class="group-data-[copied=true]/copy:hidden" />
          <.icon name="check" class="hidden group-data-[copied=true]/copy:block" />
        </span>
        {dgettext("docs", "Copy page")}
      </.button>
      <span class="h-4 w-px bg-border" aria-hidden="true"></span>
      <DropdownMenu.dropdown_menu id="docs-page-menu">
        <DropdownMenu.dropdown_menu_trigger>
          <.button
            variant="ghost"
            size="icon-sm"
            class="w-7 rounded-s-none"
            label={dgettext("docs", "More ways to read this page")}
          >
            <.icon name="chevron-down" />
          </.button>
        </DropdownMenu.dropdown_menu_trigger>
        <DropdownMenu.dropdown_menu_content align="end">
          <DropdownMenu.dropdown_menu_item on_select={
            JS.dispatch("moja-docs:copy-page", to: "#copy-page")
          }>
            <.icon name="copy" /> {dgettext("docs", "Copy as Markdown")}
          </DropdownMenu.dropdown_menu_item>
          <DropdownMenu.dropdown_menu_item href={@markdown}>
            <.icon name="file-text" /> {dgettext("docs", "View as Markdown")}
          </DropdownMenu.dropdown_menu_item>
        </DropdownMenu.dropdown_menu_content>
      </DropdownMenu.dropdown_menu>
      <span id="copy-page-status" role="status" class="sr-only" phx-update="ignore"></span>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".CopyPage">
      // Copies the page's Markdown. The clipboard gets a promise of the text, so
      // the browser still counts the click when the answer has come.
      export default {
        mounted() {
          this.onClick = (e) => e.target.closest("[data-copy-page]") && this.copy();
          this.onCopy = () => this.copy();
          this.el.addEventListener("click", this.onClick);
          this.el.addEventListener("moja-docs:copy-page", this.onCopy);
        },
        destroyed() {
          clearTimeout(this.timer);
        },
        async copy() {
          const text = fetch(this.el.dataset.markdown).then((r) => {
            if (!r.ok) throw new Error(String(r.status));
            return r.text();
          });
          let ok = true;
          try {
            if (window.ClipboardItem) {
              const blob = text.then((t) => new Blob([t], { type: "text/plain" }));
              await navigator.clipboard.write([new ClipboardItem({ "text/plain": blob })]);
            } else await navigator.clipboard.writeText(await text);
          } catch (_) {
            ok = await text.then((t) => this.fallback(t)).catch(() => false);
          }
          const status = this.el.querySelector("[role=status]");
          status.textContent = "";
          requestAnimationFrame(() => {
            status.textContent = ok ? this.el.dataset.copiedText : this.el.dataset.failedText;
          });
          if (!ok) return;
          this.el.dataset.copied = "true";
          clearTimeout(this.timer);
          this.timer = setTimeout(() => delete this.el.dataset.copied, 2000);
        },
        // A page without the async clipboard (plain http, an old browser).
        fallback(text) {
          const area = document.createElement("textarea");
          area.value = text;
          area.style.cssText = "position:fixed;opacity:0";
          const focused = document.activeElement;
          document.body.appendChild(area);
          area.select();
          const ok = document.execCommand("copy");
          area.remove();
          focused?.focus({ preventScroll: true });
          return ok;
        },
      };
    </script>
    """
  end

  attr :entries, :list, required: true

  defp toc_rail(assigns) do
    ~H"""
    <nav
      id="toc"
      phx-hook=".Toc"
      aria-labelledby="toc-title"
      class="text-sm"
    >
      <h2 id="toc-title" class="mb-2 text-xs font-medium text-muted-foreground">
        {dgettext("docs", "On this page")}
      </h2>
      <ul
        id="toc-list"
        phx-update="ignore"
        class={[
          "[&_a]:block [&_a]:py-1 [&_a]:text-[0.8125rem] [&_a]:leading-5 [&_a]:text-muted-foreground",
          "[&_a]:transition-colors [&_a:hover]:text-foreground",
          "[&_a[aria-current]]:font-medium [&_a[aria-current]]:text-foreground [&_a[data-level='3']]:ps-4"
        ]}
      >
        <li :for={entry <- @entries} data-edition={entry[:edition]}>
          <a href={"#" <> entry.id} data-level={entry.level}>{entry.title}</a>
        </li>
      </ul>
    </nav>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Toc">
      // Marks the section that is being read: the last heading above a line near
      // the top of the window, or the last one of all at the end of the page.
      export default {
        mounted() {
          this.links = [...this.el.querySelectorAll("a[href^='#']")];
          this.follow = () => {
            if (this.frame) return;
            this.frame = requestAnimationFrame(() => {
              this.frame = null;
              this.mark();
            });
          };
          window.addEventListener("scroll", this.follow, { passive: true });
          window.addEventListener("resize", this.follow);
          window.addEventListener("moja-docs:code", this.follow);
          this.mark();
        },
        destroyed() {
          cancelAnimationFrame(this.frame);
          window.removeEventListener("scroll", this.follow);
          window.removeEventListener("resize", this.follow);
          window.removeEventListener("moja-docs:code", this.follow);
        },
        mark() {
          const root = document.documentElement;
          const end = root.scrollHeight - root.clientHeight - window.scrollY < 4;
          let current = null;
          for (const link of this.links) {
            const target = document.getElementById(decodeURIComponent(link.hash.slice(1)));
            if (!target?.getClientRects().length) continue; // not there, or of the other edition
            const top = target.getBoundingClientRect().top;
            if (top <= 120 || (end && window.scrollY > 0 && top < root.clientHeight)) current = link;
          }
          if (current === this.current) return;
          this.current?.removeAttribute("aria-current");
          current?.setAttribute("aria-current", "location");
          this.current = current;
          if (!current) return;
          const box = this.el.getBoundingClientRect();
          const at = current.getBoundingClientRect();
          if (at.top < box.top + 48) this.el.scrollTop += at.top - box.top - 48;
          else if (at.bottom > box.bottom - 48) this.el.scrollTop += at.bottom - box.bottom + 48;
        },
      };
    </script>
    """
  end

  @doc "A section heading that links to itself."
  attr :id, :string, default: nil, doc: "Leave it out when the element around it has the id."
  attr :to, :string, required: true, doc: "The id the heading links to."
  attr :level, :integer, default: 2, values: [2, 3]
  attr :class, :any, default: nil
  slot :inner_block, required: true

  def section_heading(assigns) do
    ~H"""
    <.dynamic_tag
      tag_name={"h#{@level}"}
      id={@id}
      class={
        cn([
          "scroll-m-20 font-semibold tracking-tight",
          if(@level == 2, do: "text-xl", else: "text-base"),
          @class
        ])
      }
    >
      <a href={"#" <> @to} class="underline-offset-4 hover:underline">{render_slot(@inner_block)}</a>
    </.dynamic_tag>
    """
  end

  # ---------------------------------------------------------------------------
  # Attribute, slot and keyboard tables. On a phone each row is a small entry:
  # the name and the type on one line, the text under them. The roles keep it a
  # table for a screen reader when the display changes.

  @table "w-full text-sm max-sm:block"
  @head "border-b max-sm:sr-only [&_th]:py-2 [&_th]:pe-4 [&_th]:text-start [&_th]:font-medium"
  @row "border-b last:border-b-0 max-sm:flex max-sm:flex-wrap max-sm:gap-x-3 max-sm:py-3"
  @cell "py-2.5 pe-4 align-top max-sm:p-0"
  @name "py-2.5 pe-4 align-top font-mono text-[0.8125rem] font-medium max-sm:p-0"
  @text "py-2.5 align-top leading-6 [&_p]:leading-6 max-sm:w-full max-sm:p-0 max-sm:pt-1"

  @doc """
  The attribute table of one function component, from its `__components__/0`
  entry (`attrs`, a list of maps with `name`, `type`, `required`, `opts`, `doc`).
  """
  attr :id, :string, required: true
  attr :attrs, :list, required: true

  def attr_table(assigns) do
    assigns =
      assign(assigns,
        table: @table,
        head: @head,
        row: @row,
        name: @name,
        cell: @cell,
        text: @text
      )

    ~H"""
    <table id={@id} role="table" class={@table}>
      <thead role="rowgroup" class={@head}>
        <tr role="row">
          <th role="columnheader" class="w-[22%]">{dgettext("docs", "Attribute")}</th>
          <th role="columnheader" class="w-[24%]">{dgettext("docs", "Type")}</th>
          <th role="columnheader" class="w-[16%]">{dgettext("docs", "Default")}</th>
          <th role="columnheader">{dgettext("docs", "Description")}</th>
        </tr>
      </thead>
      <tbody role="rowgroup" class="max-sm:block">
        <tr :for={a <- @attrs} role="row" class={@row} data-attr={a.name}>
          <td role="cell" class={@name}><.name_of entry={a} /></td>
          <td role="cell" class={[@cell, "font-mono text-xs leading-5 text-muted-foreground"]}>
            {type_text(a)}
          </td>
          <td
            role="cell"
            class={[
              @cell,
              "font-mono text-xs leading-5 text-muted-foreground ",
              default_text(a) == "—" && "max-sm:hidden"
            ]}
          >
            {default_text(a)}
          </td>
          <td role="cell" class={@text}>{doc_text(a)}</td>
        </tr>
      </tbody>
    </table>
    """
  end

  @doc "The slot table of one function component, from its `__components__/0` entry."
  attr :id, :string, required: true
  attr :slots, :list, required: true

  def slot_table(assigns) do
    assigns =
      assign(assigns,
        table: @table,
        head: @head,
        row: @row,
        name: @name,
        cell: @cell,
        text: @text
      )

    ~H"""
    <table id={@id} role="table" class={@table}>
      <thead role="rowgroup" class={@head}>
        <tr role="row">
          <th role="columnheader" class="w-[22%]">{dgettext("docs", "Slot")}</th>
          <th role="columnheader" class="w-[40%]">{dgettext("docs", "Attributes")}</th>
          <th role="columnheader">{dgettext("docs", "Description")}</th>
        </tr>
      </thead>
      <tbody role="rowgroup" class="max-sm:block">
        <tr :for={s <- @slots} role="row" class={@row} data-slot={s.name}>
          <td role="cell" class={@name}><.name_of entry={s} /></td>
          <td role="cell" class={[@cell, "font-mono text-xs leading-5 text-muted-foreground"]}>
            {Enum.map_join(s[:attrs] || [], ", ", &to_string(&1.name))}
          </td>
          <td role="cell" class={@text}>{doc_text(s)}</td>
        </tr>
      </tbody>
    </table>
    """
  end

  @doc "The fields of a Go struct, each with `name`, `type` and `doc`."
  attr :id, :string, required: true
  attr :fields, :list, required: true

  def field_table(assigns) do
    assigns =
      assign(assigns,
        table: @table,
        head: @head,
        row: @row,
        name: @name,
        cell: @cell,
        text: @text
      )

    ~H"""
    <table id={@id} role="table" class={@table}>
      <thead role="rowgroup" class={@head}>
        <tr role="row">
          <th role="columnheader" class="w-[26%]">{dgettext("docs", "Field")}</th>
          <th role="columnheader" class="w-[28%]">{dgettext("docs", "Type")}</th>
          <th role="columnheader">{dgettext("docs", "Description")}</th>
        </tr>
      </thead>
      <tbody role="rowgroup" class="max-sm:block">
        <tr :for={f <- @fields} role="row" class={@row} data-field={f.name}>
          <td role="cell" class={[@name, "wrap-anywhere"]}>{f.name}</td>
          <td
            role="cell"
            class={[@cell, "font-mono text-xs leading-5 wrap-anywhere text-muted-foreground"]}
          >
            {f.type}
          </td>
          <td role="cell" class={@text}>{doc_text(f)}</td>
        </tr>
      </tbody>
    </table>
    """
  end

  attr :entry, :map, required: true

  defp name_of(assigns) do
    ~H"""
    <span class="wrap-anywhere">{@entry.name}</span><span
      :if={@entry.required}
      class="text-destructive"
      title={dgettext("docs", "Required")}
    ><span aria-hidden="true">*</span><span class="sr-only">{dgettext("docs", "Required")}</span></span>
    """
  end

  @doc "The type of an attribute, or the values it takes."
  @spec type_text(map()) :: String.t()
  def type_text(%{type: type, opts: opts}) do
    case opts[:values] do
      nil -> type_name(type)
      values -> Enum.map_join(values, " | ", &inspect/1)
    end
  end

  defp type_name({:struct, mod}), do: inspect(mod)
  defp type_name({:fun, arity}), do: "fun/#{arity}"
  defp type_name(type), do: to_string(type)

  @doc "The default of an attribute, or a dash."
  @spec default_text(map()) :: String.t()
  def default_text(%{required: true}), do: "—"

  def default_text(%{opts: opts}) do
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
    assigns = assign(assigns, head: @head)

    ~H"""
    <div class="space-y-3">
      <p class="text-sm text-muted-foreground">
        {dgettext("docs", "Pattern")}:
        <span class="font-medium text-foreground">{inline_markdown(@keyboard.pattern)}</span>
      </p>
      <table :if={@keyboard.rows != []} class="w-full text-sm">
        <thead class={@head}>
          <tr>
            <th class="w-2/5">{dgettext("docs", "Key")}</th>
            <th>{dgettext("docs", "Action")}</th>
          </tr>
        </thead>
        <tbody>
          <tr :for={[key, action] <- @keyboard.rows} class="border-b last:border-b-0">
            <td class="py-2.5 pe-4 align-top leading-7">{keys(key)}</td>
            <td class="py-2.5 align-top leading-6 wrap-anywhere">{inline_markdown(action)}</td>
          </tr>
        </tbody>
      </table>
      <p :if={@keyboard.note} class="text-sm leading-6">{inline_markdown(@keyboard.note)}</p>
    </div>
    """
  end

  # A key in backticks is drawn as a key.
  defp keys(text) do
    parts =
      text
      |> String.split("`")
      |> Enum.with_index()
      |> Enum.map(fn {part, i} -> {rem(i, 2) == 1, part} end)

    assigns = %{parts: parts}

    ~H"""
    <%= for {key?, part} <- @parts do %>
      <Kbd.kbd :if={key?}>{part}</Kbd.kbd><span :if={!key?}>{part}</span>
    <% end %>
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
  Which code the pages show: LiveView or Go. The choice is an attribute of
  `<html>`, kept in `localStorage` (the script is in the root layout), and the
  stylesheet hides what has `data-edition` of the other one.
  """
  attr :id, :string, required: true
  attr :class, :any, default: nil

  def code_switch(assigns) do
    ~H"""
    <div
      id={@id}
      role="group"
      aria-label={dgettext("docs", "Code for")}
      phx-hook=".CodeSwitch"
      data-code-switch
      class={[
        "flex h-9 w-fit items-center gap-0.5 rounded-lg bg-muted p-[3px] text-muted-foreground",
        @class
      ]}
    >
      <button
        :for={{edition, name} <- [{"liveview", "LiveView"}, {"go", "Go"}]}
        type="button"
        data-choice={edition}
        aria-pressed={to_string(edition == "liveview")}
        phx-click={JS.dispatch("moja-docs:choose-code", detail: %{code: edition})}
        class="inline-flex h-full items-center rounded-md px-3 text-sm font-medium hover:text-foreground"
      >
        {name}
      </button>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".CodeSwitch">
      // The server does not know the choice: what is pressed is set here.
      export default {
        mounted() {
          this.show = () => {
            const code = document.documentElement.dataset.code || "liveview";
            for (const button of this.el.querySelectorAll("button"))
              this.js().setAttribute(button, "aria-pressed", String(button.dataset.choice === code));
          };
          window.addEventListener("moja-docs:code", this.show);
          this.show();
        },
        updated() {
          this.show();
        },
        destroyed() {
          window.removeEventListener("moja-docs:code", this.show);
        },
      };
    </script>
    """
  end

  @doc """
  The language switch: one link per locale to the current page with
  `?locale=…`, which the locale plug stores in the session.
  """
  attr :locale, :string, required: true
  attr :path, :string, default: "/"

  def language_switch(assigns) do
    assigns = assign(assigns, :options, languages())

    ~H"""
    <nav id="language-switch" aria-label={dgettext("docs", "Language")} class="flex">
      <DropdownMenu.dropdown_menu id="language-menu">
        <DropdownMenu.dropdown_menu_trigger>
          <.button
            variant="ghost"
            size="sm"
            class="gap-1.5 px-2 uppercase"
          >
            <.lucide name="languages" class="size-4" />
            <span class="sr-only">{dgettext("docs", "Language")}: {language_name(@locale)}</span>
            <span class="text-xs">{@locale}</span>
          </.button>
        </DropdownMenu.dropdown_menu_trigger>
        <DropdownMenu.dropdown_menu_content align="end">
          <DropdownMenu.dropdown_menu_item
            :for={{code, name} <- @options}
            href={@path <> "?locale=" <> code}
            lang={code}
            aria-current={@locale == code && "true"}
          >
            {name}
            <.icon name="check" class={cn(["ms-auto", @locale != code && "invisible"])} />
          </DropdownMenu.dropdown_menu_item>
        </DropdownMenu.dropdown_menu_content>
      </DropdownMenu.dropdown_menu>
    </nav>
    """
  end

  @doc "The site's languages, `[{code, name}]`."
  def languages, do: [{"en", "English"}, {"sw", "Kiswahili"}]

  defp language_name(code), do: languages() |> List.keyfind(code, 0, {code, code}) |> elem(1)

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
