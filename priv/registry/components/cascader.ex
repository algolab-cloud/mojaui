defmodule MojaUI.Components.Cascader do
  @moduledoc """
  A choice through several levels, such as a region, a district and a ward.

  Built on `popover` (`import "moja_ui/popover"`), with a small colocated hook for the levels.

      <.cascader
        id="place"
        name="place"
        levels={["Region", "District", "Ward"]}
        options={[
          {"Dar es Salaam", "dar", [{"Ilala", "ilala", [{"Upanga", "upanga"}, {"Kariakoo", "kariakoo"}]}]},
          {"Zanzibar", "znz"}
        ]}
      />

  An option is `{label, value}` or `{label, value, children}`, or a map with `:label`, `:value`,
  `:children` and `:disabled`. The branches need not be equally deep. A press on an option with
  children opens the next level, and the button at the top leads back. A press on one without
  children chooses it.

  The search looks through every level at once and shows where each result belongs.

  `view="columns"` shows the levels side by side, where there is room for them; on a phone they
  stay one after the other.

  ## The value

  The form gets the `value` of the option that was chosen, and nothing of the levels above. So
  every value must be the only one of its kind in the whole tree; two that are the same raise
  an `ArgumentError`. `path/2` gives the options on the way to a value, for a sentence or a check:

      path(options, "upanga")
      #=> [{"Dar es Salaam", "dar"}, {"Ilala", "ilala"}, {"Upanga", "upanga"}]

  A value that is not in the tree is no value. With `any_level` a whole region or district can be
  chosen too.

  The tree is sent to the browser once, so it suits some thousands of options. For more, search on
  the server with a `combobox`.

  ## The server owns the value

  A new value from the server is shown with no event. An open level and a typed search stay
  through a patch. When the server may refuse a choice, add `data-moja-controlled`: the button then goes
  back to the server's value if that did not change.

  ## Keyboard

  Pattern: Dialog (non-modal)

  | Key | Action |
  |---|---|
  | `Enter`, `Space` | On the button: opens the levels. On an option: opens its level, or chooses it |
  | `ArrowDown`, `ArrowUp` | Moves through the options, from the search field too |
  | `ArrowRight` | Opens the level of the option (`ArrowLeft` in right-to-left text) |
  | `ArrowLeft`, `Backspace` | On an option: one level back (`ArrowRight` in right-to-left text) |
  | `Home`, `End` | Moves to the first or the last option |
  | `Escape` | Closes, with no change |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Input, only: [input: 1]
  import MojaUI.Components.Popover, only: [popover: 1, popover_content: 1, popover_trigger: 1]

  @moja_ui_name "cascader"

  # The box of an input and a select: a field, not an action.
  @field_look "border-input bg-transparent transition-[color,box-shadow] hover:bg-transparent " <>
                "hover:text-foreground active:scale-100 dark:bg-input/30 dark:hover:bg-input/50"
  @default_size MojaUI.default(:size, "default")

  attr :id, :string,
    default: nil,
    doc: "Required unless `field` is given. The ids of the parts come from it."

  attr :name, :string, doc: "The name the value is sent under. With `field`, it comes from it."
  attr :value, :any, doc: "The value of the chosen option. With `field`, it comes from it."

  attr :field, Phoenix.HTML.FormField,
    doc: "A form field, such as `@form[:ward]`. Gives id, name, value and `aria-invalid`."

  attr :options, :list,
    required: true,
    doc: "`{label, value}`, `{label, value, children}`, or maps. See the text above."

  attr :levels, :list,
    default: [],
    doc: "The names of the levels, from the top: `[\"Region\", \"District\", \"Ward\"]`."

  attr :view, :string,
    default: "steps",
    values: ~w(steps columns),
    doc: "One level after the other, or side by side."

  attr :any_level, :boolean,
    default: false,
    doc: "Lets an option with children be chosen itself."

  attr :searchable, :boolean, default: true, doc: "Adds the search through all levels."
  attr :clearable, :boolean, default: false, doc: "Adds a button that takes the choice back."

  attr :show, :string,
    default: "path",
    values: ~w(path last),
    doc: "On the button: the whole way to the option, or only the option."

  attr :size, :string, default: @default_size, values: ~w(sm default lg)

  attr :placeholder, :string,
    default: nil,
    doc: "While nothing is chosen. Defaults to the translated \"Select an option\"."

  attr :label, :string,
    default: nil,
    doc: "The accessible name. Inside `<.field>`, its label names the button."

  attr :disabled, :boolean, default: false

  attr :on_change, :any,
    default: nil,
    doc:
      ~s(Event name or `%JS{}` outside a form: `%{"id" => id, "value" => value, "path" => values}`.)

  attr :target, :any, default: nil, doc: "`phx-target` for `on_change`."
  attr :class, :any, default: nil, doc: "Merged onto the button."
  attr :rest, :global, doc: "Spread on the root: `aria-*`, `data-*`."

  def cascader(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id)
    |> assign(:rest, if(errors == [], do: assigns.rest, else: invalid(assigns.rest)))
    |> assign_new(:name, fn -> field.name end)
    |> assign_new(:value, fn -> field.value end)
    |> cascader()
  end

  def cascader(%{id: nil}) do
    raise ArgumentError, "cascader needs an `id` (or a `field`), because its hook does"
  end

  def cascader(assigns) do
    tree = Enum.map(assigns.options, &option/1)
    unique!(tree)
    way = way(tree, to_text(assigns[:value]))
    {last, _value} = List.last(way) || {nil, nil}

    assigns =
      assigns
      |> assign_new(:name, fn -> nil end)
      |> assign(:value, if(way == [], do: "", else: way |> List.last() |> elem(1)))
      |> assign(:tree, JSON.encode!(tree))
      |> assign(:shown, if(assigns.show == "path", do: write(way), else: last))
      |> assign(:placeholder, assigns.placeholder || dgettext("moja_ui", "Select an option"))
      |> assign(:change, to_js(assigns.on_change, assigns.target))
      |> assign(:height, height(assigns.size))
      |> assign(:field_look, @field_look)
      |> assign(name_group(assigns))
      |> assign(
        :texts,
        JSON.encode!(%{
          results: dgettext("moja_ui", "Results: %{count}", count: "{count}"),
          whole: dgettext("moja_ui", "All of %{name}", name: "{name}"),
          options: dgettext("moja_ui", "Options")
        })
      )

    ~H"""
    <div
      id={"#{@id}-cascader"}
      role="group"
      phx-hook=".Cascader"
      data-slot="cascader"
      data-moja-value={@value}
      data-moja-id={@id}
      data-tree={@tree}
      data-levels={JSON.encode!(@levels)}
      data-view={@view}
      data-any-level={@any_level}
      data-show={@show}
      data-placeholder={@placeholder}
      data-disabled={@disabled}
      data-text={@texts}
      data-on-change={@change}
      class="group/cascader relative w-full"
      {@rest}
    >
      <span id={"#{@id}-value"} phx-update="ignore" hidden>
        <%!-- No `type="hidden"`: LiveView counts such a field as used from the start, so after a
             lost connection its error would show before anyone chose. --%>
        <input
          type="text"
          id={@id}
          name={@name}
          value={@value}
          disabled={@disabled}
          autocomplete="off"
          tabindex="-1"
          hidden
        />
      </span>
      <%!-- A disabled fieldset disables the buttons in it. --%>
      <fieldset disabled={@disabled} class="contents">
        <.popover id={"#{@id}-popover"}>
          <.popover_trigger
            for={"#{@id}-popover"}
            variant="outline"
            class={[
              @field_look,
              "w-full justify-start px-3 font-normal group-aria-invalid/cascader:border-destructive",
              @height,
              @clearable && "pe-16",
              @class
            ]}
            aria-labelledby={@trigger_labelledby && "#{@trigger_labelledby} #{@id}-text"}
            aria-describedby={@rest[:"aria-describedby"]}
          >
            <span :if={!@trigger_labelledby && @label} class="sr-only">{@label}:</span>
            <span
              id={"#{@id}-text"}
              data-shown
              data-empty={@value == ""}
              class="min-w-0 flex-1 truncate text-start data-empty:text-muted-foreground"
            >{@shown || @placeholder}</span>
            <.icon name="chevrons-up-down" class="opacity-50" />
          </.popover_trigger>
          <.popover_content
            for={"#{@id}-popover"}
            class={[
              "p-0",
              if(@view == "columns",
                do: "w-auto max-w-[calc(100vw-1rem)]",
                else: "w-[var(--anchor-width)] min-w-72"
              )
            ]}
          >
            <div id={"#{@id}-panel"} phx-update="ignore" data-panel data-slot="cascader-panel">
              <div :if={@searchable} class="border-b p-1.5">
                <.input
                  id={"#{@id}-search"}
                  type="text"
                  size="sm"
                  data-search
                  autocomplete="off"
                  spellcheck="false"
                  placeholder={dgettext("moja_ui", "Search…")}
                  aria-label={dgettext("moja_ui", "Search all levels")}
                />
              </div>
              <div data-head hidden class="flex min-h-9 items-center gap-1 border-b px-1 text-sm">
                <.button
                  id={"#{@id}-back"}
                  variant="ghost"
                  size="icon-sm"
                  label={dgettext("moja_ui", "Back")}
                  data-back
                >
                  <.icon name="chevron-left" class="rtl:-scale-x-100" />
                </.button>
                <span data-title class="truncate font-medium"></span>
              </div>
              <div data-columns class="flex max-w-full overflow-x-auto"></div>
              <p data-none hidden class="px-3 py-3 text-sm text-muted-foreground">
                {dgettext("moja_ui", "No results")}
              </p>
              <span data-status role="status" class="sr-only"></span>
              <template data-row>
                <li>
                  <button
                    type="button"
                    class={[
                      "group/row flex min-h-8 w-full cursor-default items-center gap-2 rounded-sm px-2 py-1 text-start text-sm",
                      "outline-hidden hover:bg-accent hover:text-accent-foreground",
                      "focus-visible:bg-accent focus-visible:text-accent-foreground",
                      "aria-expanded:bg-accent/60 disabled:pointer-events-none disabled:opacity-50"
                    ]}
                  >
                    <span class="grid min-w-0 flex-1">
                      <span data-label class="truncate"></span>
                      <span data-above class="truncate text-xs text-muted-foreground empty:hidden"></span>
                    </span>
                    <.icon name="check" class="hidden group-aria-[current]/row:block" />
                    <.icon
                      name="chevron-right"
                      class="hidden text-muted-foreground group-data-more/row:block rtl:-scale-x-100"
                    />
                  </button>
                </li>
              </template>
            </div>
          </.popover_content>
        </.popover>
        <button
          :if={@clearable}
          type="button"
          data-clear
          hidden={@value == ""}
          aria-label={dgettext("moja_ui", "Clear selection")}
          class="absolute end-9 top-1/2 flex size-6 -translate-y-1/2 items-center justify-center rounded-sm text-muted-foreground hover:text-foreground"
        >
          <.icon name="x" class="size-3.5" />
        </button>
      </fieldset>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Cascader">
      // Draws the levels from the tree. The panel and the hidden input are this hook's; the
      // server's value comes in through `data-moja-value`, with no event back.
      export default {
        mounted() {
          this.input = document.getElementById(this.el.dataset.mojaId);
          this.panel = this.el.querySelector("[data-panel]");
          this.server = this.el.dataset.mojaValue || "";
          this.sent = new Map();
          this.plant();
          this.adopt(this.server);

          for (const type of ["input", "change"])
            this.el.addEventListener(type, (e) => {
              if (e.target === this.input) return;
              e.stopPropagation();
              if (type === "input") this.draw();
            });
          this.el.addEventListener("click", (e) => this.click(e));
          this.el.addEventListener("keydown", (e) => this.key(e));
          this.el.addEventListener("beforetoggle", (e) => this.toggled(e, true), true);
          this.el.addEventListener("toggle", (e) => this.toggled(e, false), true);
          // Opened again while it was still closing: the browser tells no toggle then.
          this.el.addEventListener("moja:open-change", (e) => {
            if (!e.detail.open || !this.panel.closest("[popover]")?.matches(":popover-open")) return;
            this.fresh();
            setTimeout(() => this.used || this.rest(this.input.value));
          });
          this.wide = matchMedia("(min-width: 40rem)");
          this.resized = () => this.panel.checkVisibility() && this.draw();
          this.wide.addEventListener("change", this.resized);
          this.reset = (e) => e.target.contains(this.el) && setTimeout(() => this.adopt(this.server));
          document.addEventListener("reset", this.reset);
          // LiveView's mark on an input goes with the server's answer to its change.
          this.answers = new MutationObserver(() => {
            if (this.input.hasAttribute("data-phx-ref-lock")) return;
            if (!this.el.hasAttribute("data-moja-controlled")) return;
            const server = this.el.dataset.mojaValue || "";
            if (this.input.value !== server) this.adopt(server);
          });
          this.answers.observe(this.input, { attributeFilter: ["data-phx-ref-lock"] });
        },

        updated() {
          this.input.disabled = "disabled" in this.el.dataset;
          if (this.source !== this.el.dataset.tree) this.plant();
          const server = this.el.dataset.mojaValue || "";
          if (server !== this.server) {
            this.server = server;
            // The choice of a moment ago, given back after another one, is no news.
            const at = this.sent.get(server);
            if (!(at && Date.now() - at < 3000) && server !== this.input.value)
              return this.adopt(server);
          }
          this.show();
        },

        destroyed() {
          document.removeEventListener("reset", this.reset);
          this.wide.removeEventListener("change", this.resized);
          this.answers.disconnect();
        },

        // Every option knows the one above it.
        plant() {
          this.source = this.el.dataset.tree;
          this.known = new Map();
          const walk = (options, above) => {
            for (const option of options) {
              option.above = above;
              this.known.set(option.value, option);
              walk(option.children, option);
            }
          };
          this.tree = JSON.parse(this.source);
          walk(this.tree, null);
          // The levels that were open, as far as they are still there.
          this.open = this.open ? this.known.get(this.open.value) : null;
          if (this.panel.checkVisibility()) this.draw();
        },

        way(option) {
          const way = [];
          for (let at = option; at; at = at.above) way.unshift(at);
          return way;
        },

        chosen() {
          return this.known.get(this.input.value);
        },

        adopt(value) {
          this.sent.clear();
          this.input.value = value;
          this.show();
          if (this.panel.checkVisibility()) this.draw();
        },

        // The button.
        show() {
          const chosen = this.chosen(), shown = this.el.querySelector("[data-shown]");
          const way = this.way(chosen).map((o) => o.label);
          shown.textContent = !chosen
            ? this.el.dataset.placeholder
            : this.el.dataset.show === "path"
              ? way.join(" / ")
              : way.at(-1);
          shown.toggleAttribute("data-empty", !chosen);
          const clear = this.el.querySelector("[data-clear]");
          if (clear) clear.hidden = !chosen;
        },

        choose(value) {
          if (value !== this.input.value) {
            this.input.value = value;
            this.sent.set(value, Date.now());
            this.show();
            this.input.dispatchEvent(new Event("input", { bubbles: true }));
            this.tell(value);
          }
          this.panel
            .closest("[data-moja-root]")
            .dispatchEvent(new CustomEvent("moja:close", { bubbles: true }));
        },

        tell(value) {
          if (!this.el.dataset.onChange) return;
          const path = this.way(this.chosen()).map((o) => o.value);
          const more = { id: this.el.dataset.mojaId, value, path };
          const ops = JSON.parse(this.el.dataset.onChange).map(([op, args]) =>
            op === "push" ? [op, { ...args, value: { ...args.value, ...more } }] : [op, args],
          );
          this.js().exec(JSON.stringify(ops));
        },

        columns() {
          return this.el.dataset.view === "columns" && this.wide.matches;
        },

        // The level or the levels that are open, or what the search finds.
        draw() {
          const text = JSON.parse(this.el.dataset.text);
          const levels = JSON.parse(this.el.dataset.levels);
          const wanted = this.search()?.value.trim().toLocaleLowerCase() ?? "";
          const box = this.panel.querySelector("[data-columns]");
          const way = this.way(this.open), side = this.columns();
          const name = (depth) => levels[depth] ?? text.options;
          let lists, count;
          if (wanted) {
            // What begins with the text comes first.
            const found = [...this.known.values()]
              .filter((o) => (o.children.length === 0 || this.any()) && !o.disabled)
              .filter((o) => o.label.toLocaleLowerCase().includes(wanted))
              .sort(
                (a, b) =>
                  b.label.toLocaleLowerCase().startsWith(wanted) -
                  a.label.toLocaleLowerCase().startsWith(wanted),
              );
            count = found.length;
            lists = [this.list(found.slice(0, 100).map((o) => this.row(o, "found")), text.options)];
          } else {
            const all = [null, ...way].map((above, depth) => {
              const options = above ? above.children : this.tree;
              const rows = options.map((o) => this.row(o, way[depth] === o ? "open" : ""));
              if (above && this.any() && !above.disabled)
                rows.unshift(this.row(above, "whole", text.whole.replace("{name}", above.label)));
              return this.list(rows, name(depth), side);
            });
            lists = side ? all : all.slice(-1);
          }
          box.replaceChildren(...lists);
          box.hidden = count === 0;
          this.panel.querySelector("[data-none]").hidden = count !== 0;
          const head = this.panel.querySelector("[data-head]");
          head.hidden = !!wanted || side || !this.open;
          head.querySelector("[data-title]").textContent = this.open?.label ?? "";
          this.panel.querySelector("[data-status]").textContent = wanted
            ? text.results.replace("{count}", count)
            : [this.open?.label, name(way.length)].filter(Boolean).join(": ");
          if (side) box.scrollLeft = box.scrollWidth * (this.rtl() ? -1 : 1);
        },

        list(rows, name, side) {
          const list = document.createElement("ul");
          list.setAttribute("aria-label", name);
          list.className =
            "max-h-64 min-w-0 overflow-y-auto p-1 " + (side ? "w-44 shrink-0 not-first:border-s" : "flex-1");
          list.append(...rows);
          return list;
        },

        row(option, how, label = option.label) {
          const row = this.panel.querySelector("[data-row]").content.cloneNode(true).firstElementChild;
          const button = row.querySelector("button");
          button.dataset.value = option.value;
          button.disabled = !!option.disabled;
          row.querySelector("[data-label]").textContent = label;
          const more = option.children.length > 0 && how !== "whole" && how !== "found";
          button.toggleAttribute("data-more", more);
          button.toggleAttribute("data-take", !more);
          if (more) button.setAttribute("aria-expanded", String(how === "open"));
          const way = this.way(this.chosen());
          // The chosen one, and the ones that lead to it.
          if (more ? way.includes(option) : option === way.at(-1))
            button.setAttribute("aria-current", "true");
          if (how === "found")
            row.querySelector("[data-above]").textContent = this.way(option.above)
              .map((o) => o.label)
              .join(" / ");
          return row;
        },

        any() {
          return "anyLevel" in this.el.dataset;
        },

        search() {
          return this.panel.querySelector("[data-search]");
        },

        rtl() {
          return getComputedStyle(this.el).direction === "rtl";
        },

        // Each opening starts at the choice, with no search.
        fresh() {
          if (this.search()) this.search().value = "";
          this.open = this.chosen()?.above ?? null;
          this.used = false;
          this.draw();
        },

        toggled(e, before) {
          if (!e.target.contains(this.panel) || e.newState !== "open") return;
          if (before) return this.fresh();
          // The popover gave the focus a moment ago; a key that was pressed since then counts.
          if (!this.used) this.rest(this.input.value);
        },

        rows() {
          return [...this.panel.querySelectorAll("[data-columns] button:not(:disabled)")];
        },

        // The focus goes to an option of the last list: a certain one, or its first.
        rest(value) {
          const last = this.panel.querySelector("[data-columns] > ul:last-child");
          const rows = [...last.querySelectorAll("button:not(:disabled)")];
          const row = rows.find((r) => r.dataset.value === value) ?? rows[0];
          row?.focus({ preventScroll: true });
          row?.scrollIntoView({ block: "nearest", inline: "nearest" });
        },

        enter(option) {
          this.open = option;
          this.draw();
          this.rest(this.input.value);
        },

        back() {
          const from = this.open;
          if (!from) return;
          this.open = from.above;
          this.draw();
          this.rest(from.value);
        },

        click(e) {
          if (e.target.closest("[data-clear]")) {
            this.choose("");
            return this.el.querySelector("[id$=-trigger-button]").focus();
          }
          if (e.target.closest("[data-back]")) return this.back();
          const row = e.target.closest("[data-columns] button");
          if (!row) return;
          const option = this.known.get(row.dataset.value);
          if (row.hasAttribute("data-take")) this.choose(option.value);
          else this.enter(option);
        },

        key(e) {
          if (!this.panel.contains(e.target)) return;
          this.used = true;
          const searching = e.target === this.search();
          const row = e.target.closest("[data-columns] button");
          if (e.key === "Enter" && searching) {
            // Never the form around it. The first result is taken.
            e.preventDefault();
            if (this.search().value.trim()) this.rows()[0]?.click();
            return;
          }
          if (!searching && !row) return;
          const rows = row ? [...row.closest("ul").querySelectorAll("button:not(:disabled)")] : this.rows();
          const at = rows.indexOf(row);
          const [into, out] = this.rtl() ? ["ArrowLeft", "ArrowRight"] : ["ArrowRight", "ArrowLeft"];
          let to = null;
          if (e.key === "ArrowDown") to = rows[at + 1] ?? rows[0];
          else if (e.key === "ArrowUp") to = at > 0 ? rows[at - 1] : (row && this.search()) || rows.at(-1);
          else if (row && e.key === "Home") to = rows[0];
          else if (row && e.key === "End") to = rows.at(-1);
          else if (row && e.key === into && row.hasAttribute("data-more")) {
            e.preventDefault();
            return this.enter(this.known.get(row.dataset.value));
          } else if (row && (e.key === out || e.key === "Backspace")) {
            e.preventDefault();
            if (this.search()?.value) return;
            // From an earlier column, the levels after it close.
            const above = this.known.get(row.dataset.value)?.above;
            if (this.columns() && above !== this.open) this.open = above;
            return this.back();
          }
          if (!to) return;
          e.preventDefault();
          to.focus({ preventScroll: true });
          to.scrollIntoView({ block: "nearest", inline: "nearest" });
        },
      };
    </script>
    """
  end

  @doc """
  The options on the way to `value`, as `{label, value}` from the top. `[]` when it is not in the tree.
  """
  @spec path(list(), term()) :: [{String.t(), String.t()}]
  def path(options, value), do: options |> Enum.map(&option/1) |> way(to_text(value))

  defp way(_tree, ""), do: []

  defp way(tree, value) do
    Enum.find_value(tree, [], fn option ->
      here = {option.label, option.value}

      cond do
        option.value == value -> [here]
        (way = way(option.children, value)) != [] -> [here | way]
        true -> nil
      end
    end)
  end

  defp write([]), do: nil
  defp write(way), do: Enum.map_join(way, " / ", &elem(&1, 0))

  defp option({label, value}), do: option({label, value, []})

  defp option({label, value, children}),
    do: option(%{label: label, value: value, children: children})

  defp option(%{label: label, value: value} = option) do
    %{
      label: to_string(label),
      value: to_text(value),
      children: Enum.map(option[:children] || [], &option/1),
      disabled: option[:disabled] == true
    }
  end

  defp option(text), do: option({text, text, []})

  defp unique!(tree) do
    values = values(tree)

    case values -- Enum.uniq(values) do
      [] ->
        :ok

      [twice | _] ->
        raise ArgumentError,
              "cascader: the value #{inspect(twice)} stands more than once in the tree; " <>
                "the form gets the value alone, so each must be the only one"
    end
  end

  defp values(tree), do: Enum.flat_map(tree, &[&1.value | values(&1.children)])

  defp to_text(nil), do: ""
  defp to_text(value), do: to_string(value)

  defp height("sm"), do: "h-8 text-sm"
  defp height("default"), do: "h-9 text-sm"
  defp height("lg"), do: "h-10 text-base"

  # `<.field>` passes `aria-describedby`, also when it is empty, and its label has
  # the id `<id>-label`: that label names the group and the button.
  defp name_group(%{rest: rest} = assigns) do
    named = rest[:"aria-labelledby"]

    cond do
      assigns.label ->
        %{rest: Map.put(rest, :"aria-label", assigns.label), trigger_labelledby: nil}

      named ->
        %{trigger_labelledby: named}

      Map.has_key?(rest, :"aria-describedby") ->
        by = "#{assigns.id}-label"
        %{rest: Map.put(rest, :"aria-labelledby", by), trigger_labelledby: by}

      true ->
        raise ArgumentError, "cascader needs a `label`, its accessible name, outside a `<.field>`"
    end
  end

  defp invalid(rest), do: Map.put_new(rest, :"aria-invalid", "true")

  defp to_js(nil, _target), do: nil
  defp to_js(%JS{} = js, _target), do: js
  defp to_js(event, nil), do: JS.push(event)
  defp to_js(event, target), do: JS.push(event, target: target)
end
