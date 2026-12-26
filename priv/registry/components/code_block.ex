defmodule MojaUI.Components.CodeBlock do
  @moduledoc """
  A block of code with an optional title, line numbers and a copy button.

  Markup plus a colocated hook (`phx-hook=".CodeBlock"`) for the copy
  and "Show more" buttons, no UI SDK. The shape is shadcn's code block: a quiet
  grey surface without a border, the title and the buttons on one line above
  the code.

      <.code_block id="install" code={@code} language="elixir" title="mix.exs" line_numbers />

  The code is always escaped. It is rendered as text, never as HTML, with or
  without colours. It always runs from left to right, also in a right-to-left
  page.

  ## Colours

  Colours come from the server, so no JavaScript highlighter is bundled. Pass
  lines that are ready, each a list of `{class, text}` tokens (`class` may be
  `nil`), as `lines`:

      <.code_block id="c" code={@code} lines={[[{"text-info", "def"}, {nil, " run"}]]} />

  or a function that makes them, as `highlight`; it receives the code and the
  language:

      highlight = fn code, "elixir" ->
        for line <- String.split(code, "\n") do
          [{nil, line}]
        end
      end

  The component escapes every token's text, and puts the class on a `<span>`
  (as an attribute value, escaped too), so a highlighter cannot inject markup.
  The line count of the result does not have to match the code.

  ## Lines

  - `line_numbers` numbers them, from `start_line`.
  - `highlight_lines` marks some, by the number shown: `[2, 6..10]`.
  - `diff` reads the first character of each line: `+` added, `-` removed, a
    space neither. The character becomes a mark beside the line. The copy
    button then copies the new version: no marks and no removed lines.
  - `wrap` breaks long lines instead of scrolling sideways.
  - `max_lines` caps the height; the rest scrolls. With `expandable` a "Show
    more" button opens it instead. It stays open through server updates.

  ## Text that streams in

  While `streaming` is set the block has a caret at its end and `aria-busy`,
  and a block with `max_lines` follows the text down, unless the reader has
  scrolled up. Append to `code` as the text comes: only the lines that changed
  are sent to the page.

  The copy button copies `code`, not the numbers or the title. It then
  shows a check mark for two seconds, and a visually hidden `role="status"`
  region says "Code copied" (or "Could not copy"), in the language of the
  page, so a screen reader announces it.

  The code scrolls sideways when it is wider than the block. The scrolling
  area takes focus, so a keyboard can reach it.

  ## Keyboard

  Pattern: none

  No keys of its own. `Tab` reaches the copy button, then the code (which
  scrolls with the arrow keys), then "Show more"; `Enter` or `Space` presses a
  button.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "code_block"

  attr :id, :string, required: true, doc: "The block's id; the hook needs it."
  attr :code, :string, required: true, doc: "The code, as plain text."
  attr :language, :string, default: nil, doc: "Shown beside the title and given to `highlight`."
  attr :title, :string, default: nil, doc: "A name for the block, such as a file name."
  attr :icon, :string, default: nil, doc: "A Lucide icon before the title, such as `terminal`."
  attr :line_numbers, :boolean, default: false, doc: "Numbers the lines. They are not copied."
  attr :start_line, :integer, default: 1, doc: "The number of the first line."

  attr :highlight_lines, :list,
    default: [],
    doc: "The lines to mark, by the number shown: numbers and ranges, `[2, 6..10]`."

  attr :diff, :boolean,
    default: false,
    doc: "Reads `+`, `-` or a space at the start of each line as added, removed or neither."

  attr :wrap, :boolean, default: false, doc: "Breaks long lines instead of scrolling sideways."

  attr :max_lines, :integer,
    default: nil,
    doc: "The height, in lines. The rest scrolls, or waits behind `expandable`."

  attr :expandable, :boolean,
    default: false,
    doc: "With `max_lines`: a \"Show more\" button instead of scrolling."

  attr :streaming, :boolean,
    default: false,
    doc: "The text is still coming in: a caret, `aria-busy`, and the end stays in view."

  attr :size, :string, default: "default", values: ~w(default sm), doc: "`sm` for a side panel."

  attr :variant, :string,
    default: "default",
    values: ~w(default destructive),
    doc: "`destructive` for errors and output that failed."

  attr :lines, :list,
    default: nil,
    doc: "Lines that are already coloured: `[[{class | nil, text}]]`. Every token is escaped."

  attr :highlight, :any,
    default: nil,
    doc:
      "`fn code, language -> [[{class | nil, text}]] end`. Run on the server. " <>
        "Every token is escaped."

  attr :copy, :boolean, default: true, doc: "Show the copy button."

  attr :copy_label, :string,
    default: nil,
    doc: "The copy button's name. Defaults to the translated \"Copy code\"."

  attr :copied_text, :string,
    default: nil,
    doc: "Announced after a copy. Defaults to the translated \"Code copied\"."

  attr :failed_text, :string,
    default: nil,
    doc: "Announced when the copy fails. Defaults to the translated \"Could not copy\"."

  attr :more_label, :string,
    default: nil,
    doc: "The button that opens the block. Defaults to the translated \"Show more\"."

  attr :less_label, :string,
    default: nil,
    doc: "The button that closes it again. Defaults to the translated \"Show less\"."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :actions, doc: "Buttons before the copy button."
  slot :footer, doc: "Content below the code."

  @doc "The code block."
  def code_block(assigns) do
    {lines, copied} = lines(assigns)
    header? = assigns.title != nil or assigns.actions != []
    last = assigns.start_line + max(length(lines), 1) - 1

    assigns =
      assigns
      |> assign(:rows, rows(assigns, lines, last, line_class(assigns, header?)))
      |> assign(:copied_code, copied)
      |> assign(:header?, header?)
      |> assign(:gutter, last |> Integer.to_string() |> String.length() |> max(2))
      |> assign(:capped?, assigns.max_lines != nil)
      |> assign(:more?, assigns.expandable and length(lines) > (assigns.max_lines || last))
      |> assign(:copy_label, assigns.copy_label || dgettext("moja_ui", "Copy code"))
      |> assign(:copied_text, assigns.copied_text || dgettext("moja_ui", "Code copied"))
      |> assign(:failed_text, assigns.failed_text || dgettext("moja_ui", "Could not copy"))
      |> assign(:more_label, assigns.more_label || dgettext("moja_ui", "Show more"))
      |> assign(:less_label, assigns.less_label || dgettext("moja_ui", "Show less"))

    ~H"""
    <figure
      id={@id}
      phx-hook=".CodeBlock"
      phx-mounted={JS.ignore_attributes(["data-copied", "data-expanded", "data-more-end"])}
      data-slot="code-block"
      data-copied-text={@copied_text}
      data-failed-text={@failed_text}
      aria-busy={@streaming && "true"}
      class={
        cn([
          "group/code-block relative m-0 min-w-0 overflow-hidden rounded-lg bg-muted/60 " <>
            "text-foreground",
          @variant == "destructive" &&
            "border border-destructive/25 bg-destructive/3 text-destructive",
          @class
        ])
      }
      {@rest}
    >
      <figcaption
        :if={@header?}
        data-slot="code-block-header"
        class={[
          "flex items-center gap-2 ps-4 pe-2 font-medium",
          if(@size == "sm", do: "h-8 text-xs", else: "h-10 text-sm")
        ]}
      >
        <.icon :if={@icon} name={@icon} class="size-4 shrink-0" />
        <span class="min-w-0 flex-1 truncate">{@title}</span>
        <span :if={@language} class="text-xs font-normal text-muted-foreground">{@language}</span>
        <div class="flex items-center gap-0.5">
          {render_slot(@actions)}
          <.copy_button :if={@copy} code={@copied_code} label={@copy_label} />
        </div>
      </figcaption>
      <.copy_button
        :if={@copy and not @header?}
        code={@copied_code}
        label={@copy_label}
        class={["absolute end-2 z-10 bg-muted", if(@size == "sm", do: "top-1.5", else: "top-3")]}
      />
      <pre
        id={"#{@id}-code"}
        dir="ltr"
        data-slot="code-block-pre"
        tabindex="0"
        style={@capped? && "--max-lines: #{@max_lines}"}
        class={
          [
            "m-0 overflow-x-auto bg-transparent font-mono outline-none " <>
              "focus-visible:ring-[1.5px] focus-visible:ring-inset focus-visible:ring-ring",
            if(@size == "sm", do: "py-2.5 text-xs leading-5", else: "py-4 text-sm leading-6"),
            @header? && "pt-0",
            @capped? && "max-h-[calc(var(--max-lines)*1lh+1rem)]",
            @capped? && !@expandable && "overflow-y-auto",
            @capped? && @expandable &&
              "overflow-y-hidden group-data-[expanded=true]/code-block:max-h-none",
            # Lines go on past the edge: they fade out there, until scrolled to their end.
            "group-data-more-end/code-block:mask-r-from-[calc(100%-2.5rem)]",
            @more? &&
              "mask-b-from-60% group-data-[expanded=true]/code-block:mask-b-from-100%"
          ]
        }
      ><code
          data-slot="code-block-code"
          data-line-numbers={@line_numbers && "true"}
          data-language={@language}
          style={"--gutter: #{@gutter}ch; counter-reset: line #{@start_line - 1}"}
          class={[
            "block min-w-full",
            if(@wrap, do: "whitespace-pre-wrap [overflow-wrap:anywhere]", else: "w-max")
          ]}
        ><span
            :for={row <- @rows}
            data-slot="code-block-line"
            data-variant={row.variant}
            class={row.class}
          ><span :for={{token_class, text} <- row.tokens} class={token_class}>{text}</span><span
              :if={row.caret?}
              data-slot="code-block-caret"
              aria-hidden="true"
              class="ms-0.5 inline-block h-[1.1em] w-[0.5em] animate-pulse bg-current align-text-bottom motion-reduce:animate-none"
            ></span>{"\n"}</span></code></pre>
      <div
        :if={@more? or @footer != []}
        data-slot="code-block-footer"
        class="flex items-center justify-center gap-2 px-4 pb-2"
      >
        {render_slot(@footer)}
        <.button
          :if={@more?}
          id={"#{@id}-more"}
          variant="ghost"
          size="xs"
          class="text-muted-foreground"
          aria-expanded="false"
          aria-controls={"#{@id}-code"}
          phx-mounted={JS.ignore_attributes("aria-expanded")}
          data-code-block-more
        >
          <.icon
            name="chevron-down"
            class="transition-transform group-data-[expanded=true]/code-block:rotate-180 motion-reduce:transition-none"
          />
          <span class="group-data-[expanded=true]/code-block:hidden">{@more_label}</span>
          <span class="hidden group-data-[expanded=true]/code-block:inline">{@less_label}</span>
        </.button>
      </div>
      <span
        data-slot="code-block-status"
        role="status"
        aria-live="polite"
        class="sr-only"
        phx-update="ignore"
        id={"#{@id}-status"}
      ></span>
    </figure>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".CodeBlock">
      // Copies the button's `data-code` (or, while text streams in, what the page
      // shows) to the clipboard, shows a check mark
      // for two seconds and says so in the status region (aria-live), in the
      // words the server put on the figure.
      export default {
        mounted() {
          this.timer = null;
          this.pre = () => this.el.querySelector('[data-slot="code-block-pre"]');
          this.onClick = (e) => {
            const more = e.target.closest("[data-code-block-more]");
            if (more && this.el.contains(more)) return this.expand(more);
            const btn = e.target.closest("[data-code-block-copy]");
            if (!btn || !this.el.contains(btn)) return;
            this.copy(btn);
          };
          this.el.addEventListener("click", this.onClick);
          // A scroll does not bubble, but it is seen on its way down.
          this.el.addEventListener("scroll", () => this.edge(), { capture: true, passive: true });
          this.sizes = new ResizeObserver(() => this.edge());
          this.sizes.observe(this.pre());
          this.follow = true;
          this.updated();
        },

        // Text that streams in keeps its end in view, unless the reader has
        // scrolled away from it.
        beforeUpdate() {
          const pre = this.pre();
          this.streamed = this.el.getAttribute("aria-busy") === "true";
          this.follow = pre.scrollHeight - pre.scrollTop - pre.clientHeight < 8;
        },

        updated() {
          const pre = this.pre();
          // The last addition arrives together with the end of `streaming`.
          if (this.follow && (this.streamed || this.el.getAttribute("aria-busy") === "true"))
            pre.scrollTop = pre.scrollHeight;
          this.edge();
        },

        // Whether a line goes on past the right edge (code reads left to right).
        edge() {
          const pre = this.pre();
          this.el.toggleAttribute(
            "data-more-end",
            pre.scrollWidth - pre.clientWidth - pre.scrollLeft > 1,
          );
        },

        expand(more) {
          const open = this.el.dataset.expanded !== "true";
          this.el.dataset.expanded = String(open);
          more.setAttribute("aria-expanded", String(open));
          // Closed again from far down: back to where the block is.
          if (!open && this.el.getBoundingClientRect().top < 0)
            this.el.scrollIntoView({ block: "nearest" });
        },

        destroyed() {
          this.el.removeEventListener("click", this.onClick);
          this.sizes.disconnect();
          clearTimeout(this.timer);
        },

        async copy(btn) {
          const code = btn.dataset.code ?? this.shown();
          let ok = false;
          try {
            await navigator.clipboard.writeText(code);
            ok = true;
          } catch (_) {
            ok = this.fallback(code);
          }
          this.say(ok ? this.el.dataset.copiedText : this.el.dataset.failedText);
          if (!ok) return;
          this.el.dataset.copied = "true";
          clearTimeout(this.timer);
          this.timer = setTimeout(() => {
            delete this.el.dataset.copied;
          }, 2000);
        },

        // The code on the page, without the line break after its last line.
        shown() {
          const code = this.el.querySelector('[data-slot="code-block-code"]');
          return [...code.children]
            .filter((line) => line.dataset.variant !== "removed")
            .map((line) => line.textContent)
            .join("")
            .replace(/\n$/, "");
        },

        // A page without the async clipboard (plain http, an old browser).
        fallback(code) {
          const area = document.createElement("textarea");
          area.value = code;
          area.setAttribute("readonly", "");
          area.style.position = "fixed";
          area.style.opacity = "0";
          // Inside the block, so a modal dialog around it does not refuse the focus.
          const focused = document.activeElement;
          this.el.appendChild(area);
          area.select();
          let ok = false;
          try {
            ok = document.execCommand("copy");
          } catch (_) {}
          area.remove();
          focused?.focus({ preventScroll: true });
          return ok;
        },

        // Clearing first makes the same message announce again on a second copy.
        say(text) {
          const status = this.el.querySelector('[data-slot="code-block-status"]');
          if (!status) return;
          status.textContent = "";
          requestAnimationFrame(() => {
            status.textContent = text;
          });
        },
      };
    </script>
    """
  end

  # A row holds all that its line shows, so that LiveView can compare it with the
  # row before and send only the lines that changed.
  defp rows(assigns, lines, last, class) do
    for {{variant, tokens}, number} <- Enum.with_index(lines, assigns.start_line) do
      %{
        variant: variant || if(marked?(assigns.highlight_lines, number), do: "highlighted"),
        tokens: tokens,
        class: class,
        caret?: assigns.streaming and number == last
      }
    end
  end

  defp line_class(assigns, header?) do
    [
      "relative block min-h-lh pe-4 [counter-increment:line] " <>
        "data-[variant=highlighted]:bg-foreground/7 " <>
        "data-[variant=added]:bg-success/15 data-[variant=removed]:bg-destructive/15",
      cond do
        assigns.line_numbers and assigns.diff ->
          "ps-[calc(var(--gutter)+2.5rem)] before:start-6"

        assigns.line_numbers ->
          "ps-[calc(var(--gutter)+1.75rem)] before:start-4"

        assigns.diff ->
          "ps-7"

        true ->
          "ps-4"
      end,
      assigns.copy && !header? && "pe-12",
      assigns.line_numbers &&
        "before:absolute before:w-(--gutter) before:text-end " <>
          "before:text-muted-foreground before:select-none before:content-[counter(line)]",
      assigns.diff &&
        "after:absolute after:start-2 after:top-0 after:select-none " <>
          "data-[variant=added]:after:content-['+'] " <>
          "data-[variant=removed]:after:content-['-']"
    ]
    |> cn()
  end

  defp marked?(marks, number) do
    Enum.any?(marks, fn
      %Range{} = range -> number in range
      mark -> mark == number
    end)
  end

  # The lines as `{variant, tokens}`, and what the copy button copies. A text
  # that streams in is copied from the page: a copy of it in an attribute would
  # be sent whole with every addition.
  defp lines(%{code: code, diff: diff?} = assigns) do
    tokens =
      cond do
        assigns.lines -> assigns.lines
        is_function(assigns.highlight, 2) -> assigns.highlight.(code, assigns.language)
        true -> code |> String.split(["\r\n", "\n"]) |> Enum.map(&[{nil, &1}])
      end

    copied =
      cond do
        assigns.streaming -> nil
        diff? -> code |> String.split(["\r\n", "\n"]) |> new_version()
        true -> code
      end

    {Enum.map(tokens, &if(diff?, do: diff_line(&1), else: {nil, &1})), copied}
  end

  defp new_version(lines) do
    for line <- lines, not String.starts_with?(line, "-") do
      String.replace(line, ~r/^[+ ]/, "")
    end
    |> Enum.join("\n")
  end

  defp diff_line([{class, "+" <> text} | rest]), do: {"added", [{class, text} | rest]}
  defp diff_line([{class, "-" <> text} | rest]), do: {"removed", [{class, text} | rest]}
  defp diff_line([{class, " " <> text} | rest]), do: {nil, [{class, text} | rest]}
  defp diff_line([{_class, ""} | rest]) when rest != [], do: diff_line(rest)
  defp diff_line(line), do: {nil, line}

  attr :code, :string, default: nil
  attr :label, :string, required: true
  attr :class, :any, default: nil

  defp copy_button(assigns) do
    ~H"""
    <.button
      variant="ghost"
      size="icon-xs"
      label={@label}
      class={@class}
      data-code-block-copy
      data-code={@code}
    >
      <.icon name="copy" class="group-data-[copied=true]/code-block:hidden" />
      <.icon name="check" class="hidden group-data-[copied=true]/code-block:block" />
    </.button>
    """
  end
end
