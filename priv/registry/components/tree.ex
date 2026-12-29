defmodule MojaUI.Components.Tree do
  @moduledoc """
  A nested list whose branches open and close, with one choice, several or links.

  Built on UI SDK's tree (`import "moja_ui/tree"`). It stays live, so the server
  can add children to a branch. A colocated hook (`phx-hook=".Tree"`) keeps the
  form's inputs and the server's checked and open branches in step.

      <.tree id="folders" label="Folders" items={@folders} value={@folder} on_change="pick" />

  ## Items

  `items` is a list of maps (atom or string keys):

    * `value` (unique in the tree) and `label`;
    * `children`: a list of items, which makes a branch;
    * `lazy: true` in place of `children`: the server sends them on first open;
    * `failed`: set it when loading the children went wrong;
    * `disabled`, `icon` (a Lucide name);
    * `navigate`, `patch` or `href`, with `choice="none"`.

  ## Choice and value

  `choice="single"` picks one item: `value` is its value. `choice="multiple"`
  gives every item a checkbox: `value` is the list of checked leaves, a checked
  branch checks everything in it, and a branch with only some checked shows a
  dash. `choice="none"` is for navigation: `value` marks the current page.

  `on_change` receives `%{"id" => id, "value" => value}`. With `name` or
  `field`, the value also goes into hidden inputs, so `phx-change` and submit
  send it; with several, the name ends in `[]`, and nothing checked sends one
  empty string (which `Ecto.Changeset.cast/4` drops).

  ## Looks

  `guides` draws a line down each open branch, which helps the eye in a deep tree.
  `size="sm"` makes the rows lower, for a side panel. With `animate` the items of a branch
  come in when it opens.

  ## Open branches and loading

  `open` lists the open branches. Leave it out to keep that in the browser; give
  it, with `on_open_change` (`%{"id" => id, "open" => values}`), when the server
  keeps it.

  A `lazy` branch sends `on_load` with `%{"id" => id, "value" => value}` when it
  first opens. Answer by putting `children` on that item (`[]` for none). On a
  failure set `failed` to `true`, or to a new number each time; the branch shows
  it and can be tried again. After ten seconds with no answer it counts as
  failed.

  ## Keyboard

  Pattern: Tree View

  | Key | Action |
  |---|---|
  | `ArrowDown`, `ArrowUp` | Move to the next or previous item that shows |
  | `ArrowRight` | Opens a branch, or moves to its first child (left in right-to-left) |
  | `ArrowLeft` | Closes a branch, or moves to its parent (right in right-to-left) |
  | `Home`, `End` | Move to the first or last item that shows |
  | `*` | Opens every branch beside the item |
  | `Enter` | Chooses the item, or follows its link |
  | `Space` | Ticks or unticks the item's checkbox, or chooses it |
  | A letter | Moves to the next item whose name starts with what is typed |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.SDK, only: [sdk_root: 1]
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "tree"

  # A row is its label; the focus outline is drawn on it, not on the item, which
  # holds the whole branch.
  @row "flex h-8 cursor-default items-center gap-1.5 rounded-sm px-2 select-none " <>
         "hover:bg-accent hover:text-accent-foreground max-sm:h-10 " <>
         "data-selected:bg-accent data-selected:font-medium data-selected:text-accent-foreground " <>
         "data-current:bg-accent data-current:font-medium data-current:text-accent-foreground " <>
         "data-disabled:pointer-events-none data-disabled:opacity-50 " <>
         "[ui-tree-item:focus-visible>&]:outline-2 [ui-tree-item:focus-visible>&]:-outline-offset-2 " <>
         "[ui-tree-item:focus-visible>&]:outline-ring"

  attr :id, :string,
    default: nil,
    doc: "Required unless `field` is given. Ids of the parts derive from it."

  attr :label, :string,
    default: nil,
    doc: "The tree's name for assistive technology. Required unless `aria-labelledby` is given."

  attr :items, :list, required: true, doc: "The nested items; see \"Items\"."

  attr :choice, :string,
    default: "single",
    values: ~w(single multiple none),
    doc: "`single`, `multiple` (checkboxes) or `none` (navigation)."

  attr :value, :any, doc: "The chosen value, or the list of checked values."
  attr :open, :list, default: nil, doc: "The open branches, when the server keeps them."
  attr :name, :string, doc: "The name the value is sent under. With `field`, it comes from it."

  attr :field, Phoenix.HTML.FormField,
    doc: "A form field. Gives id, name, value and the invalid state."

  attr :disabled, :boolean, default: false
  attr :invalid, :boolean, default: false

  attr :on_change, :any,
    default: nil,
    doc: ~s(Event name or `%JS{}`; receives `%{"id" => id, "value" => value}`.)

  attr :on_open_change, :any,
    default: nil,
    doc: ~s(Event name or `%JS{}`; receives `%{"id" => id, "open" => values}`.)

  attr :on_load, :any,
    default: nil,
    doc: ~s(Event name or `%JS{}`; receives `%{"id" => id, "value" => branch}`.)

  attr :target, :any, default: nil, doc: "`phx-target` for the events."
  attr :guides, :boolean, default: false, doc: "Draws a line down each open branch."

  attr :size, :string,
    default: "default",
    values: ~w(default sm),
    doc: "`sm`: rows of 28 px, for a side panel. On a phone they keep their height."

  attr :animate, :boolean, default: false, doc: "The items of a branch come in when it opens."
  attr :class, :any, default: nil, doc: "Merged onto the tree element."
  attr :rest, :global, doc: "Spread on the wrapper. `aria-describedby` goes to the tree."

  def tree(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []
    name = if assigns.choice == "multiple", do: field.name <> "[]", else: field.name

    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id)
    |> assign(:invalid, assigns.invalid or errors != [])
    |> assign_new(:name, fn -> name end)
    |> assign_new(:value, fn -> field.value end)
    |> tree()
  end

  def tree(assigns) do
    validate!(assigns)

    assigns = assign_new(assigns, :value, fn -> nil end)
    multiple = assigns.choice == "multiple"
    value = value(assigns.value, assigns.choice)

    {describedby, rest} = Map.pop(assigns.rest, :"aria-describedby")
    {labelledby, rest} = Map.pop(rest, :"aria-labelledby")
    {aria_invalid, rest} = Map.pop(rest, :"aria-invalid")

    name =
      case assigns[:name] do
        nil -> nil
        name when multiple -> String.trim_trailing(name, "[]") <> "[]"
        name -> name
      end

    assigns =
      assigns
      |> assign(:nodes, nodes(assigns.items))
      |> assign(:name, assigns.choice != "none" && name)
      |> assign(:multiple, multiple)
      |> assign(:value, value)
      |> assign(:inputs, if(multiple, do: blank(value), else: [value]))
      |> assign(:invalid, assigns.invalid or aria_invalid in [true, "true"])
      |> assign(:describedby, describedby)
      |> assign(:labelledby, labelledby)
      |> assign(:rest, rest)
      |> assign(:opened, MapSet.new(assigns.open || [], &to_string/1))
      |> assign(:push_open, to_js(assigns.on_open_change, assigns.target))
      |> assign(:push_load, to_js(assigns.on_load, assigns.target))
      |> assign(:text, JSON.encode!(announcements()))
      |> assign(:look, look(assigns))

    ~H"""
    <.sdk_root
      id={@id}
      strategy="attrs"
      value={if @choice == "single", do: @value}
      on_change={@on_change}
      target={@target}
      data-invalid={@invalid && "true"}
      {@rest}
    >
      <ui-tree
        data-moja-el
        id={"#{@id}-tree"}
        aria-label={@label}
        aria-labelledby={@labelledby}
        mode={if @choice == "single", do: "single", else: "none"}
        checkable={@multiple}
        default-value={if @choice == "single", do: @value}
        current={if @choice == "none", do: @value}
        disabled={@disabled}
        keep-mounted
        class={cn(["group/tree block text-sm", @class])}
        {MojaUI.SDK.part_attrs()}
      >
        <.tree_node
          :for={node <- @nodes}
          node={node}
          root={@id}
          multiple={@multiple}
          choice={@choice}
          opened={@opened}
          look={@look}
        />
      </ui-tree>
      <p :if={@nodes == []} class="px-2 text-sm text-muted-foreground">
        {dgettext("moja_ui", "Nothing here.")}
      </p>
      <div
        id={"#{@id}-state"}
        phx-hook=".Tree"
        hidden
        data-tree={"#{@id}-tree"}
        data-moja-id={@id}
        data-choice={@choice}
        data-value={JSON.encode!(@value)}
        data-open={@open && JSON.encode!(Enum.map(@open, &to_string/1))}
        data-invalid={to_string(@invalid)}
        data-describedby={@describedby}
        data-name={@name}
        data-on-open={@push_open}
        data-on-load={@push_load}
        data-text={@text}
      >
        <div id={"#{@id}-inputs"} data-tree-inputs phx-update="ignore">
          <input
            :for={input <- (@name && @inputs) || []}
            type="hidden"
            name={@name}
            value={input}
            disabled={@disabled}
          />
        </div>
      </div>
    </.sdk_root>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Tree">
      // What UI SDK's tree does not do by itself in a LiveView: the checked and
      // open branches the server sets, the form's hidden inputs, and the
      // round trip that loads a branch.
      export default {
        mounted() {
          this.tree = document.getElementById(this.el.dataset.tree);
          this.box = this.el.querySelector("[data-tree-inputs]");
          this.seen = {};
          this.loaded = new Set();
          customElements.whenDefined("ui-tree").then(() => this.gone || this.setup());
        },
        updated() {
          if (this.ready && !this.stale) this.apply();
        },
        disconnected() {
          this.stale = true;
        },
        reconnected() {
          if (!this.ready) return;
          // The new process does not know what the person chose: keep it and
          // send it again. Branches loaded before are gone, so close them.
          this.stale = false;
          this.seen.value = this.el.dataset.value;
          this.seen.open = this.el.dataset.open;
          this.aria();
          for (const value of this.tree.expanded || []) {
            const item = this.item(value);
            if (item && !item.querySelector(":scope > ui-tree-group")) this.tree.api.collapse(value);
          }
          this.box.firstElementChild?.dispatchEvent(new Event("input", { bubbles: true }));
        },
        destroyed() {
          this.gone = true;
        },

        setup() {
          const text = JSON.parse(this.el.dataset.text);
          this.tree.announcement = ({ type, label }) =>
            text[type]?.replace("{label}", label) ?? null;
          this.tree.loadChildren = (value, { signal }) => this.load(value, signal);
          const chosen = (e) => {
            if (!e.defaultPrevented) this.write(e.detail.value);
          };
          this.tree.addEventListener("valuechange", (e) => queueMicrotask(() => chosen(e)));
          this.tree.addEventListener("checkedchange", (e) => queueMicrotask(() => chosen(e)));
          this.tree.addEventListener("expandedchange", (e) =>
            queueMicrotask(() => {
              if (e.defaultPrevented) return;
              this.push("onOpen", { open: e.detail.value });
              this.reload(e.detail.value);
            }),
          );
          this.ready = true;
          this.apply();
        },

        apply() {
          const { value, open, choice } = this.el.dataset;
          if (value !== this.seen.value) {
            const first = this.seen.value === undefined;
            this.seen.value = value;
            const next = JSON.parse(value);
            if (choice === "multiple") this.tree.checked = next;
            if (!first) this.fill(next);
          }
          if (open !== this.seen.open) {
            this.seen.open = open;
            if (open) this.tree.expanded = JSON.parse(open);
          }
          this.aria();
        },

        // UI SDK owns the tree element's ARIA attributes, so a patch leaves
        // them alone: the two that the server decides are written here.
        aria() {
          const { invalid, describedby } = this.el.dataset;
          if (invalid === "true") this.tree.setAttribute("aria-invalid", "true");
          else this.tree.removeAttribute("aria-invalid");
          if (describedby) this.tree.setAttribute("aria-describedby", describedby);
          else this.tree.removeAttribute("aria-describedby");
        },

        fill(value) {
          const name = this.el.dataset.name;
          if (!name) return;
          let values = [value ?? ""].flat();
          if (values.length === 0) values = [""];
          this.box.replaceChildren(
            ...values.map((v) => {
              const input = document.createElement("input");
              input.type = "hidden";
              input.name = name;
              input.value = v;
              return input;
            }),
          );
        },

        // A choice made by the person: into the inputs, and tell the form.
        write(value) {
          this.fill(value);
          this.box.firstElementChild?.dispatchEvent(new Event("input", { bubbles: true }));
        },

        push(key, payload) {
          const encoded = this.el.dataset[key];
          if (!encoded) return;
          const ops = JSON.parse(encoded).map(([op, args]) =>
            op === "push"
              ? [op, { ...args, value: { ...args.value, id: this.el.dataset.mojaId, ...payload } }]
              : [op, args],
          );
          this.liveSocket.execJS(this.el, JSON.stringify(ops));
        },

        item(value) {
          return [...this.tree.querySelectorAll("ui-tree-item")].find(
            (item) => item.getAttribute("value") === value,
          );
        },

        // UI SDK loads a branch only once. A server that has since forgotten
        // its children (a reconnect) is asked again here.
        reload(open) {
          for (const value of open) {
            const item = this.loaded.has(value) && this.item(value);
            if (item && !item.querySelector(":scope > ui-tree-group")) {
              this.load(value, new AbortController().signal).catch(() => {});
            }
          }
        },

        // Resolves when the server's patch has put a group into the branch.
        load(value, signal) {
          return new Promise((resolve, reject) => {
            const item = this.item(value);
            const marker = () => item.querySelector(":scope > [data-tree-failed]");
            const before = marker()?.getAttribute("data-tree-failed");
            const end = (ok) => {
              observer.disconnect();
              clearTimeout(timer);
              if (ok) this.loaded.add(value);
              ok ? resolve() : reject(new Error("moja_ui: the branch did not load"));
            };
            const observer = new MutationObserver(() => {
              if (item.querySelector(":scope > ui-tree-group")) return end(true);
              const failed = marker()?.getAttribute("data-tree-failed");
              if (failed !== undefined && failed !== before) end(false);
            });
            observer.observe(item, { childList: true, subtree: true, attributes: true });
            const timer = setTimeout(() => end(false), 10000);
            signal.addEventListener("abort", () => end(false), { once: true });
            this.push("onLoad", { value });
          });
        },
      };
    </script>
    """
  end

  attr :node, :map, required: true
  attr :root, :string, required: true
  attr :multiple, :boolean, required: true
  attr :choice, :string, required: true
  attr :opened, :any, required: true
  attr :look, :map, required: true, doc: "The classes of a row and of a group."

  defp tree_node(assigns) do
    assigns =
      assigns
      |> assign(
        :part,
        "#{assigns.root}-item-#{Base.url_encode64(assigns.node.value, padding: false)}"
      )
      |> assign(:link, if(assigns.choice == "none", do: assigns.node.link, else: []))
      |> assign(:row, assigns.look.row)

    ~H"""
    <ui-tree-item
      id={@part}
      value={@node.value}
      label={@node.label}
      branch={@node.branch}
      disabled={@node.disabled}
      class="block outline-hidden"
      {MojaUI.SDK.part_attrs()}
    >
      <ui-tree-item-label
        :if={@link == []}
        id={"#{@part}-label"}
        class={@row}
        {MojaUI.SDK.part_attrs()}
      >
        <.row node={@node} part={@part} multiple={@multiple} />
      </ui-tree-item-label>
      <ui-tree-item-label
        :if={@link != []}
        id={"#{@part}-label"}
        as-child
        {MojaUI.SDK.part_attrs()}
      >
        <.link {@link} id={"#{@part}-link"} class={@row} {MojaUI.SDK.part_attrs()}>
          <.row node={@node} part={@part} multiple={@multiple} />
        </.link>
      </ui-tree-item-label>
      <template :if={@node.failed} data-tree-failed={to_string(@node.failed)}></template>
      <ui-tree-group
        :if={@node.children}
        id={"#{@part}-group"}
        hidden={!MapSet.member?(@opened, @node.value)}
        class={@look.group}
        {MojaUI.SDK.part_attrs()}
      >
        <.tree_node
          :for={child <- @node.children}
          node={child}
          root={@root}
          multiple={@multiple}
          choice={@choice}
          opened={@opened}
          look={@look}
        />
      </ui-tree-group>
    </ui-tree-item>
    """
  end

  defp row(assigns) do
    ~H"""
    <ui-tree-item-indicator
      :if={@node.branch}
      id={"#{@part}-toggle"}
      class="group/toggle flex size-4 shrink-0 items-center justify-center text-muted-foreground max-sm:size-6"
      {MojaUI.SDK.part_attrs()}
    >
      <.icon
        name="chevron-right"
        class="transition-transform group-data-expanded/toggle:rotate-90 group-data-failed/toggle:hidden group-data-loading/toggle:hidden rtl:-scale-x-100 rtl:group-data-expanded/toggle:-rotate-90 motion-reduce:transition-none"
      />
      <.icon
        name="loader-circle"
        class="hidden animate-spin group-data-loading/toggle:block motion-reduce:animate-none"
      />
      <.icon name="triangle-alert" class="hidden text-destructive group-data-failed/toggle:block" />
    </ui-tree-item-indicator>
    <span :if={!@node.branch} aria-hidden="true" class="size-4 shrink-0 max-sm:size-6" />
    <ui-tree-item-checkbox
      :if={@multiple}
      id={"#{@part}-check"}
      class="group/check flex size-4 shrink-0 items-center justify-center rounded-xs border border-muted-foreground bg-background data-checked:border-primary data-checked:bg-primary data-checked:text-primary-foreground data-indeterminate:border-primary data-indeterminate:bg-primary data-indeterminate:text-primary-foreground dark:bg-input/30"
      {MojaUI.SDK.part_attrs()}
    >
      <.icon name="check" class="hidden size-3.5 group-data-checked/check:block" />
      <.icon name="minus" class="hidden size-3.5 group-data-indeterminate/check:block" />
    </ui-tree-item-checkbox>
    <.icon :if={@node.icon} name={@node.icon} class="text-muted-foreground" />
    <span class="min-w-0 truncate">{@node.label}</span>
    """
  end

  defp look(assigns) do
    row =
      case assigns.size do
        "default" -> @row
        "sm" -> cn([@row, "h-7 text-xs"])
        other -> raise ArgumentError, "tree: unknown size #{inspect(other)}; use default or sm"
      end

    group =
      cn([
        "block ps-5",
        # The line stands under the middle of the arrow, and the items where they were.
        assigns.guides && "ms-4 border-s border-foreground/15 ps-1 max-sm:ms-5",
        assigns.animate &&
          "transition-[opacity,translate] duration-(--motion-base) ease-enter " <>
            "starting:-translate-y-1 starting:opacity-0"
      ])

    %{row: row, group: group}
  end

  defp validate!(assigns) do
    unless assigns.choice in ~w(single multiple none) do
      raise ArgumentError, "tree: unknown choice #{inspect(assigns.choice)}"
    end

    unless assigns.id do
      raise ArgumentError, "tree needs an `id` (or a `field`)"
    end

    unless assigns.label || assigns.rest[:"aria-labelledby"] do
      raise ArgumentError, "tree needs a `label` (or `aria-labelledby`)"
    end
  end

  defp nodes(items) do
    for item <- items do
      children = get(item, :children)

      %{
        value: to_string(get(item, :value)),
        label: to_string(get(item, :label)),
        children: children && nodes(children),
        branch: children != nil or get(item, :lazy) == true,
        failed: get(item, :failed),
        disabled: get(item, :disabled) == true,
        icon: get(item, :icon),
        link: for(key <- [:navigate, :patch, :href], to = get(item, key), do: {key, to})
      }
    end
  end

  defp get(item, key), do: Map.get(item, key, Map.get(item, Atom.to_string(key)))

  defp value(value, "multiple"),
    do: value |> List.wrap() |> Enum.map(&to_string/1) |> Enum.reject(&(&1 == ""))

  defp value(value, _choice) when value in [nil, ""], do: nil
  defp value(value, _choice), do: to_string(value)

  defp blank([]), do: [""]
  defp blank(values), do: values

  defp announcements do
    %{
      "expanded" => dgettext("moja_ui", "Expanded"),
      "collapsed" => dgettext("moja_ui", "Collapsed"),
      "loading" => dgettext("moja_ui", "Loading %{label}", label: "{label}"),
      "load-failed" => dgettext("moja_ui", "%{label} did not load. Try again.", label: "{label}")
    }
  end

  defp to_js(nil, _target), do: nil
  defp to_js(%JS{} = js, _target), do: js
  defp to_js(event, nil) when is_binary(event), do: JS.push(event)
  defp to_js(event, target) when is_binary(event), do: JS.push(event, target: target)
end
