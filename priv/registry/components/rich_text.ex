defmodule MojaUI.Components.RichText do
  @moduledoc """
  A text editor with headings, lists, links, pictures and tables, and the part that shows the text.

  The value is a document, which `MojaUI.RichText` reads, and not HTML. In a form the editor is a
  field like any other and sends the document as JSON:

      <.form for={@form} phx-change="validate" phx-submit="save">
        <.rich_text field={@form[:body]} label="Note" />
      </.form>

      def handle_event("save", %{"note" => params}, socket) do
        body = MojaUI.RichText.cast(params["body"])
        …
      end

      <.rich_text_content value={@note.body} />

  `cast/1` keeps only the parts that the editor has, so store its answer and not the text of the
  browser. A `:map` column holds it. An empty editor sends an empty text.

  The editor inside is Tiptap (MIT), about 160 kB compressed. `mix moja_ui.add` writes its import.
  Let esbuild split your file (`--splitting --format=esm`), and it is fetched when the first editor
  is on a page; the guide "JavaScript and hooks" shows how. Until then, and without JavaScript, the
  text shows and cannot be changed.

  ## The tools

  `tools` is a list of what the toolbar holds, in your order, with `"|"` between groups:

      <.rich_text … tools={~w(bold italic link | bullets numbers)} />

  The names: `undo`, `redo`, `block` (text or a heading), `bold`, `italic`, `underline`, `strike`,
  `highlight`, `code`, `link`, `image`, `table`, `bullets`, `numbers`, `tasks`, `quote`,
  `code_block`, `rule`, `start`, `center` and `end`. What is not in the list cannot be typed or
  pasted either: a comment field with four tools stays a plain one.

  `toolbar` is `top`, `floating` (over the text that is selected) or `none`. Typing works in all
  three: `# ` begins a heading, `- ` a list, `[] ` a task, `> ` a quotation, and `**bold**` is bold.
  A `/` at the start of a line opens a list of the parts, unless `slash={false}`.

  ## People

  With `mentions`, a list of `%{id: …, label: …}` (and a `description`, if you like), `@` opens a
  list of them. For many people answer `on_mention` instead: it sends `query`, and you assign the
  ones found:

      def handle_event("people", %{"query" => query}, socket),
        do: {:noreply, assign(socket, :people, find_people(query))}

  `MojaUI.RichText.mentions/1` gives the ids of a text, to tell those people.

  ## Pictures

  `image` asks for an address. With `upload`, a LiveView upload, a person can also choose a file,
  paste a picture or drop one in. You store the file and say where it is:

      allow_upload(socket, :pictures,
        accept: ~w(.png .jpg), auto_upload: true, progress: &stored/3)

      def stored(:pictures, %{done?: true} = entry, socket) do
        url = consume_uploaded_entry(socket, entry, &keep/2)
        {:noreply, MojaUI.RichText.put_image(socket, "note_body", url, entry.client_name)}
      end

      def stored(:pictures, _entry, socket), do: {:noreply, socket}

  ## The value

  What the server sets later, such as the empty text after a comment is sent, replaces what is in
  the editor. An answer to `phx-change` that repeats what was typed does not, so nothing jumps while
  a person writes. To set a text in any case, such as in a form that does not follow the changes:

      {:noreply, MojaUI.RichText.put(socket, "comment_body", nil)}

  `limit` stops the text at a number of characters, and `counter` shows how many.

  ## Keyboard

  Pattern: Toolbar

  | Key | Action |
  |---|---|
  | `Tab` | Moves from the toolbar into the text and on to the next field. In a list it moves the item in, in a table to the next cell |
  | `ArrowLeft`, `ArrowRight` | In the toolbar, move between the tools |
  | `Home`, `End` | In the toolbar, move to the first or the last tool |
  | `Control+B`, `Control+I`, `Control+U` | Bold, italic, underline |
  | `Control+K` | Opens the field for a link |
  | `Control+Z`, `Control+Shift+Z` | Undo and redo |
  | `Alt+F10` | Moves from the text to the toolbar |
  | `/`, `@` | Open the list of parts, and of people |
  | `ArrowUp`, `ArrowDown`, `Enter` | In such a list, move and choose |
  | `Escape` | Closes the list or the field for a link; in the toolbar, goes back to the text. In a list or a table, the next `Tab` leaves the editor |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Icon, only: [icon: 1]

  alias MojaUI.RichText

  @moja_ui_name "rich_text"

  @tools ~w(undo redo | block | bold italic underline strike highlight code | link image table |
    bullets numbers tasks quote code_block rule | start center end)

  @icons %{
    "undo" => "undo-2",
    "redo" => "redo-2",
    "paragraph" => "pilcrow",
    "h1" => "heading-1",
    "h2" => "heading-2",
    "h3" => "heading-3",
    "bold" => "bold",
    "italic" => "italic",
    "underline" => "underline",
    "strike" => "strikethrough",
    "highlight" => "highlighter",
    "code" => "code",
    "link" => "link",
    "image" => "image",
    "table" => "table",
    "bullets" => "list",
    "numbers" => "list-ordered",
    "tasks" => "list-todo",
    "quote" => "quote",
    "code_block" => "square-code",
    "rule" => "minus",
    "start" => "text-align-start",
    "center" => "text-align-center",
    "end" => "text-align-end"
  }

  # How the text looks, while it is written and when it is shown.
  @prose [
    "text-sm leading-relaxed [overflow-wrap:anywhere] [&>*+*]:mt-3",
    "[&_h1]:text-2xl [&_h1]:font-semibold [&_h1]:tracking-tight [&_h1]:text-balance",
    "[&_h2]:text-xl [&_h2]:font-semibold [&_h2]:tracking-tight [&_h2]:text-balance",
    "[&_h3]:text-base [&_h3]:font-semibold [&>*+h1]:mt-6 [&>*+h2]:mt-6 [&>*+h3]:mt-5",
    "[&_a]:font-medium [&_a]:underline [&_a]:underline-offset-4",
    "[&_ul]:list-disc [&_ul]:ps-6 [&_ol]:list-decimal [&_ol]:ps-6 [&_li+li]:mt-1 [&_li>*+*]:mt-1",
    "[&_ul:has(>[data-checked])]:list-none [&_ul:has(>[data-checked])]:ps-0",
    "[&_li[data-checked]]:flex [&_li[data-checked]]:items-start [&_li[data-checked]]:gap-1",
    "[&_li[data-checked]>div]:mt-0 [&_li[data-checked]>div]:min-w-0 [&_li[data-checked]>div]:flex-1",
    "[&_li[data-checked]>label]:flex [&_li[data-checked]>label]:h-[1.625em] [&_li[data-checked]>label]:items-center",
    # A box of 16 pixels to look at, in one of 24 to hit.
    "[&_li[data-checked]>label>span]:hidden [&_input[type=checkbox]]:relative [&_input[type=checkbox]]:-ms-1 [&_input[type=checkbox]]:grid [&_input[type=checkbox]]:size-6 [&_input[type=checkbox]]:shrink-0 [&_input[type=checkbox]]:appearance-none [&_input[type=checkbox]]:place-items-center [&_input[type=checkbox]]:rounded-sm [&_input[type=checkbox]:focus-visible]:outline-2 [&_input[type=checkbox]:focus-visible]:outline-ring",
    "[&_input[type=checkbox]]:before:size-4 [&_input[type=checkbox]]:before:rounded-xs [&_input[type=checkbox]]:before:border [&_input[type=checkbox]]:before:border-muted-foreground [&_input[type=checkbox]:checked]:before:border-primary [&_input[type=checkbox]:checked]:before:bg-primary",
    "[&_input[type=checkbox]:checked]:after:absolute [&_input[type=checkbox]:checked]:after:h-2 [&_input[type=checkbox]:checked]:after:w-1 [&_input[type=checkbox]:checked]:after:-translate-y-px [&_input[type=checkbox]:checked]:after:rotate-45 [&_input[type=checkbox]:checked]:after:border-e-[1.5px] [&_input[type=checkbox]:checked]:after:border-b-[1.5px] [&_input[type=checkbox]:checked]:after:border-primary-foreground [&_input[type=checkbox]:checked]:after:[direction:ltr]",
    "forced-colors:[&_input[type=checkbox]]:size-4 forced-colors:[&_input[type=checkbox]]:appearance-auto",
    "[&_li[data-checked=true]>div]:text-muted-foreground [&_li[data-checked=true]>div]:line-through",
    "[&_blockquote]:border-s-2 [&_blockquote]:ps-4 [&_blockquote]:text-muted-foreground",
    "[&_:not(pre)>code]:rounded-sm [&_:not(pre)>code]:bg-muted [&_:not(pre)>code]:px-1 [&_:not(pre)>code]:py-0.5 [&_:not(pre)>code]:font-mono [&_:not(pre)>code]:text-[0.875em]",
    "[&_pre]:overflow-x-auto [&_pre]:rounded-md [&_pre]:bg-muted [&_pre]:p-3 [&_pre]:font-mono [&_pre]:text-xs",
    "[&_mark]:rounded-xs [&_mark]:bg-warning/30 [&_mark]:text-inherit",
    "[&_hr]:my-5 [&_hr]:border-border",
    "[&_img]:h-auto [&_img]:max-w-full [&_img]:rounded-md",
    "[&_[data-mention]]:rounded-sm [&_[data-mention]]:bg-primary/10 [&_[data-mention]]:px-1 [&_[data-mention]]:py-0.5 [&_[data-mention]]:font-medium",
    "[&_table]:w-full [&_table]:table-fixed [&_table]:border-collapse",
    "[&_:is(td,th)]:border [&_:is(td,th)]:px-2 [&_:is(td,th)]:py-1.5 [&_:is(td,th)]:text-start [&_:is(td,th)]:align-top",
    "[&_th]:bg-muted/50 [&_th]:font-medium"
  ]

  @editing [
    "min-h-32 px-3 py-2.5 outline-none max-md:text-base",
    # the first line says what to write, until something is there
    "[&_p.is-editor-empty:first-child]:before:pointer-events-none [&_p.is-editor-empty:first-child]:before:float-start [&_p.is-editor-empty:first-child]:before:h-0 [&_p.is-editor-empty:first-child]:before:text-muted-foreground [&_p.is-editor-empty:first-child]:before:content-[attr(data-placeholder)]",
    "[&_.ProseMirror-selectednode]:outline-2 [&_.ProseMirror-selectednode]:outline-offset-2 [&_.ProseMirror-selectednode]:outline-ring",
    "[&_.selectedCell]:bg-accent",
    "[&_.ProseMirror-gapcursor]:relative [&_.ProseMirror-gapcursor]:after:absolute [&_.ProseMirror-gapcursor]:after:w-5 [&_.ProseMirror-gapcursor]:after:border-t [&_.ProseMirror-gapcursor]:after:border-foreground",
    "[&_.ProseMirror-separator]:inline [&_.ProseMirror-separator]:size-0"
  ]

  attr :id, :string, doc: "Required without `field`. The text itself has the id `ID-text`."
  attr :name, :string, doc: "The name in the form. With `field`, it comes from the field."

  attr :value, :any,
    doc: "The document: a map, or a JSON text. With `field`, it comes from the field."

  attr :field, Phoenix.HTML.FormField,
    doc: "A form field, such as `@form[:body]`. Gives id, name, value and `aria-invalid`."

  attr :label, :string,
    default: nil,
    doc: "The accessible name. Inside `<.field>` the visible label does it: leave this out."

  attr :placeholder, :string, default: nil, doc: "Shows while nothing is written."

  attr :tools, :list,
    default: @tools,
    doc: "What the toolbar holds and the text may have, in this order; `\"|\"` begins a group."

  attr :toolbar, :string, default: "top", values: ~w(top floating none)
  attr :slash, :boolean, default: true, doc: "A `/` at the start of a line opens a list of parts."

  attr :mentions, :list,
    default: nil,
    doc: "Who `@` offers: maps with `id`, `label` and, if you like, `description`."

  attr :on_mention, :any,
    default: nil,
    doc: "Event name or `%JS{}`. Sends `query` while a person types after `@`; assign `mentions`."

  attr :upload, :any,
    default: nil,
    doc: "`@uploads.name`, for pictures from a file, the clipboard or a drop."

  attr :limit, :integer, default: nil, doc: "How many characters the text may have."
  attr :counter, :boolean, default: false, doc: "Shows the number of characters under the text."
  attr :variant, :string, default: "outline", values: ~w(outline filled plain)
  attr :disabled, :boolean, default: false
  attr :debounce, :any, default: "300", doc: "`phx-debounce` of the field."
  attr :target, :any, default: nil, doc: "`phx-target` of `on_mention`."
  attr :class, :any, default: nil

  attr :content_class, :any,
    default: nil,
    doc: "For the text: `min-h-60`, or `max-h-80 overflow-y-auto` to scroll inside."

  attr :rest, :global,
    include: ~w(form required),
    doc: "`aria-describedby` goes to the text, and everything else to the root."

  slot :actions, doc: "Buttons at the end of the bottom line, such as \"Send\"."

  def rich_text(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    rest =
      if errors == [], do: assigns.rest, else: Map.put_new(assigns.rest, :"aria-invalid", "true")

    assigns
    |> assign(:field, nil)
    |> assign(:rest, rest)
    |> assign_new(:id, fn -> field.id end)
    |> assign_new(:name, fn -> field.name end)
    |> assign_new(:value, fn -> field.value end)
    |> rich_text()
  end

  def rich_text(assigns) do
    assigns = assigns |> assign_new(:name, fn -> nil end) |> assign_new(:value, fn -> nil end)
    check!(assigns)

    doc = RichText.cast(assigns.value)
    tools = Enum.reject(assigns.tools, &(&1 == "|"))
    {describedby, rest} = Map.pop(assigns.rest, :"aria-describedby")
    {invalid, rest} = Map.pop(rest, :"aria-invalid")
    {form, rest} = Map.pop(rest, :form)
    {required, rest} = Map.pop(rest, :required)
    mention = assigns.mentions != nil or assigns.on_mention != nil

    parts =
      Enum.flat_map(tools, &if(&1 == "block", do: ~w(h1 h2 h3), else: [&1])) ++
        if(assigns.slash, do: ["slash"], else: []) ++ if(mention, do: ["mention"], else: [])

    assigns =
      assigns
      |> assign(:doc, doc)
      |> assign(:json, if(doc && not RichText.empty?(doc), do: encode(doc), else: ""))
      |> assign(:groups, groups(assigns.tools))
      |> assign(:parts, Enum.join(parts, " "))
      |> assign(:entries, entries(tools))
      |> assign(:people, mention && encode(people(assigns.mentions || [])))
      |> assign(:mention, mention)
      |> assign(:rest, rest)
      |> assign(:form, form)
      |> assign(:required, required in [true, "true"])
      |> assign(:describedby, describedby)
      |> assign(:invalid, invalid in [true, "true"])
      |> assign(:tables, "table" in tools)
      |> assign(:asks, Enum.filter(~w(link image), &(&1 in tools)))
      |> assign(:prose, cn([@prose, @editing, assigns.content_class]))

    ~H"""
    <div
      id={@id}
      data-slot="rich-text"
      data-variant={@variant}
      data-toolbar={@toolbar}
      data-disabled={@disabled && "true"}
      data-invalid={@invalid && "true"}
      data-required={@required && "true"}
      data-describedby={@describedby}
      data-label={@label}
      data-placeholder={@placeholder}
      data-limit={@limit}
      data-parts={@parts}
      data-doc={@json}
      data-people={@people}
      data-ask-people={@on_mention && command(@on_mention, @target)}
      data-upload={@upload && @upload.name}
      data-text-task={dgettext("moja_ui", "Done")}
      data-text-found={dgettext("moja_ui", "Found: {count}")}
      data-text-address={dgettext("moja_ui", "This is not an address.")}
      phx-hook=".RichText"
      phx-mounted={JS.ignore_attributes("data-ready")}
      class={
        cn([
          "group/rich relative flex w-full min-w-0 flex-col transition-[color,box-shadow]",
          "has-[[data-rich-text]:focus-visible]:ring-[1.5px] has-[[data-rich-text]:focus-visible]:ring-inset has-[[data-rich-text]:focus-visible]:ring-ring",
          "data-[invalid=true]:border-destructive data-[invalid=true]:has-[[data-rich-text]:focus-visible]:ring-destructive",
          "data-disabled:opacity-50",
          look(@variant),
          @class
        ])
      }
      {@rest}
    >
      <input
        type="hidden"
        id={"#{@id}-value"}
        name={@name}
        value={@json}
        form={@form}
        disabled={@disabled}
        phx-debounce={@debounce}
        data-value
      />
      <div
        :if={@toolbar != "none" and @groups != []}
        id={"#{@id}-toolbar"}
        role="toolbar"
        aria-label={dgettext("moja_ui", "Formatting")}
        aria-controls={"#{@id}-text"}
        data-tools
        popover={@toolbar == "floating" && "manual"}
        class={[
          "flex-wrap items-center gap-0.5 p-1",
          @toolbar == "top" &&
            "flex border-b max-sm:contain-inline-size max-sm:flex-nowrap max-sm:overflow-x-auto max-sm:[scrollbar-width:none] max-sm:*:shrink-0",
          @toolbar == "floating" &&
            "fixed inset-auto m-0 hidden max-w-[calc(100vw-1rem)] animate-enter rounded-md border bg-popover text-popover-foreground shadow-md [&:popover-open]:flex"
        ]}
      >
        <%= for {group, index} <- Enum.with_index(@groups) do %>
          <span :if={index > 0} aria-hidden="true" class="mx-1 h-5 w-px bg-border"></span>
          <%= for tool <- group do %>
            <.block_choice :if={tool == "block"} id={"#{@id}-block"} disabled={@disabled} />
            <.tool :if={tool != "block"} id={"#{@id}-tool-#{tool}"} name={tool} disabled={@disabled} />
          <% end %>
        <% end %>
      </div>
      <div
        :if={@tables and @toolbar != "none"}
        id={"#{@id}-table"}
        role="group"
        aria-label={dgettext("moja_ui", "Table")}
        data-table-tools
        hidden
        phx-mounted={JS.ignore_attributes("hidden")}
        class="flex flex-wrap items-center gap-1 border-b bg-muted/50 p-1"
      >
        <.button
          :for={{name, text} <- table_tools()}
          id={"#{@id}-tool-#{name}"}
          type="button"
          variant="ghost"
          size="sm"
          class="h-7 px-2 text-xs"
          data-tool={name}
        >
          {text}
        </.button>
      </div>
      <.ask
        :for={kind <- @asks}
        id={"#{@id}-#{kind}"}
        kind={kind}
        upload={kind == "image" && @upload}
      />
      <div
        id={"#{@id}-box"}
        phx-update="ignore"
        class="flex min-h-0 min-w-0 flex-1 flex-col"
        data-box
        data-class={@prose}
      >
        <div id={"#{@id}-text"} data-rich-text class={@prose}>
          {(@doc && RichText.to_html(@doc)) || @placeholder}
        </div>
      </div>
      <div
        :if={@slash}
        id={"#{@id}-slash"}
        role="listbox"
        aria-label={dgettext("moja_ui", "Parts")}
        phx-update="ignore"
        popover="manual"
        tabindex="0"
        data-list="slash"
        class={list_class()}
      >
        <div
          :for={name <- @entries}
          id={"#{@id}-slash-#{name}"}
          role="option"
          aria-selected="false"
          data-tool={name}
          data-words={words(name)}
          class={option_class()}
        >
          <span class="flex size-7 shrink-0 items-center justify-center rounded-sm border bg-background">
            <.icon name={icon_of(name)} />
          </span>
          {tool_label(name)}
        </div>
      </div>
      <div
        :if={@mention}
        id={"#{@id}-people"}
        role="listbox"
        aria-label={dgettext("moja_ui", "People")}
        phx-update="ignore"
        popover="manual"
        tabindex="0"
        data-list="mention"
        data-option-class={option_class()}
        class={list_class()}
      >
      </div>
      <p
        :if={@slash or @mention}
        id={"#{@id}-found"}
        role="status"
        phx-update="ignore"
        class="sr-only"
      >
      </p>
      <div
        :if={@upload && @upload.entries != []}
        data-slot="rich-text-uploads"
        class="grid gap-1.5 border-t px-3 py-2 text-xs text-muted-foreground"
      >
        <div :for={entry <- @upload.entries} class="flex items-center gap-2">
          <span class="min-w-0 truncate">{entry.client_name}</span>
          <span
            role="progressbar"
            aria-label={entry.client_name}
            aria-valuenow={entry.progress}
            aria-valuemin="0"
            aria-valuemax="100"
            class="h-1 min-w-10 flex-1 overflow-hidden rounded-full bg-muted"
          >
            <span
              class="block h-full bg-primary transition-[width]"
              style={"width:#{entry.progress}%"}
            ></span>
          </span>
        </div>
      </div>
      <div
        :if={@counter or @actions != []}
        class="flex items-center justify-end gap-2 px-2 pb-2"
      >
        <p
          :if={@counter}
          id={"#{@id}-count"}
          phx-update="ignore"
          data-count
          class="me-auto px-1 text-xs text-muted-foreground tabular-nums data-near:font-medium data-near:text-foreground"
        >
          {if @limit, do: "0 / #{@limit}", else: "0"}
        </p>
        {render_slot(@actions)}
      </div>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".RichText">
      const REPEAT = 20;

      // One text for a document, however its keys stand and whatever the server left out.
      const canon = (json) => {
        if (!json) return "";
        const tidy = (x) => {
          if (Array.isArray(x)) return x.map(tidy);
          if (!x || typeof x !== "object") return x;
          return Object.fromEntries(Object.keys(x).sort().map((key) => [key, tidy(x[key])]));
        };
        const plain = (node) => {
          const { attrs, marks, content, ...rest } = node;
          const kept = ["level", "start", "checked", "textAlign", "src", "alt", "href", "id", "label", "colspan", "rowspan"];
          const some = Object.fromEntries(Object.entries(attrs ?? {}).filter(([key, value]) => kept.includes(key) && value !== null));
          if (some.start === 1) delete some.start;
          for (const span of ["colspan", "rowspan"]) if (some[span] === 1) delete some[span];
          return {
            ...rest,
            ...(Object.keys(some).length && { attrs: some }),
            ...(marks?.length && { marks: marks.map(plain).sort((a, b) => (a.type < b.type ? -1 : 1)) }),
            ...(content?.length && { content: content.map(plain) }),
          };
        };
        try {
          return JSON.stringify(tidy(plain(JSON.parse(json))));
        } catch {
          return json;
        }
      };

      export default {
        async mounted() {
          this.sent = [];
          this.doc = this.el.dataset.doc;
          this.off = [];
          this.listen();
          this.handleEvent("moja:rich-text-image", ({ id, src, alt }) => {
            if (id === this.el.id && this.editor) this.kit.addImage(this.editor, src, alt);
          });
          this.handleEvent("moja:rich-text-value", ({ id, value }) => {
            if (id === this.el.id && this.editor) this.put(value);
          });
          try {
            if (!window.mojaRichText) throw new Error('add `import "moja_ui/rich_text"` to app.js');
            this.kit = await window.mojaRichText();
          } catch (error) {
            console.error(`rich_text #${this.el.id}:`, error);
            return;
          }
          if (!this.gone) this.start();
        },

        updated() {
          const { doc, people } = this.el.dataset;
          if (people !== this.people) {
            this.people = people;
            if (this.list?.name === "mention") this.fill();
          }
          if (doc !== this.doc) {
            this.doc = doc;
            this.fromServer(doc);
          }
          this.dress();
          if (!this.editor) return;
          // The patch wrote the text of the server into the field, which may be behind.
          this.field().value = this.kit.value(this.editor);
          this.show();
        },

        destroyed() {
          this.gone = true;
          this.off.forEach((off) => off());
          this.editor?.destroy();
        },

        // ---- the editor

        box() {
          return document.getElementById(`${this.el.id}-box`);
        },

        field() {
          return document.getElementById(`${this.el.id}-value`);
        },

        start() {
          const box = this.box();
          const { doc, placeholder, limit, parts, upload, textTask } = this.el.dataset;
          const before = box.querySelector("[data-rich-text]");
          const holder = document.createElement("div");
          holder.className = "contents";
          this.people = this.el.dataset.people;
          this.editor = this.kit.createEditor(holder, {
            content: doc ? JSON.parse(doc) : "",
            editable: this.el.dataset.disabled === undefined,
            placeholder,
            limit: Number(limit) || null,
            parts: parts.split(" "),
            taskLabel: textTask,
            attributes: {
              id: `${this.el.id}-text`,
              "data-rich-text": "",
              role: "textbox",
              "aria-multiline": "true",
              class: box.dataset.class,
            },
            open: (name) => this.opener(name),
            onChange: () => this.changed(),
            onState: () => this.editor && this.show(),
            onFiles: upload && ((files) => this.upload(upload, files)),
          });
          before?.remove();
          box.append(holder);
          this.el.dataset.ready = "true";
          this.dress();
          this.show();
          if (before === document.activeElement || this.wanted) this.editor.commands.focus("end");
        },

        // What the server says about the field, on the element that is typed in.
        dress() {
          const text = this.editor?.view.dom;
          if (!text) return;
          const { label, invalid, required, describedby, disabled } = this.el.dataset;
          const set = (name, value) => (value ? text.setAttribute(name, value) : text.removeAttribute(name));
          const outside = document.querySelector(`label[for="${CSS.escape(this.el.id)}"]`);
          if (outside && !outside.id) outside.id = `${this.el.id}-label`;
          set("aria-label", !outside && label);
          set("aria-labelledby", outside?.id);
          set("aria-invalid", invalid);
          set("aria-required", required);
          set("aria-describedby", describedby);
          set("aria-disabled", disabled);
          if (this.editor.isEditable !== (disabled === undefined)) this.editor.setEditable(disabled === undefined, false);
        },

        changed() {
          const json = this.kit.value(this.editor);
          const field = this.field();
          if (field.value === json) return;
          field.value = json;
          // A form that answers each change repeats it. Such an answer is not a new text.
          if (field.form?.getAttribute("phx-change") || field.hasAttribute("phx-change")) {
            this.sent.push(canon(json));
            if (this.sent.length > REPEAT) this.sent.shift();
          }
          field.dispatchEvent(new Event("input", { bubbles: true }));
        },

        fromServer(json) {
          if (!this.editor) return;
          const text = canon(json);
          const known = this.sent.indexOf(text);
          if (known >= 0) return void this.sent.splice(0, known + 1);
          if (text === canon(this.kit.value(this.editor))) return;
          this.put(json);
        },

        put(json) {
          this.sent = [];
          this.editor.commands.setContent(json ? JSON.parse(json) : "", { emitUpdate: false });
          this.field().value = json;
          this.show();
        },

        // ---- what the tools show

        show() {
          const editor = this.editor;
          for (const button of this.el.querySelectorAll("button[data-tool]")) {
            const { on, can, toggles } = this.kit.state(editor, button.dataset.tool);
            if (toggles) button.setAttribute("aria-pressed", String(on));
            button.setAttribute("aria-disabled", String(!can));
          }
          const block = this.el.querySelector("[data-block]");
          if (block) block.value = ["h1", "h2", "h3"].find((name) => this.kit.state(editor, name).on) ?? "paragraph";
          const table = this.el.querySelector("[data-table-tools]");
          if (table) table.hidden = !(editor.isEditable && editor.isActive("table"));
          const count = this.el.querySelector("[data-count]");
          if (count) {
            const limit = Number(this.el.dataset.limit);
            const letters = this.kit.letters(editor);
            count.textContent = limit ? `${letters} / ${limit}` : `${letters}`;
            count.toggleAttribute("data-near", !!limit && letters * 10 >= limit * 9);
          }
          this.float();
        },

        // The floating tools stand over what is selected, or under it at the top of the screen.
        float() {
          if (this.el.dataset.toolbar !== "floating") return;
          const tools = this.el.querySelector("[data-tools]");
          const { from, to, empty } = this.editor.state.selection;
          const inside = this.editor.isFocused || tools.contains(document.activeElement) || this.asked;
          const wanted = !empty && inside && this.editor.isEditable;
          this.open(tools, wanted);
          if (!wanted) return;
          const start = this.editor.view.coordsAtPos(from);
          const end = this.editor.view.coordsAtPos(to);
          const middle = start.top === end.top ? (start.left + end.left) / 2 : start.left + tools.offsetWidth / 2;
          this.place(tools, middle - tools.offsetWidth / 2, start.top - tools.offsetHeight - 8, end.bottom + 8);
        },

        // In the top layer nothing cuts it off and no moved dialog shifts it.
        open(el, wanted) {
          if (el.matches(":popover-open") !== wanted) el[wanted ? "showPopover" : "hidePopover"]();
        },

        place(el, left, above, below) {
          const top = above >= 8 ? above : below;
          el.style.left = `${Math.max(8, Math.min(left, innerWidth - el.offsetWidth - 8))}px`;
          el.style.top = `${Math.min(top, innerHeight - el.offsetHeight - 8)}px`;
        },

        // ---- the tools

        listen() {
          const on = (type, handler, target = this.el, options) => {
            target.addEventListener(type, handler, options);
            this.off.push(() => target.removeEventListener(type, handler, options));
          };
          // A press on a tool leaves the focus, and so what is selected, in the text.
          on("mousedown", (e) => {
            if (e.target.closest("button[data-tool], [role=option]")) e.preventDefault();
            if (!this.editor && e.target.closest("[data-rich-text]")) this.wanted = true;
          });
          on("click", (e) => {
            const button = e.target.closest("button[data-tool]");
            const option = e.target.closest("[role=option]");
            if (option) return this.choose(option);
            if (button) return this.use(button);
            if (e.target.closest("[data-ask-close]")) return this.shut(true);
            if (e.target.closest("[data-ask-apply]")) return this.apply();
            if (e.target.closest("[data-ask-remove]")) {
              this.kit.setLink(this.editor, "");
              return this.shut(true);
            }
          });
          on("change", (e) => {
            if (!e.target.matches("[data-block]")) return;
            // the choice of a heading is no field of the form
            e.stopPropagation();
            this.kit.run(this.editor, e.target.value);
          });
          // The fields for an address are none of the form either.
          for (const type of ["input", "change"])
            on(type, (e) => e.target.closest("[data-ask]") && e.target.type !== "file" && e.stopPropagation());
          on("input", (e) => e.target.matches("[data-block]") && e.stopPropagation());
          on("keydown", (e) => this.key(e), this.el, { capture: true });
          on("focusin", (e) => {
            const tool = e.target.closest("[data-tools] :is(button, select)");
            if (tool) this.stop(tool);
          });
          on("focusout", () => setTimeout(() => this.editor && !this.gone && this.float()));
          on("submit", (e) => e.target === this.field()?.form && this.shut(), document, true);
          on("reset", (e) => {
            if (e.target === this.field()?.form && this.editor) setTimeout(() => this.put(this.el.dataset.doc));
          }, document);
          for (const type of ["scroll", "resize"])
            on(type, () => {
              if (this.list) this.where();
              if (this.editor) this.float();
            }, window, { capture: true, passive: true });
          on("click", (e) => {
            // The visible label belongs to the text, which is no field of the browser's.
            if (e.target.closest(`label[for="${CSS.escape(this.el.id)}"]`)) this.editor?.commands.focus();
          }, document);
          this.stop(this.tools()[0]);
        },

        tools() {
          return [...this.el.querySelectorAll("[data-tools] :is(button, select):not(:disabled)")];
        },

        // One stop for `Tab` in the toolbar.
        stop(tool) {
          for (const one of this.tools()) one.tabIndex = one === tool ? 0 : -1;
        },

        use(button) {
          const name = button.dataset.tool;
          if (!this.editor || button.getAttribute("aria-disabled") === "true") return;
          const keys = this.el.querySelector("[data-tools]")?.contains(document.activeElement);
          if (name === "link" || name === "image") return this.ask(name);
          this.kit.run(this.editor, name);
          // With the keys a person stays in the toolbar, for the next tool.
          if (keys) button.focus();
        },

        key(e) {
          if (e.isComposing) return;
          const command = e.ctrlKey || e.metaKey;
          const ask = e.target.closest("[data-ask]");
          if (ask) {
            if (e.key === "Escape") { e.preventDefault(); e.stopPropagation(); this.shut(true); }
            if (e.key === "Enter" && e.target.matches("input:not([type=file])")) { e.preventDefault(); this.apply(); }
            return;
          }
          if (e.target.closest("[data-tools]")) return this.toolKey(e);
          if (!this.editor || !e.target.closest("[data-rich-text]")) return;
          if (command && !e.shiftKey && !e.altKey && e.key.toLowerCase() === "k" && this.el.dataset.parts.split(" ").includes("link")) {
            e.preventDefault();
            return this.ask("link");
          }
          if (e.altKey && e.key === "F10") {
            e.preventDefault();
            return this.tools().find((tool) => tool.tabIndex === 0)?.focus();
          }
          // In a list and in a table `Tab` has a use. After `Escape` it leaves, or a person who
          // has only the keys would never get out.
          if (e.key === "Tab" && this.leaving) e.stopPropagation();
          if (e.key !== "Shift") this.leaving = e.key === "Escape" && !this.list;
        },

        toolKey(e) {
          if (e.key === "Escape") {
            e.preventDefault();
            return this.editor?.commands.focus();
          }
          if (e.target.matches("select") && ["Home", "End"].includes(e.key)) return;
          const tools = this.tools();
          const at = tools.indexOf(e.target.closest("button, select"));
          const ahead = getComputedStyle(this.el).direction === "rtl" ? "ArrowLeft" : "ArrowRight";
          const to = { Home: 0, End: tools.length - 1, [ahead]: (at + 1) % tools.length,
            [ahead === "ArrowRight" ? "ArrowLeft" : "ArrowRight"]: (at - 1 + tools.length) % tools.length }[e.key];
          if (to === undefined) return;
          e.preventDefault();
          tools[to].focus();
        },

        // ---- the fields for an address

        ask(name) {
          this.shut();
          const panel = document.getElementById(`${this.el.id}-${name}`);
          if (!panel) return;
          const [address, words] = panel.querySelectorAll("input:not([type=file])");
          const attrs = this.editor.getAttributes(name);
          address.value = (name === "link" ? attrs.href : attrs.src) ?? "";
          if (words) words.value = attrs.alt ?? "";
          const remove = panel.querySelector("[data-ask-remove]");
          if (remove) remove.hidden = !address.value;
          this.asked = { name, panel, address, words };
          panel.hidden = false;
          this.wrong(false);
          address.focus();
          address.select();
        },

        wrong(is) {
          const { panel, address } = this.asked;
          const line = panel.querySelector("[data-ask-error]");
          line.textContent = is ? this.el.dataset.textAddress : "";
          if (is) address.setAttribute("aria-invalid", "true");
          else address.removeAttribute("aria-invalid");
        },

        apply() {
          const { name, address, words } = this.asked;
          const done = name === "link"
            ? this.kit.setLink(this.editor, address.value)
            : this.kit.setImage(this.editor, address.value, words.value);
          if (!done) {
            this.wrong(true);
            return address.focus();
          }
          this.shut(true);
        },

        shut(back) {
          if (!this.asked) return;
          this.asked.panel.hidden = true;
          this.asked = null;
          if (back) this.editor.commands.focus();
        },

        // ---- the lists after `/` and `@`

        opener(name) {
          const update = (props) => {
            this.list = { ...this.list, name, props };
            this.fill();
            if (name === "mention") this.askPeople(props.query);
          };
          return {
            onStart: (props) => {
              this.list = { at: 0 };
              update(props);
            },
            onUpdate: update,
            onKeyDown: ({ event }) => this.listKey(event),
            onExit: () => this.closeList(),
          };
        },

        listEl() {
          return this.el.querySelector(`[data-list=${this.list.name}]`);
        },

        options() {
          return [...this.listEl().querySelectorAll("[role=option]:not([hidden])")];
        },

        fill() {
          const { name, props } = this.list;
          const el = this.listEl();
          const query = props.query.trim().toLowerCase();
          if (name === "slash") {
            for (const option of el.children) {
              const can = this.kit.state(this.editor, option.dataset.tool).can;
              option.hidden = !can || !(option.textContent + " " + option.dataset.words).toLowerCase().includes(query);
            }
          } else {
            const all = JSON.parse(this.people || "[]");
            const asked = this.el.dataset.askPeople !== undefined;
            const found = asked ? all : all.filter((one) => one.label.toLowerCase().includes(query));
            el.replaceChildren(...found.slice(0, 8).map((one, index) => this.person(one, index, el)));
          }
          const count = this.options().length;
          this.open(el, count > 0);
          document.getElementById(`${this.el.id}-found`).textContent = this.el.dataset.textFound.replace("{count}", count);
          this.mark(0);
          if (count) this.where();
        },

        person(one, index, el) {
          const option = document.createElement("div");
          option.id = `${el.id}-${index}`;
          option.setAttribute("role", "option");
          option.className = el.dataset.optionClass;
          option.person = one;
          const face = document.createElement("span");
          face.setAttribute("aria-hidden", "true");
          face.className = "flex size-7 shrink-0 items-center justify-center rounded-full border bg-background text-xs font-medium";
          face.textContent = one.label.split(/\s+/).slice(0, 2).map((word) => [...word][0]).join("").toUpperCase();
          const text = document.createElement("span");
          text.className = "min-w-0 truncate";
          text.textContent = one.label;
          option.append(face, text);
          if (one.description) {
            const more = document.createElement("span");
            more.className = "ms-auto truncate ps-3 text-xs text-muted-foreground";
            more.textContent = one.description;
            option.append(more);
          }
          return option;
        },

        askPeople(query) {
          const ask = this.el.dataset.askPeople;
          if (ask === undefined) return;
          clearTimeout(this.asking);
          this.asking = setTimeout(() => {
            const steps = JSON.parse(ask).map(([kind, args]) =>
              kind === "push" ? [kind, { ...args, value: { ...args.value, query } }] : [kind, args]);
            this.liveSocket.execJS(this.el, JSON.stringify(steps));
          }, 150);
        },

        mark(to) {
          const options = this.options();
          this.list.at = to;
          options.forEach((option, index) => option.setAttribute("aria-selected", String(index === to)));
          options[to]?.scrollIntoView({ block: "nearest" });
          const text = this.editor.view.dom;
          if (options[to]) {
            text.setAttribute("aria-controls", this.listEl().id);
            text.setAttribute("aria-activedescendant", options[to].id);
          } else text.removeAttribute("aria-activedescendant");
        },

        where() {
          const spot = this.list.props.clientRect?.();
          const el = this.listEl();
          if (!spot || !el.matches(":popover-open")) return;
          const rtl = getComputedStyle(this.el).direction === "rtl";
          const room = spot.bottom + 4 + el.offsetHeight <= innerHeight - 8;
          this.place(el, rtl ? spot.right - el.offsetWidth : spot.left,
            room ? spot.bottom + 4 : spot.top - el.offsetHeight - 4, spot.bottom + 4);
        },

        listKey(e) {
          const options = this.options();
          if (e.key === "Escape") {
            e.preventDefault();
            e.stopPropagation();
            this.closeList();
            return true;
          }
          if (!this.list || !options.length) return false;
          const by = { ArrowDown: 1, ArrowUp: -1 }[e.key];
          if (by) this.mark((this.list.at + by + options.length) % options.length);
          else if (e.key === "Enter" || e.key === "Tab") this.choose(options[this.list.at]);
          else return false;
          e.preventDefault();
          return true;
        },

        choose(option) {
          const { name, props } = this.list ?? {};
          if (!props) return;
          if (name === "mention") {
            const { id, label } = option.person;
            return props.command({ id: String(id), label });
          }
          const tool = option.dataset.tool;
          props.command({
            run: (chain) => {
              if (tool !== "image" && tool !== "link") return this.kit.TOOLS[tool].run(chain).run();
              chain.run();
              setTimeout(() => this.ask(tool));
            },
          });
        },

        closeList() {
          if (!this.list) return;
          this.open(this.listEl(), false);
          this.list = null;
          this.editor?.view.dom.removeAttribute("aria-activedescendant");
          this.editor?.view.dom.removeAttribute("aria-controls");
        },
      };
    </script>
    """
  end

  @doc """
  Shows what was written. The tags are made from the document and every text in it is escaped, so
  it is safe with a value from anyone. With nothing written it shows the `inner_block`, if any.
  """
  attr :value, :any, required: true, doc: "The document: a map, or a JSON text."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, doc: "In place of an empty text."

  def rich_text_content(assigns) do
    assigns =
      assigns
      |> assign(:empty, RichText.empty?(assigns.value))
      |> assign(:prose, cn([@prose, assigns.class]))

    ~H"""
    <div data-slot="rich-text-content" class={@prose} {@rest}>
      {if @empty, do: render_slot(@inner_block), else: RichText.to_html(@value)}
    </div>
    """
  end

  attr :id, :string, required: true
  attr :name, :string, required: true
  attr :disabled, :boolean, required: true

  defp tool(assigns) do
    ~H"""
    <.button
      id={@id}
      type="button"
      variant="ghost"
      size="icon-sm"
      class="aria-pressed:bg-accent aria-pressed:text-accent-foreground max-sm:size-9"
      label={tool_label(@name)}
      title={tool_label(@name)}
      data-tool={@name}
      disabled={@disabled}
      phx-mounted={JS.ignore_attributes(["aria-pressed", "aria-disabled", "tabindex"])}
    >
      <.icon name={icon_of(@name)} class={@name in ~w(undo redo) && "rtl:-scale-x-100"} />
    </.button>
    """
  end

  attr :id, :string, required: true
  attr :disabled, :boolean, required: true

  defp block_choice(assigns) do
    ~H"""
    <span id={@id <> "-wrapper"} phx-update="ignore" class="relative inline-flex items-center">
      <select
        id={@id}
        aria-label={dgettext("moja_ui", "Text style")}
        data-block
        disabled={@disabled}
        class="h-8 cursor-pointer appearance-none rounded-md bg-transparent ps-2 pe-7 text-sm font-medium outline-none hover:bg-accent focus-visible:ring-[1.5px] focus-visible:ring-inset focus-visible:ring-ring disabled:cursor-not-allowed max-sm:h-9"
      >
        <option :for={name <- ~w(paragraph h1 h2 h3)} value={name}>{tool_label(name)}</option>
      </select>
      <.icon
        name="chevron-down"
        class="pointer-events-none absolute end-2 size-3.5 text-muted-foreground"
      />
    </span>
    """
  end

  attr :id, :string, required: true
  attr :kind, :string, required: true
  attr :upload, :any, required: true

  # The line for the address of a link or a picture. Its fields have no name: the form does not
  # send them.
  defp ask(assigns) do
    ~H"""
    <div
      id={@id}
      role="group"
      aria-label={tool_label(@kind)}
      data-ask={@kind}
      hidden
      phx-mounted={JS.ignore_attributes("hidden")}
      class="border-b bg-muted/50 p-2 animate-enter"
    >
      <div id={"#{@id}-fields"} phx-update="ignore" class="flex flex-wrap items-center gap-2">
        <input
          type="text"
          inputmode="url"
          autocomplete="off"
          spellcheck="false"
          aria-label={dgettext("moja_ui", "Address")}
          aria-describedby={"#{@id}-error"}
          placeholder="https://"
          class={ask_class()}
        />
        <input
          :if={@kind == "image"}
          type="text"
          autocomplete="off"
          aria-label={dgettext("moja_ui", "What the picture shows")}
          placeholder={dgettext("moja_ui", "What the picture shows")}
          class={ask_class()}
        />
        <div class="flex gap-1">
          <.button type="button" size="sm" data-ask-apply>{dgettext("moja_ui", "Apply")}</.button>
          <.button :if={@kind == "link"} type="button" size="sm" variant="ghost" data-ask-remove>
            {dgettext("moja_ui", "Remove")}
          </.button>
          <.button type="button" size="sm" variant="ghost" data-ask-close>
            {dgettext("moja_ui", "Cancel")}
          </.button>
        </div>
        <p
          id={"#{@id}-error"}
          role="alert"
          data-ask-error
          class="w-full text-xs text-destructive empty:hidden"
        >
        </p>
      </div>
      <label
        :if={@upload}
        class="mt-2 inline-flex h-8 cursor-pointer items-center gap-1.5 rounded-md border bg-background px-3 text-sm font-medium shadow-xs hover:bg-accent has-focus-visible:outline-2 has-focus-visible:outline-offset-2 has-focus-visible:outline-ring"
      >
        <.icon name="upload" />
        {dgettext("moja_ui", "Choose a file")}
        <.live_file_input upload={@upload} class="sr-only" />
      </label>
    </div>
    """
  end

  defp ask_class,
    do:
      "h-8 min-w-40 flex-1 rounded-md border border-input bg-background px-2.5 text-sm outline-none placeholder:text-muted-foreground focus-visible:ring-[1.5px] focus-visible:ring-inset focus-visible:ring-ring aria-invalid:border-destructive max-md:text-base"

  defp list_class,
    do:
      "fixed inset-auto m-0 max-h-72 w-64 max-w-[calc(100vw-1rem)] overflow-y-auto rounded-md border bg-popover p-1 text-sm text-popover-foreground shadow-md animate-enter"

  defp option_class,
    do:
      "flex cursor-pointer items-center gap-2 rounded-sm px-2 py-1.5 select-none hover:bg-accent aria-selected:bg-accent aria-selected:text-accent-foreground"

  defp look("outline"),
    do: "rounded-md border border-input bg-transparent shadow-xs dark:bg-input/30"

  defp look("filled"), do: "rounded-md border border-transparent bg-muted dark:bg-input/50"
  defp look("plain"), do: "rounded-md border-0 bg-transparent"

  defp groups(tools) do
    tools
    |> Enum.chunk_by(&(&1 == "|"))
    |> Enum.reject(&(hd(&1) == "|"))
  end

  # What `/` offers: the parts that begin a line of their own.
  defp entries(tools) do
    blocks = if "block" in tools, do: ~w(paragraph h1 h2 h3), else: []

    blocks ++
      Enum.filter(~w(bullets numbers tasks quote code_block table image rule), &(&1 in tools))
  end

  defp people(list) do
    for one <- list do
      id = one[:id] || one["id"]
      person = %{id: to_string(id), label: to_string(one[:label] || one["label"] || id)}
      more = one[:description] || one["description"]
      if more, do: Map.put(person, :description, to_string(more)), else: person
    end
  end

  defp icon_of(name), do: Map.fetch!(@icons, name)

  # What people type after `/`, beside the name.
  defp words("h1"), do: "h1 title"
  defp words("h2"), do: "h2"
  defp words("h3"), do: "h3"
  defp words("bullets"), do: "ul - *"
  defp words("numbers"), do: "ol 1."
  defp words("tasks"), do: "todo []"
  defp words("quote"), do: ">"
  defp words("code_block"), do: "```"
  defp words("rule"), do: "hr ---"
  defp words(name), do: name

  defp tool_label("undo"), do: dgettext("moja_ui", "Undo")
  defp tool_label("redo"), do: dgettext("moja_ui", "Redo")
  defp tool_label("paragraph"), do: dgettext("moja_ui", "Text")
  defp tool_label("h1"), do: dgettext("moja_ui", "Heading 1")
  defp tool_label("h2"), do: dgettext("moja_ui", "Heading 2")
  defp tool_label("h3"), do: dgettext("moja_ui", "Heading 3")
  defp tool_label("bold"), do: dgettext("moja_ui", "Bold")
  defp tool_label("italic"), do: dgettext("moja_ui", "Italic")
  defp tool_label("underline"), do: dgettext("moja_ui", "Underline")
  defp tool_label("strike"), do: dgettext("moja_ui", "Strikethrough")
  defp tool_label("highlight"), do: dgettext("moja_ui", "Highlighter")
  defp tool_label("code"), do: dgettext("moja_ui", "Code")
  defp tool_label("link"), do: dgettext("moja_ui", "Link")
  defp tool_label("image"), do: dgettext("moja_ui", "Picture")
  defp tool_label("table"), do: dgettext("moja_ui", "Table")
  defp tool_label("bullets"), do: dgettext("moja_ui", "Bulleted list")
  defp tool_label("numbers"), do: dgettext("moja_ui", "Numbered list")
  defp tool_label("tasks"), do: dgettext("moja_ui", "Task list")
  defp tool_label("quote"), do: dgettext("moja_ui", "Quotation")
  defp tool_label("code_block"), do: dgettext("moja_ui", "Block of code")
  defp tool_label("rule"), do: dgettext("moja_ui", "Line across")
  defp tool_label("start"), do: dgettext("moja_ui", "Align to the start")
  defp tool_label("center"), do: dgettext("moja_ui", "Align to the centre")
  defp tool_label("end"), do: dgettext("moja_ui", "Align to the end")

  defp table_tools do
    [
      {"row_add", dgettext("moja_ui", "Add a row")},
      {"column_add", dgettext("moja_ui", "Add a column")},
      {"row_delete", dgettext("moja_ui", "Delete the row")},
      {"column_delete", dgettext("moja_ui", "Delete the column")},
      {"table_delete", dgettext("moja_ui", "Delete the table")}
    ]
  end

  defp command(%JS{ops: ops}, _target), do: encode(ops)
  defp command(event, nil), do: command(JS.push(event), nil)
  defp command(event, target), do: command(JS.push(event, target: target), nil)

  defp encode(term), do: Phoenix.json_library().encode!(term)

  defp check!(assigns) do
    unless assigns[:id], do: raise(ArgumentError, "<.rich_text> needs an `id` or a `field`")

    known = ["|", "block" | Map.keys(@icons) -- ~w(paragraph h1 h2 h3)]

    if unknown = Enum.find(assigns.tools, &(&1 not in known)) do
      raise ArgumentError,
            "<.rich_text> has no tool #{inspect(unknown)}; use some of #{Enum.join(@tools, " ")}"
    end
  end
end
