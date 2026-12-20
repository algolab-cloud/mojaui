defmodule MojaUI.Components.CodeBlock do
  @moduledoc """
  A block of code with an optional title, line numbers and a copy button.

  Class B: markup plus a colocated hook (`phx-hook=".CodeBlock"`) for the copy
  button, no UI SDK. shadcn has no registry item for it; the shape follows the
  rules of this library (a `rounded-lg` bordered surface, `bg-muted/50` bar).

      <.code_block id="install" code={@code} language="elixir" title="mix.exs" line_numbers />

  The code is always escaped. It is rendered as text, never as HTML, with or
  without a highlighter.

  `highlight` is an optional function the host passes in, so highlighting
  happens on the server and no JavaScript highlighter is bundled. It receives
  the code and the language and returns the lines, each a list of
  `{class, text}` tokens (`class` may be `nil`):

      highlight = fn code, "elixir" ->
        for line <- String.split(code, "\\n") do
          [{nil, line}]
        end
      end

  The component escapes every token's text, and puts the class on a `<span>`
  (as an attribute value, escaped too), so a highlighter cannot inject markup.
  The line count of the result does not have to match the code.

  The copy button copies exactly `code`, not the numbers or the title. It then
  shows a check mark for two seconds, and a visually hidden `role="status"`
  region says "Code copied" (or "Could not copy"), in the language of the
  page, so a screen reader announces it.

  The code scrolls sideways when it is wider than the block. The scrolling
  area takes focus, so a keyboard can reach it.

  ## Keyboard

  Pattern: none

  No keys of its own. `Tab` reaches the copy button and then the code (which
  scrolls with the arrow keys); `Enter` or `Space` copies.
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
  attr :line_numbers, :boolean, default: false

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

  attr :class, :any, default: nil
  attr :rest, :global

  @doc "The code block."
  def code_block(assigns) do
    lines =
      case assigns.highlight do
        nil -> assigns.code |> String.split(["\r\n", "\n"]) |> Enum.map(&[{nil, &1}])
        fun when is_function(fun, 2) -> fun.(assigns.code, assigns.language)
      end

    assigns =
      assigns
      |> assign(:lines, lines)
      |> assign(:copy_label, assigns.copy_label || dgettext("moja_ui", "Copy code"))
      |> assign(:copied_text, assigns.copied_text || dgettext("moja_ui", "Code copied"))
      |> assign(:failed_text, assigns.failed_text || dgettext("moja_ui", "Could not copy"))
      |> assign(:header?, assigns.title != nil)

    ~H"""
    <figure
      id={@id}
      phx-hook=".CodeBlock"
      phx-mounted={JS.ignore_attributes("data-copied")}
      data-slot="code-block"
      data-copied-text={@copied_text}
      data-failed-text={@failed_text}
      class={
        cn([
          "group/code-block relative m-0 min-w-0 overflow-hidden rounded-lg border bg-card " <>
            "text-card-foreground",
          @class
        ])
      }
      {@rest}
    >
      <figcaption
        :if={@header?}
        data-slot="code-block-header"
        class="flex h-10 items-center gap-2 border-b bg-muted/50 ps-4 pe-2 text-sm"
      >
        <span class="min-w-0 flex-1 truncate font-medium">{@title}</span>
        <span :if={@language} class="text-xs text-muted-foreground">{@language}</span>
        <.copy_button :if={@copy} code={@code} label={@copy_label} />
      </figcaption>
      <.copy_button
        :if={@copy and not @header?}
        code={@code}
        label={@copy_label}
        class="absolute end-2 top-4 z-10 bg-card/80 backdrop-blur-sm"
      />
      <pre
        data-slot="code-block-pre"
        tabindex="0"
        class={
          cn([
            "m-0 overflow-x-auto bg-transparent p-4 font-mono text-sm leading-6",
            @copy && !@header? && "pe-12"
          ])
        }
      ><code
          data-slot="code-block-code"
          data-line-numbers={@line_numbers && "true"}
          data-language={@language}
          class="block w-max min-w-full [counter-reset:line]"
        ><span
            :for={line <- @lines}
            data-slot="code-block-line"
            class={
              cn([
                "block min-h-lh [counter-increment:line]",
                @line_numbers &&
                  "before:me-4 before:inline-block before:w-6 before:text-end " <>
                    "before:text-muted-foreground before:select-none before:content-[counter(line)]"
              ])
            }
          ><span :for={{token_class, text} <- line} class={token_class}>{text}</span>{"\n"}</span></code></pre>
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
      // Copies the button's `data-code` to the clipboard, shows a check mark
      // for two seconds and says so in the status region (aria-live), in the
      // words the server put on the figure.
      export default {
        mounted() {
          this.timer = null;
          this.onClick = (e) => {
            const btn = e.target.closest("[data-code-block-copy]");
            if (!btn || !this.el.contains(btn)) return;
            this.copy(btn);
          };
          this.el.addEventListener("click", this.onClick);
        },

        destroyed() {
          this.el.removeEventListener("click", this.onClick);
          clearTimeout(this.timer);
        },

        async copy(btn) {
          const code = btn.dataset.code || "";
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

  attr :code, :string, required: true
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
