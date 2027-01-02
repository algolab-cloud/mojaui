defmodule MojaUI.Components.EmojiPicker do
  @moduledoc """
  All emoji, to search or to look through, in the letters of the person's own device.

  No picture is fetched from another site: an emoji is text, and every device draws its own. What a
  device cannot draw is left out. The list and the names are a file of their own, which the first
  picker that shows asks for. Add it to `app.js`:

      import "moja_ui/emoji"

      <.emoji_picker id="mood" on_select="mood" />

      def handle_event("mood", %{"emoji" => emoji}, socket)

  `emoji_button/1` is a button that opens it, and `emoji_reactions/1` shows the reactions to a
  message with their counts.

  ## What is sent

  `on_select` gets `%{"id" => id, "emoji" => "👋🏽", "name" => "waving hand"}`. One of your own
  has its `id` under `"custom"` too, and its label as `"emoji"`. The text comes from a browser, so
  check it before you keep it, as any other field.

  - `into` puts the emoji in a text field instead, where the cursor is: `into="#message"`. The
    field gets an `input` event, as if it was typed.
  - `field`, or `name` and `value`, makes it a field of a form.

  ## Your own

  `custom` adds pictures of yours, in a group at the front:

      <.emoji_picker id="mood" on_select="mood"
        custom={[%{id: "ship", label: "Ship it", src: ~p"/images/ship.svg", words: ~w(boat go)}]} />

  ## The language

  Names and search are in English and in Kiswahili, after the language of the page or `locale`;
  another language gets the English ones. They are those of Unicode's CLDR.

  ## Keyboard

  Pattern: Grid

  | Key | Action |
  |---|---|
  | `ArrowDown` | In the search: moves to the first emoji |
  | `Enter` | In the search: takes the first one that was found |
  | `Escape` | In the search: clears it; when it is empty, closes the popover around it |
  | `ArrowLeft`, `ArrowRight`, `ArrowUp`, `ArrowDown` | Moves between emoji; up from the first row, to the search |
  | `Home`, `End` | The first or the last one of the row |
  | `PageUp`, `PageDown` | Five rows up or down |
  | `Enter`, `Space` | Takes the emoji |
  | A letter | Goes on with the search |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Popover

  @moja_ui_name "emoji_picker"

  @groups ~w(smileys people nature food travel activities objects symbols flags)
  @quick ~w(👍 ❤️ 😂 😮 😢 🙏)

  @sizes %{
    "sm" => "[--cell:2rem] text-lg pointer-coarse:[--cell:2.5rem]",
    "default" => "[--cell:2.25rem] text-xl pointer-coarse:[--cell:2.5rem]",
    "lg" => "[--cell:2.75rem] text-2xl"
  }

  @cell "grid h-(--cell) min-w-0 cursor-pointer place-items-center rounded-md leading-none select-none " <>
          "transition-[background-color,scale] duration-(--motion-fast) hover:bg-accent active:scale-90 " <>
          "focus-visible:bg-accent focus-visible:outline-2 focus-visible:-outline-offset-2 focus-visible:outline-ring " <>
          "aria-selected:bg-primary/15 motion-reduce:transition-none"

  attr :id, :string, default: nil, doc: "Required unless `field` is given."
  attr :label, :string, default: nil, doc: "The name for a screen reader; \"Emoji\" without it."

  attr :on_select, :any,
    default: nil,
    doc:
      ~s|Event name or `%JS{}` when one is taken: `%{"id" => id, "emoji" => "👋", "name" => name}`.|

  attr :target, :any, default: nil, doc: "`phx-target` for `on_select`."

  attr :into, :string,
    default: nil,
    doc: "A selector of a text field that the emoji is put in, at the cursor."

  attr :field, Phoenix.HTML.FormField, doc: "A form field. Gives id, name and value."
  attr :name, :string, default: nil, doc: "The name the emoji is sent under in a form."
  attr :value, :string, default: nil, doc: "The emoji that is chosen now."

  attr :groups, :list,
    default: @groups,
    doc:
      "Which groups there are, in this order: `smileys`, `people`, `nature`, `food`, `travel`, `activities`, `objects`, `symbols` and `flags`."

  attr :emojis, :list, default: nil, doc: "Only these, in this order, without groups."

  attr :custom, :list,
    default: [],
    doc: "Your own: maps with `id`, `label` and `src`, and `words` that find them too."

  attr :custom_label, :string, default: nil, doc: "The name of their group."

  attr :quick, :list,
    default: [],
    doc: "A few to begin with, in one row. A button at its end shows all of them."

  attr :recent, :integer,
    default: 16,
    doc: "How many of those used last are shown first; 0 for none. This browser keeps them."

  attr :columns, :integer, default: 8
  attr :size, :string, default: "default", values: ~w(sm default lg)
  attr :search, :boolean, default: true
  attr :tabs, :string, default: "top", values: ~w(top bottom none), doc: "Where the groups are."
  attr :tones, :boolean, default: true, doc: "Whether a skin tone can be chosen."
  attr :preview, :boolean, default: true, doc: "The name of the emoji under the pointer."
  attr :locale, :string, default: nil, doc: "The language of the names; that of the page."
  attr :grid_class, :any, default: nil, doc: "On the part that scrolls. `h-96` makes it higher."
  attr :class, :any, default: nil, doc: "`w-full` makes it as wide as there is room."
  attr :rest, :global

  def emoji_picker(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id)
    |> assign(:name, assigns.name || field.name)
    |> assign(:value, assigns.value || field.value)
    |> emoji_picker()
  end

  def emoji_picker(assigns) do
    check!(assigns)
    locale = assigns.locale || Gettext.get_locale(MojaUI.Host.Gettext)
    custom = Enum.map(assigns.custom, &own/1)

    assigns =
      assigns
      |> assign(:label, assigns.label || dgettext("moja_ui", "Emoji"))
      |> assign(:locale, locale)
      |> assign(:own, custom != [] && encode(custom))
      |> assign(:tabs_list, tabs(assigns, custom))
      |> assign(:text, encode(texts(assigns)))
      |> assign(:cell, @cell)
      |> assign(:size_class, @sizes[assigns.size])
      |> assign(:select, assigns.on_select && command(assigns.on_select, assigns.target))

    ~H"""
    <div
      id={@id}
      role="group"
      aria-label={@label}
      phx-hook=".EmojiPicker"
      phx-mounted={JS.ignore_attributes(["data-state", "data-found", "data-toning"])}
      data-slot="emoji-picker"
      data-state={if @quick == [], do: "all", else: "quick"}
      data-locale={@locale}
      data-columns={@columns}
      data-groups={Enum.join(@groups, " ")}
      data-only={@emojis && Enum.join(@emojis, " ")}
      data-custom={@own}
      data-recent={@recent}
      data-into={@into}
      data-value={@value}
      data-on-select={@select}
      data-text={@text}
      data-cell={@cell}
      style={"--cols:#{@columns}"}
      class={
        cn([
          "group/emoji flex w-[calc(var(--cell)*var(--cols)+1rem)] max-w-full min-w-0 flex-col overflow-hidden rounded-lg border bg-popover text-popover-foreground",
          "data-[state=quick]:w-fit",
          @size_class,
          @class
        ])
      }
      {@rest}
    >
      <input :if={@name} type="hidden" id={"#{@id}-value"} name={@name} value={@value} data-field />
      <div id={"#{@id}-parts"} phx-update="ignore" class="flex min-h-0 min-w-0 flex-1 flex-col">
        <div
          :if={@quick != []}
          role="group"
          aria-label={dgettext("moja_ui", "Often used")}
          class="hidden items-center gap-0.5 p-1 group-data-[state=quick]/emoji:flex"
        >
          <button
            :for={emoji <- @quick}
            type="button"
            data-quick={emoji}
            class="grid size-(--cell) place-items-center rounded-md leading-none transition-[background-color,translate,scale] duration-(--motion-fast) ease-enter hover:-translate-y-0.5 hover:scale-125 focus-visible:outline-2 focus-visible:outline-offset-1 focus-visible:outline-ring active:scale-95 motion-reduce:transition-none"
          >
            {emoji}
          </button>
          <.button
            id={"#{@id}-more"}
            variant="ghost"
            size="icon"
            class="size-(--cell)"
            data-more
            label={dgettext("moja_ui", "All emoji")}
          >
            <.icon name="plus" />
          </.button>
        </div>

        <div class="flex min-h-0 flex-1 flex-col group-data-[state=quick]/emoji:hidden">
          <div :if={@search} class="p-2 pb-1">
            <div class="flex h-9 items-center gap-2 rounded-md border border-input bg-transparent px-2.5 text-sm focus-within:border-ring focus-within:ring-2 focus-within:ring-ring">
              <.icon name="search" class="size-4 shrink-0 text-muted-foreground" />
              <input
                id={"#{@id}-search"}
                type="text"
                data-search
                autocomplete="off"
                autocorrect="off"
                spellcheck="false"
                enterkeyhint="search"
                aria-label={dgettext("moja_ui", "Search emoji")}
                aria-controls={"#{@id}-grid"}
                placeholder={dgettext("moja_ui", "Search emoji")}
                class="h-full min-w-0 flex-1 bg-transparent outline-none placeholder:text-muted-foreground pointer-coarse:text-base"
              />
              <button
                type="button"
                data-clear
                hidden
                aria-label={dgettext("moja_ui", "Clear the search")}
                class="grid size-6 shrink-0 place-items-center rounded-sm text-muted-foreground hover:text-foreground focus-visible:outline-2 focus-visible:outline-offset-1 focus-visible:outline-ring"
              >
                <.icon name="x" class="size-3.5" />
              </button>
            </div>
          </div>

          <.tabs_row :if={@tabs == "top"} id={@id} list={@tabs_list} class="border-b" />

          <div
            id={"#{@id}-grid"}
            role="grid"
            aria-label={@label}
            aria-busy="true"
            data-grid
            tabindex="-1"
            class={
              cn([
                "relative h-64 min-h-0 overflow-x-hidden overflow-y-auto overscroll-contain px-2 pb-2 [scrollbar-width:thin] outline-none",
                @grid_class
              ])
            }
          >
            <div
              aria-hidden="true"
              data-waiting
              class="grid grid-cols-[repeat(var(--cols),minmax(0,1fr))] pt-7 motion-safe:animate-pulse"
            >
              <span :for={_ <- 1..(@columns * 6)} class="grid h-(--cell) place-items-center">
                <span class="size-[60%] rounded-full bg-muted"></span>
              </span>
            </div>
          </div>
          <p
            data-empty
            hidden
            class="px-4 pb-6 text-center text-sm text-balance text-muted-foreground"
          >
          </p>

          <.tabs_row :if={@tabs == "bottom"} id={@id} list={@tabs_list} class="border-t" />

          <div
            :if={@preview or @tones}
            class="flex h-12 shrink-0 items-center gap-2 border-t px-2 text-sm"
          >
            <div
              :if={@preview}
              aria-hidden="true"
              class="flex min-w-0 flex-1 items-center gap-2 group-data-toning/emoji:hidden"
            >
              <span data-preview class="grid size-8 shrink-0 place-items-center text-2xl leading-none"></span>
              <span data-preview-name class="line-clamp-2 text-xs text-muted-foreground"></span>
            </div>
            <div :if={@tones} class="ms-auto flex items-center">
              <div
                role="radiogroup"
                aria-label={dgettext("moja_ui", "Skin tone")}
                data-tones
                class="hidden group-data-toning/emoji:flex"
              >
                <button
                  :for={{tone, name} <- tones()}
                  type="button"
                  role="radio"
                  aria-checked="false"
                  aria-label={name}
                  tabindex="-1"
                  data-tone={tone}
                  class="grid size-8 place-items-center rounded-md text-lg leading-none transition-[background-color,scale,opacity] duration-(--motion-fast) hover:bg-accent focus-visible:outline-2 focus-visible:-outline-offset-2 focus-visible:outline-ring aria-checked:bg-accent motion-reduce:transition-none starting:scale-50 starting:opacity-0"
                >
                  {"✋" <> modifier(tone)}
                </button>
              </div>
              <button
                type="button"
                data-tone-open
                aria-label={dgettext("moja_ui", "Skin tone")}
                aria-expanded="false"
                class="grid size-8 place-items-center rounded-md text-lg leading-none hover:bg-accent focus-visible:outline-2 focus-visible:-outline-offset-2 focus-visible:outline-ring group-data-toning/emoji:hidden"
              >
                ✋
              </button>
            </div>
          </div>
        </div>
        <p role="status" data-status class="sr-only"></p>
      </div>
      <script :type={Phoenix.LiveView.ColocatedHook} name=".EmojiPicker">
        const STORE = "moja:emoji";
        const SKIN = ["", "\u{1F3FB}", "\u{1F3FC}", "\u{1F3FD}", "\u{1F3FE}", "\u{1F3FF}"];
        const plain = (emoji) => (emoji ?? "").replace(/[\u{FE0F}\u{1F3FB}-\u{1F3FF}]/gu, "");
        const fold = (text) => text.toLowerCase().normalize("NFD").replace(/\p{M}/gu, "");
        // What this browser keeps; without storage it lives as long as the page.
        const memory = { tone: 0, recent: [] };
        const recall = () => {
          try {
            Object.assign(memory, JSON.parse(localStorage.getItem(STORE)));
          } catch {}
          return memory;
        };
        const keep = (change) => {
          Object.assign(recall(), change);
          try {
            localStorage.setItem(STORE, JSON.stringify(memory));
          } catch {}
        };
        const calm = () => matchMedia("(prefers-reduced-motion: reduce)").matches;

        export default {
          mounted() {
            const part = (name) => this.el.querySelector(`[data-${name}]`);
            this.grid = part("grid");
            this.input = part("search");
            this.tabs = [...this.el.querySelectorAll("[data-group]")];
            this.listening = new AbortController();
            const on = (el, type, run) => el?.addEventListener(type, run.bind(this), { signal: this.listening.signal });

            on(this.el, "click", this.click);
            on(this.grid, "keydown", this.key);
            on(this.grid, "pointerover", (e) => this.look(e.target.closest("[role=gridcell]")));
            on(this.grid, "focusin", (e) => this.look(e.target.closest("[role=gridcell]")));
            on(this.grid, "scroll", this.scrolled);
            on(this.grid, "scrollend", () => { this.going = null; this.scrolled(); });
            on(this.input, "keydown", this.typing);
            on(this.input, "input", (e) => {
              // The search is not a field of the form.
              e.stopPropagation();
              this.find();
            });
            on(this.input, "change", (e) => e.stopPropagation());
            on(part("tab-list"), "keydown", this.tabKey);
            on(part("tones"), "keydown", this.toneKey);
            on(part("tones"), "focusout", (e) => {
              if (!e.currentTarget.contains(e.relatedTarget)) this.toning(false);
            });

            this.seen = this.config();
            // A picker in a closed popover asks for nothing.
            this.watch = new IntersectionObserver(([{ isIntersecting }]) => isIntersecting ? this.shown() : this.hidden());
            this.watch.observe(this.grid);
            this.watchAll = new IntersectionObserver(([{ isIntersecting }]) => isIntersecting || this.hidden());
            this.watchAll.observe(this.el);
          },

          updated() {
            const seen = this.config();
            if (seen !== this.seen && this.groups) {
              this.seen = seen;
              if (this.locale !== this.el.dataset.locale) this.groups = null, this.shown();
              else this.draw();
            }
            this.choose();
          },

          destroyed() {
            this.listening.abort();
            this.watch.disconnect();
            this.watchAll.disconnect();
          },

          config() {
            const { locale, columns, groups, only, custom, recent } = this.el.dataset;
            return [locale, columns, groups, only, custom, recent].join("\n");
          },

          text(name, values = {}) {
            const text = JSON.parse(this.el.dataset.text)[name];
            return Object.entries(values).reduce((all, [key, value]) => all.replace(`{${key}}`, value), text);
          },

          say(words) {
            this.el.querySelector("[data-status]").textContent = words;
          },

          async shown() {
            if (this.groups) {
              if (!this.grid.contains(document.activeElement)) this.recents();
              return;
            }
            if (this.loading) return;
            this.loading = true;
            this.locale = this.el.dataset.locale;
            try {
              if (!window.mojaEmoji) throw new Error('add `import "moja_ui/emoji"` to app.js');
              this.groups = await window.mojaEmoji(this.locale);
              this.failed = false;
              if (!this.listening.signal.aborted) this.draw();
            } catch (error) {
              console.error(error);
              this.failed = true;
              this.empty(this.text("failed"));
            } finally {
              this.loading = false;
            }
          },

          hidden() {
            if (this.el.checkVisibility() && this.el.offsetParent) return;
            this.toning(false);
            if (this.input?.value) {
              this.input.value = "";
              this.find();
            }
            if (this.el.querySelector("[data-quick]")) this.el.dataset.state = "quick";
          },

          // -- Drawing -------------------------------------------------------------

          draw() {
            const { groups, only, custom } = this.el.dataset;
            this.tone = recall().tone;
            this.columns = Number(this.el.dataset.columns);
            const own = JSON.parse(custom || "[]").map((one) => ({ ...one, name: one.label, emoji: one.label }));
            const known = new Map(this.groups);
            let sections = groups.split(" ").filter((key) => known.has(key)).map((key) => [key, known.get(key)]);
            if (only) {
              const all = new Map(this.groups.flatMap(([, items]) => items).map((item) => [plain(item.emoji), item]));
              sections = [["only", only.split(" ").flatMap((emoji) => {
                const item = all.get(plain(emoji));
                return item ? [item] : [];
              })]];
            }
            if (own.length) sections.unshift(["custom", own]);
            this.items = sections.flatMap(([, items]) => items);
            for (const item of this.items)
              item.find ??= [fold(item.name), ...(item.words ?? []).map(fold)];
            this.by = new Map(this.items.map((item) => [item.id ?? plain(item.emoji), item]));
            this.sections = sections.map(([key, items]) => this.section(key, items));
            this.first = null;
            this.grid.replaceChildren(...this.sections);
            this.grid.removeAttribute("aria-busy");
            this.recents();
            this.tones();
            this.choose();
            if (this.input?.value) this.find();
            else this.empty("");
            this.scrolled();
            this.look(this.at);
          },

          section(key, items) {
            const box = document.createElement("div");
            box.setAttribute("role", "rowgroup");
            box.dataset.section = key;
            const title = this.text("groups")[key];
            if (title) {
              const row = document.createElement("div");
              const head = document.createElement("div");
              row.setAttribute("role", "row");
              row.className = "sticky top-0 z-10 flex h-7 items-center bg-popover px-1 text-xs font-medium text-muted-foreground";
              head.setAttribute("role", "rowheader");
              head.textContent = title;
              row.append(head);
              box.append(row);
            } else box.className = "pt-2";
            for (let i = 0; i < items.length; i += this.columns) {
              const row = document.createElement("div");
              row.setAttribute("role", "row");
              row.dataset.row = "";
              row.className = "grid grid-cols-[repeat(var(--cols),minmax(0,1fr))]";
              row.append(...items.slice(i, i + this.columns).map((item) => this.cell(item)));
              box.append(row);
            }
            // What is out of sight costs nothing, and its height is known.
            const rows = Math.ceil(items.length / this.columns);
            box.style.contentVisibility = "auto";
            box.style.containIntrinsicBlockSize = `calc(${rows} * var(--cell) + ${title ? 1.75 : 0.5}rem)`;
            return box;
          },

          cell(item) {
            const cell = document.createElement("div");
            cell.setAttribute("role", "gridcell");
            cell.setAttribute("aria-label", item.name);
            cell.tabIndex = -1;
            cell.className = this.el.dataset.cell;
            cell.item = item;
            if (!this.el.querySelector("[data-preview]")) cell.title = item.name;
            if (item.src) {
              const picture = document.createElement("img");
              Object.assign(picture, { src: item.src, alt: "", draggable: false, loading: "lazy" });
              picture.className = "size-[1.2em] object-contain";
              cell.append(picture);
            } else cell.textContent = this.toned(item);
            return cell;
          },

          toned(item, tone = this.tone) {
            return tone && item.tone ? item.tone.replaceAll("*", SKIN[tone]) : item.emoji;
          },

          // Those used last, above the others. What is below stays where it is.
          recents() {
            const most = Number(this.el.dataset.recent);
            const items = most ? recall().recent.flatMap((key) => this.by.get(key) ?? []).slice(0, most) : [];
            const next = items.length && !this.el.dataset.only ? this.section("recent", items) : null;
            const before = this.grid.scrollHeight, top = this.grid.scrollTop;
            if (this.first) this.first.remove();
            if (next && !this.query()) this.grid.prepend(next);
            this.first = next;
            if (top > 0) this.grid.scrollTop = top + this.grid.scrollHeight - before;
            const tab = this.tabs.find((one) => one.dataset.group === "recent");
            if (tab) tab.hidden = !next;
            this.choose();
            this.start();
            this.scrolled();
          },

          // One cell takes the focus from Tab.
          start(cell = this.grid.querySelector("[role=gridcell]")) {
            if (this.at) this.at.tabIndex = -1;
            this.at = cell;
            if (cell) cell.tabIndex = 0;
          },

          choose() {
            const value = this.el.dataset.value;
            for (const cell of this.grid.querySelectorAll("[aria-selected]")) cell.removeAttribute("aria-selected");
            if (!value) return;
            for (const cell of this.grid.querySelectorAll("[role=gridcell]"))
              if (plain(cell.item.emoji) === plain(value)) cell.setAttribute("aria-selected", "true");
          },

          look(cell) {
            const big = this.el.querySelector("[data-preview]");
            if (!cell || !big || cell === this.looked) return;
            this.looked = cell;
            big.replaceChildren(...[...cell.childNodes].map((node) => node.cloneNode(true)));
            this.el.querySelector("[data-preview-name]").textContent = cell.item.name;
          },

          empty(words) {
            const box = this.el.querySelector("[data-empty]");
            box.textContent = words;
            box.hidden = !words;
            this.el.querySelector("[data-waiting]")?.toggleAttribute("hidden", !!words);
          },

          // -- Search --------------------------------------------------------------

          query() {
            return fold(this.input?.value.trim() ?? "");
          },

          find() {
            const query = this.query();
            const clear = this.el.querySelector("[data-clear]");
            if (clear) clear.hidden = !this.input.value;
            if (!this.items) return;
            this.el.toggleAttribute("data-found", !!query);
            if (!query) {
              this.grid.replaceChildren(...[this.first, ...this.sections].filter(Boolean));
              this.grid.scrollTop = 0;
              this.empty("");
              this.say("");
              this.choose();
              this.start();
              return this.scrolled();
            }
            const words = query.split(/\s+/);
            const ranked = this.items.map((item) => [this.rank(item, query, words), item]);
            // Letters inside a word count only when nothing else was found.
            const most = ranked.some(([rank]) => rank < 5) ? 5 : 9;
            const found = ranked
              .filter(([rank]) => rank < most)
              .sort(([a], [b]) => a - b)
              .map(([, item]) => item);
            this.grid.replaceChildren(...(found.length ? [this.section("found", found)] : []));
            this.grid.scrollTop = 0;
            this.empty(found.length ? "" : this.text("none"));
            this.choose();
            this.start();
            this.mark(null);
            if (found.length) this.look(this.at);
            clearTimeout(this.telling);
            this.telling = setTimeout(() => this.say(found.length ? this.text("count", { count: found.length }) : this.text("none")), 400);
          },

          // 0 is the whole name; higher is further from what was typed.
          rank(item, query, words) {
            if (!item.id && plain(item.emoji) === plain(query)) return 0;
            const [name, ...more] = item.find;
            if (name === query) return 0;
            // Your own come before the others.
            if (item.id && more.includes(query)) return 1;
            const all = name.split(/[\s:,-]+/);
            // "heart" is rather a red heart than a smiling face with hearts.
            if (words.every((word) => all.includes(word))) return 1 + Math.min(all.length, 9) / 10;
            if (more.includes(query)) return 2;
            const starts = (text, word) => text.startsWith(word) || text.includes(` ${word}`);
            if (words.every((word) => starts(name, word))) return 3;
            if (words.every((word) => item.find.some((text) => starts(text, word)))) return 4;
            return words.every((word) => word.length > 2 && item.find.some((text) => text.includes(word))) ? 5 : 9;
          },

          typing(e) {
            if (e.isComposing) return;
            if (e.key === "ArrowDown") {
              e.preventDefault();
              this.at?.focus();
            } else if (e.key === "Enter") {
              // Never the button of the form around it.
              e.preventDefault();
              if (this.query() && this.at) this.take(this.at);
            } else if (e.key === "Escape" && this.input.value) {
              e.preventDefault();
              e.stopPropagation();
              this.input.value = "";
              this.find();
            }
          },

          // -- Groups --------------------------------------------------------------

          scrolled() {
            if (!this.sections || this.query()) return;
            const all = [this.first, ...this.sections].filter(Boolean);
            const { scrollTop, scrollHeight, clientHeight } = this.grid;
            const end = scrollTop > 0 && scrollTop + clientHeight >= scrollHeight - 2;
            const now = this.going ?? (end ? all.at(-1) : all.findLast((box) => box.offsetTop <= scrollTop + 8)) ?? all[0];
            this.mark(now?.dataset.section);
          },

          mark(key) {
            let current;
            for (const tab of this.tabs) {
              const on = tab.dataset.group === key;
              if (on) current = tab;
              if (on) tab.setAttribute("aria-current", "true");
              else tab.removeAttribute("aria-current");
            }
            const open = this.tabs.filter((tab) => !tab.hidden);
            const stop = current ?? open[0];
            if (!this.tabs.includes(document.activeElement)) for (const tab of this.tabs) tab.tabIndex = tab === stop ? 0 : -1;
            const line = this.el.querySelector("[data-line]");
            if (!line) return;
            line.style.opacity = current ? 1 : 0;
            if (current) Object.assign(line.style, { width: `${current.offsetWidth}px`, left: `${current.offsetLeft}px` });
          },

          go(key) {
            if (this.input?.value) {
              this.input.value = "";
              this.find();
            }
            const box = [this.first, ...(this.sections ?? [])].find((one) => one?.dataset.section === key);
            if (!box) return;
            const most = this.grid.scrollHeight - this.grid.clientHeight;
            const top = Math.min(box.offsetTop, most);
            if (Math.abs(top - this.grid.scrollTop) > 1) {
              this.going = box;
              clearTimeout(this.arriving);
              this.arriving = setTimeout(() => { this.going = null; }, 900);
            }
            this.grid.scrollTo({ top, behavior: calm() ? "instant" : "smooth" });
            this.mark(key);
            this.start(box.querySelector("[role=gridcell]"));
          },

          tabKey(e) {
            const open = this.tabs.filter((tab) => !tab.hidden);
            const next = this.step(e, open, open.indexOf(document.activeElement));
            if (!next) return;
            for (const tab of this.tabs) tab.tabIndex = tab === next ? 0 : -1;
            next.focus();
          },

          // The one that an arrow, Home or End leads to, in a row that goes round.
          step(e, all, at) {
            const on = getComputedStyle(this.el).direction === "rtl" ? -1 : 1;
            const to = { ArrowRight: at + on, ArrowLeft: at - on, Home: 0, End: all.length - 1 }[e.key];
            if (to === undefined) return null;
            e.preventDefault();
            return all[(to + all.length) % all.length];
          },

          // -- Skin tones ----------------------------------------------------------

          tones() {
            const open = this.el.querySelector("[data-tone-open]");
            if (!open) return;
            open.textContent = `✋${SKIN[this.tone]}`;
            for (const one of this.el.querySelectorAll("[data-tone]")) {
              const on = Number(one.dataset.tone) === this.tone;
              one.setAttribute("aria-checked", String(on));
              one.tabIndex = on ? 0 : -1;
            }
          },

          toning(on) {
            const open = this.el.querySelector("[data-tone-open]");
            if (!open || this.el.hasAttribute("data-toning") === on) return;
            this.el.toggleAttribute("data-toning", on);
            open.setAttribute("aria-expanded", String(on));
            if (on) this.el.querySelector("[data-tone][aria-checked=true]")?.focus();
          },

          paint(tone) {
            this.tone = tone;
            keep({ tone });
            for (const box of [this.first, ...(this.sections ?? []), ...this.grid.children])
              for (const cell of box?.querySelectorAll("[role=gridcell]") ?? [])
                if (cell.item.tone) cell.textContent = this.toned(cell.item);
            this.looked = null;
            this.tones();
          },

          toneKey(e) {
            const all = [...this.el.querySelectorAll("[data-tone]")];
            const next = this.step(e, all, all.indexOf(document.activeElement));
            if (next) {
              this.paint(Number(next.dataset.tone));
              next.focus();
            } else if (e.key === "Escape") {
              e.preventDefault();
              e.stopPropagation();
              this.toning(false);
              this.el.querySelector("[data-tone-open]").focus();
            }
          },

          // -- Taking one ------------------------------------------------------------

          click(e) {
            const at = (name) => e.target.closest(`[data-${name}]`);
            const cell = e.target.closest("[role=gridcell]");
            if (cell) this.take(cell);
            else if (at("quick")) this.send({ emoji: at("quick").dataset.quick, name: "" }, at("quick"));
            else if (at("more")) {
              this.el.dataset.state = "all";
              (this.input ?? this.grid).focus({ preventScroll: true });
            } else if (at("clear")) {
              this.input.value = "";
              this.find();
              this.input.focus();
            } else if (at("group")) this.go(at("group").dataset.group);
            else if (at("tone-open")) this.toning(true);
            else if (at("tone")) {
              this.paint(Number(at("tone").dataset.tone));
              this.toning(false);
              this.el.querySelector("[data-tone-open]").focus();
            }
          },

          key(e) {
            const cell = e.target.closest("[role=gridcell]");
            if (!cell || e.altKey || e.isComposing) return;
            const rows = [...this.grid.querySelectorAll("[data-row]")];
            const row = rows.indexOf(cell.parentElement);
            const column = [...cell.parentElement.children].indexOf(cell);
            const rtl = getComputedStyle(this.el).direction === "rtl";
            const to = (r, c) => {
              const cells = rows[Math.max(0, Math.min(rows.length - 1, r))].children;
              return cells[Math.min(cells.length - 1, c)];
            };
            const side = (by) =>
              cell.parentElement.children[column + by] ??
              (by > 0 ? rows[row + 1]?.firstElementChild : rows[row - 1]?.lastElementChild) ?? cell;
            const all = e.ctrlKey || e.metaKey;
            let next;
            if (e.key === "ArrowRight") next = side(rtl ? -1 : 1);
            else if (e.key === "ArrowLeft") next = side(rtl ? 1 : -1);
            else if (e.key === "ArrowDown") next = to(row + 1, column);
            else if (e.key === "ArrowUp") next = row === 0 && this.input ? this.input : to(row - 1, column);
            else if (e.key === "PageDown") next = to(row + 5, column);
            else if (e.key === "PageUp") next = to(row - 5, column);
            else if (e.key === "Home") next = to(all ? 0 : row, 0);
            else if (e.key === "End") next = to(all ? rows.length - 1 : row, Infinity);
            else if (e.key === "Enter" || e.key === " ") {
              e.preventDefault();
              return e.repeat || this.take(cell);
            } else if (this.input && !all && (e.key.length === 1 || e.key === "Backspace")) return this.input.focus();
            else return;
            e.preventDefault();
            if (next === this.input) return next.focus();
            this.start(next);
            this.reveal(next);
            next.focus({ preventScroll: true });
          },

          // Into view, and not under the name of its group.
          reveal(cell) {
            const box = this.grid.getBoundingClientRect(), at = cell.getBoundingClientRect();
            const head = cell.closest("[data-section]").querySelector("[role=rowheader]") ? 28 : 8;
            if (at.top < box.top + head) this.grid.scrollTop -= box.top + head - at.top;
            else if (at.bottom > box.bottom - 8) this.grid.scrollTop += at.bottom - box.bottom + 8;
          },

          take(cell) {
            const { item } = cell;
            this.start(cell);
            this.send({ emoji: this.toned(item), name: item.name, custom: item.id }, cell);
            const key = item.id ?? plain(item.emoji);
            keep({ recent: [key, ...recall().recent.filter((one) => one !== key)].slice(0, 48) });
            // Nothing moves under the pointer.
            if (!this.query() && !this.first?.contains(cell)) {
              const focused = cell === document.activeElement;
              this.recents();
              this.start(cell);
              if (focused) cell.focus({ preventScroll: true });
            }
          },

          send(chosen, from) {
            const { into, onSelect } = this.el.dataset;
            if (!calm()) from.animate({ scale: [1, 1.45, 1] }, { duration: 260, easing: "cubic-bezier(.3,1.6,.6,1)" });
            const field = this.el.querySelector("[data-field]");
            if (field) {
              field.value = this.el.dataset.value = chosen.emoji;
              field.dispatchEvent(new Event("input", { bubbles: true }));
              this.choose();
            }
            if (into) this.write(document.querySelector(into), chosen.emoji);
            if (onSelect) {
              const value = { id: this.el.id, ...chosen };
              const ops = JSON.parse(onSelect).map(([op, args]) =>
                op === "push" ? [op, { ...args, value: { ...value, ...args.value } }] : [op, args]);
              this.liveSocket.execJS(this.el, JSON.stringify(ops));
            }
            this.say(this.text("taken", { name: chosen.name || chosen.emoji }));
          },

          write(field, text) {
            if (!field || field.disabled || field.readOnly) return;
            const [from, to] = [field.selectionStart ?? field.value.length, field.selectionEnd ?? field.value.length];
            if (field.maxLength >= 0 && field.value.length - (to - from) + text.length > field.maxLength) return;
            field.setRangeText(text, from, to, "end");
            field.dispatchEvent(new Event("input", { bubbles: true }));
          },
        };
      </script>
    </div>
    """
  end

  attr :id, :string, required: true
  attr :list, :list, required: true
  attr :class, :any, default: nil

  defp tabs_row(assigns) do
    ~H"""
    <div
      :if={@list != []}
      role="toolbar"
      aria-label={dgettext("moja_ui", "Groups of emoji")}
      aria-controls={"#{@id}-grid"}
      data-tab-list
      class={["relative flex shrink-0 px-2", @class]}
    >
      <button
        :for={{tab, n} <- Enum.with_index(@list)}
        type="button"
        data-group={tab.key}
        aria-label={tab.label}
        title={tab.label}
        tabindex={if n == 0, do: "0", else: "-1"}
        hidden={tab.key == "recent"}
        class="grid h-9 min-w-0 flex-1 place-items-center rounded-sm text-muted-foreground transition-colors duration-(--motion-fast) not-[[hidden]]:grid hover:text-foreground focus-visible:outline-2 focus-visible:-outline-offset-2 focus-visible:outline-ring aria-[current=true]:text-foreground [[hidden]]:hidden"
      >
        <.icon name={tab.icon} class="size-4" />
      </button>
      <span
        data-line
        aria-hidden="true"
        class={[
          "pointer-events-none absolute h-0.5 rounded-full bg-primary opacity-0 transition-[left,width,opacity] duration-(--motion-base) ease-enter motion-reduce:transition-none",
          if(@class == "border-t", do: "-top-px", else: "-bottom-px")
        ]}
      ></span>
    </div>
    """
  end

  attr :id, :string, required: true

  attr :label, :string,
    default: nil,
    doc: "The name of the button; \"Choose an emoji\" without it."

  attr :on_select, :any, default: nil, doc: "As on `emoji_picker`; `id` is the one of the button."
  attr :target, :any, default: nil
  attr :into, :string, default: nil, doc: "A selector of a text field that the emoji is put in."
  attr :name, :string, default: nil
  attr :value, :string, default: nil, doc: "The emoji that is chosen now. The button shows it."
  attr :custom, :list, default: []
  attr :quick, :list, default: []

  attr :keep_open, :boolean,
    default: false,
    doc: "Stays open after one is taken, for more than one."

  attr :picker, :list,
    default: [],
    doc: "Other attributes of `emoji_picker`, such as `[columns: 9]`."

  attr :variant, :string, default: "ghost", doc: "As on `button`."
  attr :size, :string, default: "icon", doc: "As on `button`."
  attr :side, :string, default: "bottom", values: ~w(top right bottom left)
  attr :align, :string, default: "start", values: ~w(start center end)
  attr :class, :any, default: nil, doc: "On the button."
  attr :rest, :global

  slot :inner_block, doc: "What is on the button, in the place of a smile."

  @doc "A button that opens the picker in a popover, which closes when one is taken."
  def emoji_button(assigns) do
    js = if assigns.on_select, do: with_id(assigns.on_select, assigns), else: %JS{}
    js = if assigns.keep_open, do: js, else: MojaUI.JS.close(js, "##{assigns.id}")

    assigns =
      assigns
      |> assign(:js, js)
      |> assign(:label, assigns.label || dgettext("moja_ui", "Choose an emoji"))

    ~H"""
    <.popover id={@id}>
      <.popover_trigger
        for={@id}
        label={@label}
        variant={@variant}
        size={@size}
        class={@class}
        {@rest}
      >
        {render_slot(@inner_block)}
        <span :if={@inner_block == [] and @value} class="text-lg leading-none">{@value}</span>
        <.icon :if={@inner_block == [] and !@value} name="smile-plus" />
      </.popover_trigger>
      <.popover_content
        for={@id}
        side={@side}
        align={@align}
        aria-label={@label}
        class="w-auto max-w-[calc(100vw-1rem)] overflow-hidden p-0"
      >
        <.emoji_picker
          id={"#{@id}-picker"}
          label={@label}
          on_select={@js}
          into={@into}
          name={@name}
          value={@value}
          custom={@custom}
          quick={@quick}
          class="border-0"
          {@picker}
        />
      </.popover_content>
    </.popover>
    """
  end

  attr :id, :string, required: true
  attr :label, :string, default: nil, doc: "\"Reactions\" without it."

  attr :reactions, :list,
    required: true,
    doc:
      "Maps with `emoji` and `count`, `mine` when the person is one of them, `names` of who they are, and `src` for a picture of yours."

  attr :on_toggle, :any,
    default: nil,
    doc:
      ~s|Event name or `%JS{}` for a press on one, and for a new one: `%{"id" => id, "emoji" => "👍"}`. Without it they only show.|

  attr :target, :any, default: nil

  attr :quick, :list,
    default: @quick,
    doc: "The first ones to choose from; `[]` shows all at once."

  attr :add, :boolean, default: true, doc: "Whether another one can be added."
  attr :custom, :list, default: []
  attr :picker, :list, default: [], doc: "Other attributes of `emoji_picker`."
  attr :class, :any, default: nil
  attr :rest, :global

  @doc "The reactions to a message, each with its count, and a button for another one."
  def emoji_reactions(assigns) do
    assigns = assign(assigns, :toggle, assigns.on_toggle && with_id(assigns.on_toggle, assigns))

    ~H"""
    <div
      id={@id}
      role="group"
      aria-label={@label || dgettext("moja_ui", "Reactions")}
      data-slot="emoji-reactions"
      class={cn(["flex flex-wrap items-center gap-1", @class])}
      {@rest}
    >
      <.reaction
        :for={reaction <- @reactions}
        :if={reaction.count > 0}
        id={@id}
        one={reaction}
        toggle={@toggle}
      />
      <.emoji_button
        :if={@add and @toggle}
        id={"#{@id}-add"}
        label={dgettext("moja_ui", "Add a reaction")}
        on_select={@toggle}
        quick={@quick}
        custom={@custom}
        picker={@picker}
        class="h-7 w-8 rounded-md text-muted-foreground pointer-coarse:h-9 pointer-coarse:w-10"
      />
    </div>
    """
  end

  attr :id, :string, required: true
  attr :one, :map, required: true
  attr :toggle, :any, required: true

  defp reaction(assigns) do
    one = assigns.one

    assigns =
      assign(assigns,
        key: "#{assigns.id}-#{Base.url_encode64(one.emoji, padding: false)}",
        mine: !!one[:mine],
        src: one[:src],
        names: one[:names],
        label:
          one.emoji <>
            ", " <>
            dngettext("moja_ui", "%{count} person", "%{count} people", one.count,
              count: one.count
            )
      )

    ~H"""
    <button
      id={@key}
      type="button"
      phx-click={@toggle && with_emoji(@toggle, @one.emoji)}
      disabled={!@toggle}
      aria-pressed={@toggle && to_string(@mine)}
      aria-label={@label}
      title={@names}
      data-slot="emoji-reaction"
      class={[
        "group/one inline-flex h-7 items-center gap-1.5 rounded-md border px-2 text-xs font-medium tabular-nums pointer-coarse:h-9",
        "transition-[background-color,border-color,scale,opacity] duration-(--motion-base) ease-enter motion-reduce:transition-none starting:scale-75 starting:opacity-0",
        "enabled:active:scale-95 focus-visible:outline-2 focus-visible:outline-offset-1 focus-visible:outline-ring",
        if(@mine,
          do: "border-primary/50 bg-primary/10 enabled:hover:bg-primary/15",
          else:
            "bg-background text-muted-foreground enabled:hover:bg-accent enabled:hover:text-accent-foreground"
        )
      ]}
    >
      <span class="text-base leading-none transition-[scale,rotate] duration-(--motion-base) ease-enter group-enabled/one:group-hover/one:scale-125 group-enabled/one:group-hover/one:-rotate-6 motion-reduce:transition-none">
        <img :if={@src} src={@src} alt="" class="size-4 object-contain" />
        {if !@src, do: @one.emoji}
      </span>
      <span class="grid overflow-hidden">
        <span
          id={"#{@key}-#{@one.count}"}
          class="transition-[translate,opacity] duration-(--motion-base) ease-enter motion-reduce:transition-none starting:translate-y-full starting:opacity-0"
        >{@one.count}</span>
      </span>
    </button>
    """
  end

  defp check!(%{id: id}) when is_binary(id), do: :ok

  defp check!(_assigns),
    do: raise(ArgumentError, "emoji_picker needs an `id`, or a `field` that has one")

  defp own(%{id: id, label: label, src: src} = one),
    do: %{id: to_string(id), label: label, src: src, words: Map.get(one, :words, [])}

  defp tabs(%{tabs: "none"}, _custom), do: []
  defp tabs(%{emojis: [_ | _]}, _custom), do: []

  defp tabs(assigns, custom) do
    names = names(assigns)

    keys =
      if(assigns.recent > 0, do: ["recent"], else: []) ++
        if(custom == [], do: [], else: ["custom"]) ++ assigns.groups

    for key <- keys, do: %{key: key, icon: group_icon(key), label: names[key]}
  end

  defp group_icon("recent"), do: "clock"
  defp group_icon("custom"), do: "sparkles"
  defp group_icon("smileys"), do: "smile"
  defp group_icon("people"), do: "hand"
  defp group_icon("nature"), do: "leaf"
  defp group_icon("food"), do: "utensils"
  defp group_icon("travel"), do: "plane"
  defp group_icon("activities"), do: "trophy"
  defp group_icon("objects"), do: "lightbulb"
  defp group_icon("symbols"), do: "hash"
  defp group_icon("flags"), do: "flag"

  defp names(assigns) do
    %{
      "recent" => dgettext("moja_ui", "Used last"),
      "custom" => assigns.custom_label || dgettext("moja_ui", "Our own"),
      "smileys" => dgettext("moja_ui", "Smileys and feelings"),
      "people" => dgettext("moja_ui", "People and body"),
      "nature" => dgettext("moja_ui", "Animals and nature"),
      "food" => dgettext("moja_ui", "Food and drink"),
      "travel" => dgettext("moja_ui", "Travel and places"),
      "activities" => dgettext("moja_ui", "Activities"),
      "objects" => dgettext("moja_ui", "Objects"),
      "symbols" => dgettext("moja_ui", "Symbols"),
      "flags" => dgettext("moja_ui", "Flags"),
      "found" => dgettext("moja_ui", "Found")
    }
  end

  defp texts(assigns) do
    %{
      groups: names(assigns),
      none: dgettext("moja_ui", "No emoji found"),
      count: dgettext("moja_ui", "{count} found"),
      taken: dgettext("moja_ui", "{name} chosen"),
      failed: dgettext("moja_ui", "The emoji could not be loaded.")
    }
  end

  defp tones do
    [
      {0, dgettext("moja_ui", "No skin tone")},
      {1, dgettext("moja_ui", "Light skin tone")},
      {2, dgettext("moja_ui", "Medium-light skin tone")},
      {3, dgettext("moja_ui", "Medium skin tone")},
      {4, dgettext("moja_ui", "Medium-dark skin tone")},
      {5, dgettext("moja_ui", "Dark skin tone")}
    ]
  end

  defp modifier(0), do: ""
  defp modifier(tone), do: <<0x1F3FA + tone::utf8>>

  # The event with the id of the whole, not of the picker in it.
  defp with_id(%JS{} = js, _assigns), do: js

  defp with_id(event, %{id: id, target: nil}), do: JS.push(event, value: %{id: id})
  defp with_id(event, %{id: id, target: to}), do: JS.push(event, value: %{id: id}, target: to)

  # The emoji goes with every event of the command.
  defp with_emoji(%JS{ops: ops}, emoji) do
    %JS{
      ops:
        Enum.map(ops, fn
          ["push", args] ->
            ["push", Map.update(args, :value, %{emoji: emoji}, &Map.put(&1, :emoji, emoji))]

          op ->
            op
        end)
    }
  end

  defp command(%JS{ops: ops}, _target), do: encode(ops)
  defp command(event, nil), do: command(JS.push(event), nil)
  defp command(event, target), do: command(JS.push(event, target: target), nil)

  defp encode(term), do: Phoenix.json_library().encode!(term)
end
