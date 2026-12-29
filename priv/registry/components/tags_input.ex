defmodule MojaUI.Components.TagsInput do
  @moduledoc """
  A field for a list of short words: each one typed becomes a tag that can be removed.

  Markup plus a colocated hook (`.TagsInput`), no UI SDK. There is no APG
  pattern for it. The box is `input`'s, and grows as tags wrap.

      <.field :let={c} field={@form[:tags]} label="Topics">
        <.tags_input {c} max={5} />
      </.field>

  `variant` (`outline`, `filled`, `underline`) and `size` (`sm`, `default`, `lg`) are those of
  `input`. With `animate` a new tag rises into its place, and when one is removed the
  others slide to close the gap.

  ## Adding and removing

  `Enter` or a comma adds the typed word. Pasted text with commas, semicolons,
  tabs or new lines is split into several tags. What is still typed when the
  field is left is added too. A word that is already there (in any letter case)
  is refused, and so is one more than `max`; the field says why.

  A tag is removed with its button, or the last one with `Backspace` in the
  empty field.

  ## What the form sends

  An ordinary list under `name[]`, so a field `post[tags]` arrives as
  `%{"post" => %{"tags" => ["a", "b"]}}`. With no tags it sends `[""]`, as
  Phoenix's own checkbox groups do; `Ecto.Changeset.cast/4` turns that into an
  empty list.

  ## Suggestions

  `suggestions` draws a row of buttons under the field; one already chosen is
  hidden. To have the server search while the person types, set `on_search`: it
  receives `%{"id" => id, "q" => text}` and the server answers by assigning
  other `suggestions`.

  ## The server owns the value

  `value` (or the form field's value) reaches the page through `data-moja-value`.
  Tags added in the browser stay across patches; they are replaced only when the
  server's list has changed since the last patch. Writing the server's list
  sends no event.

  ## Keyboard

  Pattern: none

  | Key | Action |
  |---|---|
  | `Enter`, `,` | Adds the typed word as a tag; `Enter` in an empty field submits the form |
  | `Backspace` | In an empty field, removes the last tag |
  | `Tab`, `Shift+Tab` | Moves between the field, the remove buttons and the suggestions |
  | `Enter`, `Space`, `Backspace`, `Delete` | On a remove button, removes that tag |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "tags_input"

  # The values are hidden text inputs, not `type="hidden"`: LiveView counts a
  # hidden input as always used, so an error would show before anyone typed.

  # Stands for the tag in the texts the browser fills in.
  @slot "__tag__"

  @box "flex min-h-9 w-full min-w-0 cursor-text flex-wrap items-center gap-1 rounded-md " <>
         "border border-input bg-transparent px-2 py-1 shadow-xs " <>
         "transition-[color,box-shadow] motion-reduce:transition-none dark:bg-input/30 " <>
         "has-[input:focus-visible]:ring-[1.5px] has-[input:focus-visible]:ring-inset " <>
         "has-[input:focus-visible]:ring-ring " <>
         "has-[input[aria-invalid=true]]:border-destructive " <>
         "has-[input[aria-invalid=true]:focus-visible]:ring-destructive " <>
         "has-[input:disabled]:cursor-not-allowed has-[input:disabled]:opacity-50"

  # The rows start at the top and the space above and below fills the least height, so
  # a second row does not move the first. The default size without `animate` keeps the
  # space it always had, where one row is centred and moves 1 px when a second comes.
  @steady "content-start py-1.25"

  @styles [
    base: @box,
    variants: [
      size: %{
        "default" => "",
        "sm" => "min-h-8 content-start py-0.75",
        "lg" => "min-h-10 content-start px-2.5 py-1.75"
      },
      variant: %{
        "outline" => "",
        "filled" => "border-transparent bg-muted shadow-none dark:bg-input/50",
        "underline" =>
          "rounded-b-none border-x-0 border-t-0 border-muted-foreground px-1 shadow-none dark:bg-transparent"
      }
    ],
    defaults: [variant: "outline", size: MojaUI.default(:size, "default")]
  ]

  @field_class "h-6 min-w-24 flex-1 bg-transparent px-1 text-base outline-none " <>
                 "placeholder:text-muted-foreground disabled:cursor-not-allowed md:text-sm " <>
                 "pointer-coarse:h-8"

  @tag_class "inline-flex h-6 max-w-full items-center gap-1 rounded-sm border bg-secondary ps-2 " <>
               "text-xs font-medium text-secondary-foreground pointer-coarse:h-8"

  @remove_class "inline-flex h-full w-6 shrink-0 items-center justify-center rounded-sm " <>
                  "text-muted-foreground hover:text-foreground focus-visible:-outline-offset-2 " <>
                  "disabled:pointer-events-none pointer-coarse:w-8"

  @suggestion_class "inline-flex h-7 items-center gap-1 rounded-sm border border-input px-2 " <>
                      "text-xs hover:bg-accent hover:text-accent-foreground " <>
                      "disabled:pointer-events-none disabled:opacity-50 pointer-coarse:h-10"

  attr :id, :string,
    default: nil,
    doc:
      "The text field's id, so a `<label for>` names it. Required unless `field` is given. " <>
        "The hook's element is `\"\#{id}-root\"`."

  attr :name, :string,
    doc: "The list is sent under this name with `[]`. With `field`, it comes from it."

  attr :value, :any, doc: "The tags the server holds: a list of strings. With `field`, from it."

  attr :field, Phoenix.HTML.FormField,
    doc: "A form field, such as `@form[:tags]`. Gives id, name, value and `aria-invalid`."

  attr :max, :integer, default: nil, doc: "The most tags allowed, or `nil` for no limit."

  attr :suggestions, :list,
    default: [],
    doc: "Words offered as buttons under the field."

  attr :on_search, :any,
    default: nil,
    doc:
      ~s(An event name or a `%JS{}`, sent while the person types; receives `%{"id" => id, "q" => text}`.)

  attr :target, :any, default: nil, doc: "`phx-target` for `on_search`."

  attr :variant, :string,
    default: "outline",
    values: ~w(outline filled underline),
    doc:
      "The look of the box: `outline` has a border, `filled` a grey ground and `underline` " <>
        "one line below. The same names on every text field."

  attr :size, :string,
    default: MojaUI.default(:size, "default"),
    values: ~w(default sm lg),
    doc: "The least height of the box: 36 px, 32 px or 40 px."

  attr :animate, :boolean,
    default: false,
    doc: "A new tag rises into its place, and the others slide when one is removed."

  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil, doc: "Merged into the classes of the box, so the caller wins."

  attr :rest, :global,
    include: ~w(autofocus form maxlength placeholder readonly),
    doc: "Spread on the text field: `placeholder`, `maxlength` (of one tag), `aria-*`."

  def tags_input(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id)
    |> assign(:rest, if(errors == [], do: assigns.rest, else: invalid(assigns.rest)))
    |> assign_new(:name, fn -> field.name end)
    |> assign_new(:value, fn -> field.value end)
    |> tags_input()
  end

  def tags_input(%{id: nil}) do
    raise ArgumentError,
          "tags_input needs an `id` (or a `field`), so a label can name it and the hook has an element"
  end

  def tags_input(assigns) do
    tags = tags(assigns[:value])
    name = assigns[:name] && String.trim_trailing(assigns.name, "[]") <> "[]"

    assigns =
      assigns
      |> assign(:name, name)
      |> assign(:tags, tags)
      |> assign(:encoded, JSON.encode!(tags))
      |> assign(:slot, @slot)
      |> assign(:search, to_js(assigns.on_search, assigns.target))
      |> assign(
        :box_class,
        cn([
          variants(@styles, assigns),
          assigns.animate && assigns.size == "default" && @steady,
          assigns.class
        ])
      )
      |> assign(:field_class, @field_class)
      |> assign(:suggestion_class, @suggestion_class)

    ~H"""
    <div
      id={"#{@id}-root"}
      phx-hook=".TagsInput"
      data-slot="tags-input"
      data-moja-id={@id}
      data-moja-value={@encoded}
      data-name={@name}
      data-max={@max}
      data-disabled={@disabled && "true"}
      data-animate={@animate}
      data-on-search={@search}
      data-added={dgettext("moja_ui", "%{tag} added", tag: @slot)}
      data-removed={dgettext("moja_ui", "%{tag} removed", tag: @slot)}
      data-duplicate={dgettext("moja_ui", "%{tag} is already added", tag: @slot)}
      data-full={
        @max &&
          dngettext(
            "moja_ui",
            "No more than %{count} tag",
            "No more than %{count} tags",
            @max,
            count: @max
          )
      }
      class="w-full min-w-0"
    >
      <div data-slot="tags-input-box" class={@box_class}>
        <ul id={"#{@id}-list"} phx-update="ignore" role="list" class="contents">
          <.tag :for={tag <- @tags} tag={tag} disabled={@disabled} />
        </ul>
        <input
          type="text"
          id={@id}
          disabled={@disabled}
          autocomplete="off"
          enterkeyhint="enter"
          data-tags-field
          class={@field_class}
          {@rest}
        />
      </div>
      <div id={"#{@id}-values"} phx-update="ignore" hidden>
        <input
          :for={tag <- if(@tags == [], do: [""], else: @tags)}
          :if={@name}
          type="text"
          name={@name}
          value={tag}
          disabled={@disabled}
        />
      </div>
      <p
        id={"#{@id}-status"}
        phx-update="ignore"
        role="status"
        class="sr-only mt-1.5 text-xs text-muted-foreground"
      >
      </p>
      <div
        :if={@suggestions != []}
        role="group"
        aria-label={dgettext("moja_ui", "Suggestions")}
        data-slot="tags-input-suggestions"
        class="mt-2 flex flex-wrap gap-1"
      >
        <button
          :for={suggestion <- @suggestions}
          type="button"
          data-suggestion={suggestion}
          aria-label={dgettext("moja_ui", "Add %{tag}", tag: suggestion)}
          disabled={@disabled}
          class={@suggestion_class}
        >
          <.icon name="plus" class="size-3" />{suggestion}
        </button>
      </div>
      <template data-tag-template>
        <.tag tag={@slot} disabled={false} class={@animate && "duration-(--motion-base) ease-enter"} />
      </template>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".TagsInput">
      // The tags live here, between patches: the list, the hidden inputs and the
      // status line are ignored by LiveView. A person's change tells the form
      // with a real `input` event; the server's list is drawn without one.
      const same = (a, b) => a.toLocaleLowerCase() === b.toLocaleLowerCase();
      const BREAKS = /[,;\n\r\t]+/;

      export default {
        mounted() {
          this.server = this.el.dataset.mojaValue || "[]";
          this.tags = JSON.parse(this.server);
          this.sent = new Map();
          this.find();
          this.off = this.field.disabled;

          this.el.addEventListener("keydown", (e) => this.onKeydown(e));
          this.el.addEventListener("input", (e) => this.onInput(e));
          this.el.addEventListener("paste", (e) => this.onPaste(e));
          this.el.addEventListener("focusout", (e) => {
            if (e.target === this.field && !this.field.disabled) this.commit();
          });
          // A press on a button must not take the focus out of the field first.
          this.el.addEventListener("mousedown", (e) => {
            if (e.target.closest("button")) e.preventDefault();
          });
          this.el.addEventListener("click", (e) => this.onClick(e));
          this.hideChosen();
        },

        updated() {
          this.find();
          const server = this.el.dataset.mojaValue || "[]";
          let draw = this.off !== this.field.disabled;
          this.off = this.field.disabled;
          if (server !== this.server) {
            this.server = server;
            // The server giving back a list sent a moment ago, after more was added, is no news.
            const at = this.sent.get(server);
            if (!(at && Date.now() - at < 3000 && server !== JSON.stringify(this.tags))) {
              draw = draw || server !== JSON.stringify(this.tags);
              this.tags = JSON.parse(server);
              this.sent.clear();
            }
          }
          if (draw) this.draw();
          this.hideChosen();
        },

        destroyed() {
          clearTimeout(this.timer);
        },

        find() {
          this.field = this.el.querySelector("[data-tags-field]");
          this.list = this.el.querySelector("ul");
          this.values = this.el.querySelector('[id$="-values"]');
          this.status = this.el.querySelector('[role="status"]');
          this.template = this.el.querySelector("[data-tag-template]");
        },

        locked() {
          return this.field.disabled || this.field.readOnly;
        },

        onKeydown(event) {
          if (event.isComposing || this.locked()) return;
          if (event.target === this.field) {
            if (event.key === "Enter" && this.field.value.trim() !== "") {
              event.preventDefault();
              this.commit();
            } else if (event.key === "Backspace" && this.field.value === "" && this.tags.length) {
              event.preventDefault();
              this.remove(this.tags.length - 1);
            }
          } else if (
            event.target.matches("[data-tag-remove]") &&
            (event.key === "Backspace" || event.key === "Delete")
          ) {
            event.preventDefault();
            this.removeButton(event.target);
          }
        },

        // A phone's keyboard may send no key for the comma, so the text is read.
        onInput(event) {
          if (event.target !== this.field) return;
          this.say("");
          if (this.field.value.includes(",")) {
            const parts = this.field.value.split(",");
            const rest = parts.pop();
            const left = this.add(parts);
            this.field.value = [...left, rest.trimStart()].join(", ");
          }
          this.search();
        },

        onPaste(event) {
          if (event.target !== this.field || this.locked()) return;
          const text = event.clipboardData?.getData("text") || "";
          if (!BREAKS.test(text)) return;
          event.preventDefault();
          const { value, selectionStart: a, selectionEnd: b } = this.field;
          const all = value.slice(0, a) + text + value.slice(b);
          this.field.value = this.add(all.split(BREAKS)).join(", ");
        },

        onClick(event) {
          if (this.locked()) return;
          const remove = event.target.closest("[data-tag-remove]");
          if (remove) return this.removeButton(remove, event.detail === 0);
          const suggestion = event.target.closest("[data-suggestion]");
          if (suggestion) {
            this.add([suggestion.dataset.suggestion]);
            this.field.value = "";
            this.field.focus();
            this.search();
            return;
          }
          if (event.target.matches('[data-slot="tags-input-box"]')) this.field.focus();
        },

        commit() {
          if (this.field.value.trim() === "") return;
          this.field.value = this.add([this.field.value]).join(", ");
        },

        // Adds the words that may be added and returns the ones refused for the limit.
        add(words) {
          const max = Number(this.el.dataset.max) || null;
          const added = [];
          const left = [];
          let refusal = null;
          for (const word of words.map((w) => w.trim()).filter(Boolean)) {
            const there = this.tags.find((tag) => same(tag, word));
            if (there) {
              refusal = this.el.dataset.duplicate.replace("__tag__", () => there);
            } else if (max !== null && this.tags.length >= max) {
              refusal = this.el.dataset.full;
              left.push(word);
            } else {
              this.tags.push(word);
              added.push(word);
            }
          }
          if (added.length) this.changed();
          if (refusal) this.say(refusal, true);
          else if (added.length)
            this.say(this.el.dataset.added.replace("__tag__", () => added.join(", ")));
          return left;
        },

        removeButton(button, keyboard = true) {
          const index = [...this.list.querySelectorAll("[data-tag-remove]")].indexOf(button);
          this.remove(index);
          const next = this.list.querySelectorAll("[data-tag-remove]")[index];
          if (keyboard && next) next.focus();
          else this.field.focus();
        },

        remove(index) {
          const [tag] = this.tags.splice(index, 1);
          this.changed();
          this.say(this.el.dataset.removed.replace("__tag__", () => tag));
        },

        changed() {
          this.sent.set(JSON.stringify(this.tags), Date.now());
          this.draw();
          this.hideChosen();
          this.values.querySelector("input")?.dispatchEvent(new Event("input", { bubbles: true }));
        },

        draw() {
          const off = this.field.disabled;
          const source = this.template.content.firstElementChild;
          const before = this.places();
          this.list.replaceChildren(
            ...this.tags.map((tag) => {
              const item = source.cloneNode(true);
              item.querySelector("[data-tag-text]").textContent = tag;
              const button = item.querySelector("[data-tag-remove]");
              button.setAttribute(
                "aria-label",
                button.getAttribute("aria-label").replace("__tag__", () => tag),
              );
              button.disabled = off;
              if (off) item.setAttribute("aria-disabled", "true");
              return item;
            }),
          );
          this.slide(before);
          const name = this.el.dataset.name;
          if (!name) return;
          this.values.replaceChildren(
            ...(this.tags.length ? this.tags : [""]).map((tag) => {
              const input = document.createElement("input");
              input.type = "text";
              input.name = name;
              input.value = tag;
              input.disabled = off;
              return input;
            }),
          );
        },

        // Where each tag is, by its text. Nothing when the tags do not move.
        places() {
          if (!this.el.hasAttribute("data-animate")) return null;
          return new Map(
            [...this.list.children].map((item) => [
              item.querySelector("[data-tag-text]").textContent,
              item.getBoundingClientRect(),
            ]),
          );
        },

        // A tag that was there slides from its old place, a new one rises. The length is
        // the one of the class on the tag, which is 0 when movement is off.
        slide(before) {
          if (!before) return;
          for (const item of this.list.children) {
            const style = getComputedStyle(item);
            const duration = Number.parseFloat(style.transitionDuration) * 1000;
            if (!duration) return;
            const old = before.get(item.querySelector("[data-tag-text]").textContent);
            const now = item.getBoundingClientRect();
            const [x, y] = old ? [old.left - now.left, old.top - now.top] : [0, 6];
            if (old && !x && !y) continue;
            item.animate(
              [
                { translate: `${x}px ${y}px`, opacity: old ? 1 : 0 },
                { translate: "0 0", opacity: 1 },
              ],
              { duration, easing: style.transitionTimingFunction },
            );
          }
        },

        // A refusal is shown; what was added or removed is only read out.
        say(text, show = false) {
          this.status.textContent = text;
          this.status.classList.toggle("sr-only", !show);
        },

        hideChosen() {
          for (const button of this.el.querySelectorAll("[data-suggestion]")) {
            button.hidden = this.tags.some((tag) => same(tag, button.dataset.suggestion));
          }
        },

        search() {
          if (!this.el.dataset.onSearch) return;
          clearTimeout(this.timer);
          this.timer = setTimeout(() => {
            const payload = { id: this.el.dataset.mojaId, q: this.field.value.trim() };
            const ops = JSON.parse(this.el.dataset.onSearch).map(([op, args]) =>
              op === "push"
                ? [op, { ...args, value: { ...(args.value || {}), ...payload } }]
                : [op, args],
            );
            this.liveSocket.execJS(this.el, JSON.stringify(ops));
          }, 200);
        },
      };
    </script>
    """
  end

  attr :tag, :string, required: true
  attr :disabled, :boolean, required: true
  attr :class, :any, default: nil

  defp tag(assigns) do
    assigns = assign(assigns, tag_class: @tag_class, remove_class: @remove_class)

    ~H"""
    <li
      data-slot="tags-input-tag"
      aria-disabled={@disabled && "true"}
      class={cn([@tag_class, @class])}
    >
      <span data-tag-text class="truncate">{@tag}</span>
      <button
        type="button"
        data-tag-remove
        aria-label={dgettext("moja_ui", "Remove %{tag}", tag: @tag)}
        disabled={@disabled}
        class={@remove_class}
      >
        <.icon name="x" class="size-3" />
      </button>
    </li>
    """
  end

  defp tags(nil), do: []

  defp tags(list) when is_list(list),
    do: list |> Enum.map(&to_string/1) |> Enum.reject(&(&1 == "")) |> Enum.uniq()

  defp tags(""), do: []
  defp tags(value) when is_binary(value), do: tags([value])

  defp invalid(rest), do: Map.put_new(rest, :"aria-invalid", "true")

  defp to_js(nil, _target), do: nil
  defp to_js(%JS{} = js, _target), do: js
  defp to_js(event, nil) when is_binary(event), do: JS.push(event)
  defp to_js(event, target) when is_binary(event), do: JS.push(event, target: target)

  defp to_js(other, _target) do
    raise ArgumentError,
          "tags_input expects on_search as an event name or a %JS{}, got: #{inspect(other)}"
  end
end
