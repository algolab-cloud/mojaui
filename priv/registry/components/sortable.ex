defmodule MojaUI.Components.Sortable do
  @moduledoc """
  Rows, tiles or nested items that a person puts in another order.

      <.sortable id="steps" label="Steps" on_change="reorder">
        <:item :for={step <- @steps} value={step.id} label={step.name}>{step.name}</:item>
      </.sortable>

  The server owns the order. Letting go sends `on_change` once, and the list stays as
  the person left it until the server answers. If the answer has another order, or the
  old one, the items slide to it. So a change is refused by doing nothing.

      def handle_event("reorder", params, socket),
        do: {:noreply, update(socket, :steps, &MojaUI.Components.Sortable.reorder(&1, params))}

  `params` holds `id`, `value` (every value in the new order), `item` (the one that was
  moved) and `index` (its new place, from 0). They come from the browser: `reorder/3` only
  puts your own items in order, but check that the person may do it.

  ## Layouts

  `layout="list"` is one under another, `row` is side by side and `grid` is tiles that wrap.
  The items may have different sizes. Set the columns of a grid with `list_class`, as in
  `list_class="grid-cols-3"`.

  ## Where to take hold

  `handle="start"` and `end` draw a grip on each item. With `handle="item"` the whole item
  is taken hold of; on a touch screen after a short press, so that the page still scrolls.
  Buttons and fields in the item keep working, and a grip for the keyboard shows when it has
  the focus. With `handle="custom"` put a `sortable_handle` where you like.

  ## What shows the new place

  `indicator="placeholder"` moves a faded copy of the item and makes room for it, `gap`
  makes the same room with an empty box, and `line` moves nothing until the person lets go
  and draws a line there. The movement takes its length from the theme (`--motion`).

  ## Nested items

  Give the items in one flat list, each with its `depth` (0 for the top), and set
  `max_depth`. An item takes what is under it along. Dragging sideways changes how deep it goes.
  The event also has `depth` and `parent` (the value of the item above it, or `nil`), and
  `reorder/3` writes the new depths.

  ## Updates while something is held

  A change from the server in the middle of a move does not end it: the item stays in the
  hand and the others go where they belong. If the item itself is gone, the move ends. The
  items of a LiveView stream cannot be given here, because the list has to know its order.

  ## Keyboard

  Pattern: none

  | Key | Action |
  |---|---|
  | `Space`, `Enter` | On a grip, picks the item up; again, puts it down |
  | `ArrowUp`, `ArrowDown` | Moves the held item up or down; in a grid, by a row |
  | `ArrowLeft`, `ArrowRight` | Moves it sideways in a row or a grid; in nested items, changes how deep it is |
  | `Home`, `End` | Moves it to the first or the last place |
  | `Escape` | Puts it back where it was, also while dragging |
  | `Tab` | Puts it back and moves on |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "sortable"

  @layouts %{
    "list" => "flex flex-col",
    "row" => "flex flex-row overflow-x-auto",
    "grid" => "grid grid-cols-2 sm:grid-cols-3"
  }

  attr :id, :string, required: true, doc: "The ids of the items derive from it."

  attr :label, :string,
    default: nil,
    doc: "The list's name for a screen reader. Required unless `aria-labelledby` is given."

  attr :on_change, :any,
    default: nil,
    doc: "Event name or `%JS{}`; receives `id`, `value`, `item` and `index`, see above."

  attr :target, :any, default: nil, doc: "`phx-target` for `on_change`."

  attr :layout, :string,
    default: "list",
    values: ~w(list row grid),
    doc: "One under another, side by side, or tiles that wrap."

  attr :handle, :string,
    default: "start",
    values: ~w(start end item custom),
    doc: "A grip at the start or the end, the whole item, or a `sortable_handle` of your own."

  attr :indicator, :string,
    default: "placeholder",
    values: ~w(placeholder gap line),
    doc: "What shows the new place: a faded copy, an empty box or a line."

  attr :variant, :string,
    default: "cards",
    values: ~w(cards lines plain),
    doc: "Each item a card, one box with lines between the items, or no look at all."

  attr :size, :string, default: "default", values: ~w(default sm), doc: "`sm` has less space."

  attr :max_depth, :integer,
    default: 0,
    doc: "How deep items may go, for nested items. 0 is a flat list."

  attr :indent, :integer, default: 24, doc: "How far one level is set in, in pixels."
  attr :disabled, :boolean, default: false, doc: "Nothing can be moved; the grips are hidden."
  attr :class, :any, default: nil, doc: "On the wrapper."
  attr :list_class, :any, default: nil, doc: "On the list, such as `grid-cols-4` or `gap-1`."
  attr :item_class, :any, default: nil, doc: "On every item."
  attr :rest, :global

  slot :item, required: true, doc: "One item. Repeat it with `:for`." do
    attr :value, :any, required: true, doc: "What the event calls it; unique in the list."
    attr :label, :string, required: true, doc: "Its name, for the grip and for what is announced."
    attr :depth, :integer, doc: "How deep it is, with `max_depth`."
    attr :disabled, :boolean, doc: "It cannot be moved, but others may pass it."
    attr :class, :any
  end

  slot :empty, doc: "What shows when there are no items."

  def sortable(assigns) do
    unless assigns.label || assigns.rest[:"aria-labelledby"] do
      raise ArgumentError, "sortable needs a `label` (or `aria-labelledby`)"
    end

    if assigns.max_depth > 0 and assigns.layout != "list" do
      raise ArgumentError, "sortable: `max_depth` needs layout=\"list\""
    end

    {labelledby, rest} = Map.pop(assigns.rest, :"aria-labelledby")

    assigns =
      assign(assigns,
        rest: rest,
        labelledby: labelledby,
        look: Map.fetch!(@layouts, assigns.layout),
        grip: !assigns.disabled && assigns.handle,
        attrs:
          list_attrs("",
            kind: "item",
            label: assigns.label,
            axis: assigns.layout,
            grab: if(assigns.handle == "item", do: "item"),
            on_move: assigns.on_change,
            target: assigns.target,
            max_depth: assigns.max_depth,
            indent: assigns.indent
          )
      )

    ~H"""
    <.move_area id={@id} indicator={@indicator} data-slot="sortable" class={@class} {@rest}>
      <ul
        id={"#{@id}-list"}
        role="list"
        aria-label={@label}
        aria-labelledby={@labelledby}
        data-slot="sortable-list"
        class={
          cn([
            "relative",
            @look,
            @variant != "lines" && if(@size == "sm", do: "gap-1", else: "gap-2"),
            @variant == "lines" &&
              "divide-border overflow-hidden rounded-lg border bg-card text-card-foreground",
            @variant == "lines" && if(@layout == "row", do: "divide-x", else: "divide-y"),
            @list_class
          ])
        }
        {@attrs}
      >
        <li
          :for={item <- @item}
          id={item_id(@id, item.value)}
          data-slot="sortable-item"
          style={item[:depth] && "margin-inline-start: #{item.depth * @indent}px"}
          class={
            cn([
              "group/item relative flex min-w-0 items-center text-sm",
              if(@size == "sm", do: "gap-1.5", else: "gap-2"),
              @variant != "plain" && if(@size == "sm", do: "min-h-9 px-2 py-1", else: "px-3 py-2.5"),
              @variant == "cards" && "rounded-md border bg-card text-card-foreground shadow-xs",
              @layout == "row" && "shrink-0",
              @grip == "item" && !item[:disabled] && "cursor-grab select-none",
              @item_class,
              item[:class]
            ])
          }
          {item_attrs(item.value, item.label, depth: item[:depth], disabled: @disabled || item[:disabled])}
        >
          <.sortable_handle
            :if={@grip in ["start", "end"]}
            for={@id}
            label={item.label}
            disabled={item[:disabled] == true}
            class={if @grip == "start", do: "-ms-1", else: "order-last -me-1"}
          />
          <.sortable_handle
            :if={@grip == "item" && !item[:disabled]}
            for={@id}
            label={item.label}
            on_focus
          />
          <div class="min-w-0 flex-1">{render_slot(item)}</div>
        </li>
        <li
          :if={@item == [] && @empty != []}
          id={"#{@id}-empty"}
          class="col-span-full p-4 text-center text-sm text-muted-foreground"
        >
          {render_slot(@empty)}
        </li>
      </ul>
    </.move_area>
    """
  end

  @doc """
  The grip of one item, for `handle="custom"` and for components that build on this one.
  """
  attr :for, :string, required: true, doc: "The id of the `sortable`."
  attr :label, :string, required: true, doc: "The name of the item."
  attr :disabled, :boolean, default: false

  attr :on_focus, :boolean,
    default: false,
    doc: "Shows only while it has the focus, in the corner of the item."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, doc: "Another icon than the grip."

  def sortable_handle(assigns) do
    ~H"""
    <button
      type="button"
      data-move-handle
      data-slot="sortable-handle"
      aria-label={dgettext("moja_ui", "Move %{label}", label: @label)}
      aria-describedby={"#{@for}-help"}
      disabled={@disabled}
      class={
        cn([
          "inline-flex size-6 shrink-0 cursor-grab touch-none items-center justify-center rounded-sm",
          "text-muted-foreground transition-colors hover:text-foreground disabled:invisible",
          "pointer-coarse:size-9 [&_svg]:size-4",
          @on_focus &&
            "absolute end-1 top-1 z-10 border bg-background shadow-xs not-focus:sr-only",
          @class
        ])
      }
      {@rest}
    >
      <.icon :if={@inner_block == []} name="grip-vertical" />{render_slot(@inner_block)}
    </button>
    """
  end

  @doc """
  The wrapper that moves things: the script, what it announces and the layer it draws on.
  `sortable` and `kanban` are built on it.

  Inside it, a list has the attributes of `list_attrs/2` and holds, as its direct
  children, items with an `id` and the attributes of `item_attrs/3`.
  """
  attr :id, :string, required: true
  attr :indicator, :string, default: "placeholder", values: ~w(placeholder gap line)
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def move_area(assigns) do
    assigns = assign(assigns, :text, JSON.encode!(announcements()))

    ~H"""
    <div
      id={@id}
      phx-hook=".Move"
      phx-mounted={JS.ignore_attributes("data-moving")}
      data-move-root
      data-indicator={@indicator}
      data-text={@text}
      class={cn(["relative data-moving:select-none", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
      <p id={"#{@id}-help"} hidden>
        {dgettext(
          "moja_ui",
          "Press Space to pick it up, the arrow keys to move it, Space to put it down and Escape to put it back."
        )}
      </p>
      <p
        id={"#{@id}-status"}
        role="status"
        aria-live="assertive"
        phx-update="ignore"
        class="sr-only"
      >
      </p>
      <div
        id={"#{@id}-layer"}
        popover="manual"
        phx-update="ignore"
        class="pointer-events-none fixed inset-0 m-0 size-full max-h-none max-w-none list-none overflow-visible border-0 bg-transparent p-0 text-foreground duration-(--motion-base) ease-enter"
      >
      </div>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Move">
      // Moves items within a list and between lists of one kind.
      //
      // The server owns the order, so no item is ever taken from its place in the page.
      // While one is held it is made invisible where it is (it keeps the focus and the
      // pointer), and a copy, the stand-in, takes part in the layout at the new place.
      // A patch from the server may come at any time: the stand-in is taken out just before
      // it and put back just after it, in the same task, so nothing of it is ever seen.
      const HOLD = 220; // how long a finger rests on an item before it is lifted
      const SLOP = 5; // how far a pointer goes before it is a drag
      const EDGE = 48; // how near an edge scrolls
      const HIDE = {
        position: "absolute", opacity: "0", overflow: "hidden", pointerEvents: "none",
        width: "1px", height: "1px", minWidth: "0", minHeight: "0", padding: "0", borderWidth: "0",
      };
      const CONTROLS =
        "button, input, select, textarea, label, summary, [contenteditable], [role=button], [data-no-move]";

      const depth = (el) => Number(el.dataset.moveDepth || 0);
      const clamp = (n, lo, hi) => Math.max(lo, Math.min(n, hi));
      const near = (n, lo, hi) => Math.max(lo - n, n - hi, 0);
      const rtl = (el) => getComputedStyle(el).direction === "rtl";

      export default {
        mounted() {
          this.slides = new Map();
          this.worn = new Map();
          this.status = document.getElementById(`${this.el.id}-status`);
          this.layer = document.getElementById(`${this.el.id}-layer`);
          this.listening = new AbortController();
          const { signal } = this.listening;
          const on = (target, type, fn, options) =>
            target.addEventListener(type, fn.bind(this), { signal, ...options });
          on(this.el, "pointerdown", this.press);
          on(this.el, "keydown", this.key);
          on(this.el, "click", this.click);
          on(this.el, "focusout", this.blur);
          on(this.el, "keyup", (e) => {
            // Firefox clicks a button when Space comes up.
            if (e.key === " " && this.handle(e)) e.preventDefault();
          });
          // A picture or a link is dragged by the browser itself unless it is told not to.
          on(this.el, "dragstart", (e) => (this.pressed || this.move) && e.preventDefault());
          on(this.el, "contextmenu", (e) => (this.pressed?.touch || this.held()) && e.preventDefault());
          on(this.el, "touchmove", (e) => this.held() && e.preventDefault(), { passive: false });
          on(window, "pointermove", this.drag);
          on(window, "pointerup", this.release);
          on(window, "pointercancel", (e) => {
            this.unpress(e);
            if (this.held() && e.pointerId === this.move.pointer) this.cancel();
          });
          on(window, "keydown", this.escape, { capture: true });
          on(window, "click", this.swallow, { capture: true });
        },

        beforeUpdate() {
          this.before = this.rects();
          const handle = document.activeElement?.closest?.("[data-move-handle]");
          this.focused = this.own(handle) ? handle.closest("[data-move-item]")?.dataset.moveItem : undefined;
          this.focusedKind = this.focused && handle.closest("[data-move-list]")?.dataset.moveKind;
          if (this.move) this.unplace();
        },

        updated() {
          if (this.move) this.regain();
          this.refocus();
          this.slide(this.before);
        },

        // A patch that changes the order may take the focus away or leave it at another
        // item. It stays with the item that had it.
        refocus() {
          if (this.focused === undefined) return;
          const active = document.activeElement;
          if (active && active !== document.body && !this.handle({ target: active })) return;
          const item = this.lists(this.focusedKind)
            .flatMap((list) => this.items(list))
            .find((el) => el.dataset.moveItem === this.focused);
          if (item) this.focus(item);
        },

        disconnected() {
          this.unpress();
          if (this.move) this.cancel();
        },

        destroyed() {
          this.listening.abort();
          this.ack?.disconnect();
          clearTimeout(this.pressed?.timer);
          cancelAnimationFrame(this.raf);
        },

        // -- What is on the page ------------------------------------------------

        own(el) {
          return el?.closest("[data-move-root]") === this.el;
        },

        lists(kind) {
          const all = this.el.querySelectorAll(`[data-move-list]${kind ? `[data-move-kind="${kind}"]` : ""}`);
          return [...all].filter((el) => this.own(el));
        },

        items(list) {
          return [...list.children].filter((el) => el.hasAttribute("data-move-item"));
        },

        // The items that stay, without the held one and what is under it.
        others(list) {
          return this.items(list).filter((el) => !this.move.block.includes(el));
        },

        handle(e) {
          const handle = e.target.closest?.("[data-move-handle]");
          return this.own(handle) ? handle : null;
        },

        // Being moved now, and not only waiting for the server.
        held() {
          return !!this.move && !this.move.waiting;
        },

        // -- The pointer --------------------------------------------------------

        press(e) {
          if (this.move || e.button !== 0 || !e.isPrimary || !this.own(e.target)) return;
          const item = e.target.closest("[data-move-item]");
          if (!item || !this.el.contains(item) || item.hasAttribute("data-move-locked")) return;
          const handle = this.handle(e);
          if (!handle) {
            if (item.parentElement.dataset.moveGrab !== "item") return;
            const control = e.target.closest(CONTROLS);
            if (control && item.contains(control)) return;
          }
          const pressed = { item, id: e.pointerId, x: e.clientX, y: e.clientY };
          this.pressed = pressed;
          if (e.pointerType === "touch" && !handle) {
            pressed.touch = true;
            pressed.timer = setTimeout(() => this.lift(pressed), HOLD);
          }
        },

        unpress() {
          clearTimeout(this.pressed?.timer);
          this.pressed = null;
        },

        drag(e) {
          const p = this.pressed;
          if (p?.id === e.pointerId) {
            const far = Math.hypot(e.clientX - p.x, e.clientY - p.y);
            if (p.touch) {
              if (far > SLOP * 2) this.unpress();
            } else if (far > SLOP) {
              this.lift(p);
            }
          }
          if (this.move?.pointer === e.pointerId) this.point = { x: e.clientX, y: e.clientY };
        },

        lift(p) {
          this.unpress();
          // Taken away by a patch while the finger rested on it.
          if (!p.item.isConnected) return;
          getSelection()?.removeAllRanges();
          this.begin(p.item, p.id);
          const box = this.box(this.move.block);
          this.point = { x: p.x, y: p.y };
          this.paced = undefined;
          this.move.grab = { x: p.x - box.x, y: p.y - box.y };
          this.ghost = this.copy(box);
          this.update(() => {});
          this.frame();
        },

        release(e) {
          this.unpress();
          if (!this.held() || this.move.pointer !== e.pointerId) return;
          // The click that follows belongs to the drag, not to what lies under it.
          this.dragged = true;
          setTimeout(() => (this.dragged = false));
          // A quick hand, or a slow machine: no frame has seen the last place yet.
          this.point = { x: e.clientX, y: e.clientY };
          this.carry();
          this.aim();
          this.drop();
        },

        swallow(e) {
          if (!this.dragged) return;
          e.preventDefault();
          e.stopPropagation();
        },

        // -- Keys ---------------------------------------------------------------

        escape(e) {
          if (e.key !== "Escape" || !this.held()) return;
          // Only the move ends, not the dialog around it.
          e.preventDefault();
          e.stopImmediatePropagation();
          this.cancel();
        },

        // Assistive technology may send a plain click in place of a key.
        click(e) {
          const handle = e.detail === 0 && this.handle(e);
          if (handle) this.toggle(handle);
        },

        toggle(handle) {
          const item = handle.closest("[data-move-item]");
          if (!this.move) {
            if (item.hasAttribute("data-move-locked")) return;
            handle.focus();
            this.begin(item);
            this.update(() => {});
            this.say("lifted");
            this.frame();
          } else if (this.held() && this.move.item === item) this.drop();
        },

        blur() {
          if (!this.held() || this.move.pointer !== undefined) return;
          setTimeout(() => {
            if (this.held() && !this.move.item.contains(document.activeElement)) this.cancel();
          });
        },

        key(e) {
          const handle = this.handle(e);
          if (!handle || e.altKey || e.ctrlKey || e.metaKey) return;
          if (e.key === " " || e.key === "Enter") {
            e.preventDefault();
            if (!e.repeat) this.toggle(handle);
            return;
          }
          if (!this.held() || this.move.pointer !== undefined) return;
          const { list, index, depth: level } = this.move;
          const last = this.others(list).length;
          const axis = list.dataset.moveAxis;
          const [next, back] = rtl(list) ? ["ArrowLeft", "ArrowRight"] : ["ArrowRight", "ArrowLeft"];
          const side = { [next]: 1, [back]: -1 }[e.key];
          const down = { ArrowDown: 1, ArrowUp: -1 }[e.key];
          let to;
          if (e.key === "Home") to = { index: 0 };
          else if (e.key === "End") to = { index: last };
          else if (down) {
            if (axis === "list") to = { index: index + down };
            else if (axis === "grid") to = { index: index + down * this.across(list) };
          } else if (side) {
            if (axis !== "list") to = { index: index + side };
            else if (list.dataset.moveMaxDepth) to = { depth: level + side };
            else to = this.beside(side);
          }
          if (!to && !down && !side) return;
          e.preventDefault();
          if (to) this.go({ list, index, depth: level, ...to });
        },

        // How many tiles stand in the first row of a grid.
        across(list) {
          const boxes = [...list.children]
            .filter((el) => el.matches("[data-move-item], [data-move-stand]") && !this.move.block.includes(el))
            .map((el) => this.still(el));
          return Math.max(1, boxes.filter((b) => Math.abs(b.y - boxes[0].y) < 2).length);
        },

        // The next list on that side that takes the item.
        beside(step) {
          const lists = this.lists(this.move.kind);
          let at = lists.indexOf(this.move.list) + step;
          let full;
          while (lists[at] && !this.takes(lists[at])) {
            full = lists[at];
            at += step;
          }
          if (lists[at]) return { list: lists[at] };
          if (full) this.say("full", full);
        },

        takes(list) {
          return list === this.move.from.list || !list.hasAttribute("data-move-full");
        },

        // -- A move -------------------------------------------------------------

        begin(item, pointer) {
          this.finish();
          const list = item.parentElement;
          this.move = { item, list, pointer, kind: list.dataset.moveKind, value: item.dataset.moveItem };
          this.origin();
          Object.assign(this.move, this.move.from);
          this.el.toggleAttribute("data-moving", true);
        },

        // Where the server has the item, and what is under it.
        origin() {
          const { item } = this.move;
          const list = item.parentElement;
          const all = this.items(list);
          const index = all.indexOf(item);
          const end = all.findIndex((el, i) => i > index && depth(el) <= depth(item));
          this.move.block = list.dataset.moveMaxDepth
            ? all.slice(index, end < 0 ? all.length : end)
            : [item];
          this.move.from = { list, index, depth: depth(item) };
        },

        // After a patch: the same item, at the same place between the same neighbours.
        regain() {
          const { move } = this;
          const item = this.lists(move.kind)
            .flatMap((list) => this.items(list))
            .find((el) => el.dataset.moveItem === move.value);
          if (!item) {
            // Put into a folded list, which does not draw its items, or gone.
            if (!move.waiting) this.abandon();
            return;
          }
          move.item = item;
          this.origin();
          if (!move.list.isConnected || !this.own(move.list)) move.list = item.parentElement;
          const others = this.others(move.list);
          const next = others.findIndex((el) => el.dataset.moveItem === move.next);
          move.index = next < 0 ? Math.min(move.index, others.length) : next;
          move.stands = null;
          this.place();
          if (move.pointer === undefined && !move.waiting) this.focus();
        },

        go(to) {
          const { move } = this;
          const same = (a, b) => a.list === b.list && a.index === b.index && a.depth === b.depth;
          to.index = to.list.hasAttribute("data-move-folded")
            ? Number(to.list.dataset.moveCount || 0)
            : clamp(to.index, 0, this.others(to.list).length);
          to.depth = this.level(to);
          if (same(to, move)) return;
          const changed = to.list !== move.list;
          this.update(() => Object.assign(move, to));
          if (move.pointer !== undefined) return;
          this.say(changed ? "entered" : "moved");
          const shown = move.stands?.[0].isConnected ? move.stands[0] : move.list;
          shown.scrollIntoView({ block: "nearest", inline: "nearest" });
        },

        // How deep an item may be there: at most one under the item above, and never so
        // high that the item below loses its parent.
        level({ list, index, depth: wanted }) {
          const max = Number(list.dataset.moveMaxDepth || 0);
          if (!max) return 0;
          const others = this.others(list);
          const { block } = this.move;
          const tall = Math.max(...block.map(depth)) - depth(block[0]);
          const high = Math.min(others[index - 1] ? depth(others[index - 1]) + 1 : 0, max - tall);
          return clamp(wanted, Math.min(others[index] ? depth(others[index]) : 0, high), high);
        },

        moved() {
          const { from, list, index, depth: level } = this.move;
          return list !== from.list || index !== from.index || level !== from.depth;
        },

        drop() {
          const { move } = this;
          if (!this.moved()) return this.cancel("same");
          this.update(() => (move.waiting = true));
          this.line?.remove();
          this.land();
          this.push();
          const sent = "data-phx-ref-src";
          if (!this.el.hasAttribute(sent)) return requestAnimationFrame(() => this.settle());
          // LiveView takes the mark off once the answer is on the page.
          this.ack = new MutationObserver(() => {
            if (!this.el.hasAttribute(sent)) this.settle();
          });
          this.ack.observe(this.el, { attributeFilter: [sent] });
        },

        push() {
          const { item, block, list, index, depth: level, from, value } = this.move;
          const others = this.others(list);
          const order = others.map((el) => el.dataset.moveItem);
          order.splice(index, 0, ...block.map((el) => el.dataset.moveItem));
          const payload = { id: this.el.id, item: value, index, value: order };
          if (list.dataset.moveList) Object.assign(payload, { from: from.list.dataset.moveList, to: list.dataset.moveList });
          if (list.dataset.moveMaxDepth) {
            const parent = others.slice(0, index).findLast((el) => depth(el) < level);
            Object.assign(payload, { depth: level, parent: parent?.dataset.moveItem ?? null });
          }
          const ops = JSON.parse(from.list.dataset.onMove || "[]").map(([op, args]) =>
            op === "push" ? [op, { ...args, value: { ...args.value, ...payload } }] : [op, args],
          );
          if (ops.length) this.liveSocket.execJS(this.el, JSON.stringify(ops));
        },

        // The server has answered: the page now shows its order, whatever it is.
        settle() {
          if (!this.move?.waiting) return;
          this.ack?.disconnect();
          const { item, list, from, pointer } = this.move;
          const kept = item.isConnected && item.parentElement === from.list && !this.moved();
          if (!item.isConnected || kept) {
            this.say("dropped");
          } else {
            this.say("refused");
            // It goes back over the other lists, not under the edge of its own.
            this.ghost ||= this.copy(this.box(this.move.stands || [list]));
          }
          this.leave();
          if (pointer !== undefined) return;
          if (item.isConnected) this.focus(item);
          else list.closest("[data-move-item]")?.querySelector("button")?.focus();
        },

        cancel(why = "canceled") {
          const { item, pointer } = this.move;
          this.ack?.disconnect();
          this.say(why);
          this.leave();
          if (pointer === undefined && item.contains(document.activeElement)) this.focus(item);
        },

        // Shows the page as the server has it, and lets the item glide there.
        leave() {
          const { block, item } = this.move;
          const before = this.rects();
          this.unplace();
          this.move = null;
          this.line?.remove();
          this.el.removeAttribute("data-moving");
          if (this.ghost) for (const el of block) before.delete(el);
          this.slide(before);
          if (item.isConnected) this.land(block);
          else this.finish();
        },

        // The item is gone from the page.
        abandon() {
          this.say("gone");
          this.move = null;
          this.line?.remove();
          this.el.removeAttribute("data-moving");
          this.finish();
        },

        focus(item = this.move.item) {
          const handle = [...item.querySelectorAll("[data-move-handle]")].find(
            (el) => el.closest("[data-move-item]") === item,
          );
          if (handle && document.activeElement !== handle) handle.focus({ preventScroll: true });
        },

        say(what, list = this.move.list) {
          const { item, value, index, depth: level } = this.move;
          const text = JSON.parse(this.el.dataset.text)[what];
          const name = list.dataset.moveLabel || "";
          const several = this.lists(this.move.kind).length > 1;
          const parts = {
            label: item.dataset.moveLabel || value,
            list: name,
            position: index + 1,
            count: list.hasAttribute("data-move-folded") ? index + 1 : this.others(list).length + 1,
            level: level + 1,
          };
          const key = several && text.list ? "list" : list.dataset.moveMaxDepth && text.level ? "level" : "one";
          this.status.textContent = text[key].replace(/\{(\w+)\}/g, (_, part) => parts[part]);
        },

        // -- Drawing ------------------------------------------------------------

        // Changes the move, and lets everything slide from where it was.
        update(change) {
          const before = this.rects();
          this.unplace();
          change();
          this.place();
          this.slide(before);
        },

        place() {
          const { move } = this;
          const { block, list, index, waiting } = move;
          const others = this.others(list);
          move.next = others[index]?.dataset.moveItem;
          if (list !== move.from.list) list.toggleAttribute("data-move-over", true);
          if (this.el.dataset.indicator === "line" && !waiting) {
            for (const el of block) this.wear(el, { opacity: "0.5" });
            return;
          }
          for (const el of block) this.wear(el, HIDE);
          if (list.hasAttribute("data-move-folded")) return;
          move.stands ||= block.map((el) => this.stand(el));
          const step = Number(list.dataset.moveIndent || 0);
          move.stands.forEach((el, i) => {
            this.look(el);
            if (step) el.style.marginInlineStart = `${(depth(block[i]) - move.from.depth + move.depth) * step}px`;
            list.insertBefore(el, others[index] ?? null);
          });
        },

        unplace() {
          for (const el of this.move.stands || []) el.remove();
          for (const [el, css] of this.worn) this.strip(el, css);
          this.worn.clear();
          for (const list of this.lists()) list.removeAttribute("data-move-over");
        },

        wear(el, css) {
          if (!this.worn.has(el)) this.worn.set(el, el.style.cssText);
          Object.assign(el.style, css);
        },

        strip(el, css) {
          el.style.cssText = css;
          if (!css) el.removeAttribute("style");
        },

        // A copy that nothing can reach: no ids, no events, no names, not focusable.
        bare(el) {
          const copy = el.cloneNode(true);
          for (const node of [copy, ...copy.querySelectorAll("*")]) {
            for (const { name } of [...node.attributes])
              if (/^(id|name|for|autofocus|phx-|data-phx-|data-move-|aria-(label|desc)|role$)/.test(name))
                node.removeAttribute(name);
          }
          if (this.worn.has(el)) this.strip(copy, this.worn.get(el));
          copy.inert = true;
          copy.setAttribute("aria-hidden", "true");
          return copy;
        },

        stand(el) {
          const stand = this.bare(el);
          stand.setAttribute("data-move-stand", "");
          return stand;
        },

        look(stand) {
          const { pointer, waiting } = this.move;
          const held = pointer !== undefined && !waiting;
          const gap = held && this.el.dataset.indicator === "gap";
          stand.classList.toggle("opacity-40", held && !gap);
          for (const name of ["*:invisible", "outline-1", "-outline-offset-1", "outline-dashed", "outline-input", "border-transparent", "bg-muted/50", "shadow-none"])
            stand.classList.toggle(name, gap);
          for (const name of ["outline-2", "outline-offset-2", "outline-ring", "shadow-md", "z-10"])
            stand.classList.toggle(name, pointer === undefined && !waiting);
        },

        // The copy in the hand. It is in the top layer, so no list cuts it off.
        copy(box) {
          const { block, list } = this.move;
          const ghost = document.createElement("div");
          ghost.className =
            "pointer-events-auto absolute top-0 grid cursor-grabbing content-start *:m-0! *:shadow-lg data-blocked:cursor-not-allowed data-blocked:opacity-60";
          ghost.setAttribute("data-move-ghost", "");
          ghost.style.left = "0";
          ghost.style.right = "auto";
          ghost.style.width = `${box.width}px`;
          ghost.style.minHeight = `${box.height}px`;
          ghost.style.rowGap = getComputedStyle(list).rowGap;
          // The text looks as it does in the list, whatever the wrapper has.
          ghost.style.font = getComputedStyle(block[0].parentElement).font;
          ghost.style.direction = getComputedStyle(list).direction;
          ghost.style.translate = `${box.x}px ${box.y}px`;
          const top = depth(block[0]) * Number(list.dataset.moveIndent || 0);
          for (const el of block) {
            const child = this.bare(el);
            const inset = depth(el) * Number(list.dataset.moveIndent || 0) - top;
            if (getComputedStyle(el).backgroundColor === "rgba(0, 0, 0, 0)") child.classList.add("bg-card", "rounded-md");
            if (inset) child.style.setProperty("margin-inline-start", `${inset}px`, "important");
            ghost.append(child);
          }
          this.layer.append(ghost);
          if (!this.layer.matches(":popover-open")) this.layer.showPopover();
          return ghost;
        },

        // The copy goes to where the item is and gives way to it.
        land(els) {
          const { ghost } = this;
          if (!ghost) return this.finish();
          const { duration, easing } = this.pace();
          const target = els || (this.move.stands?.[0].isConnected ? this.move.stands : [this.move.list]);
          const from = ghost.getBoundingClientRect();
          const to = this.box(target, (el) => this.still(el));
          // The next press is for what lies under it.
          ghost.style.pointerEvents = "none";
          this.glide?.cancel();
          this.veil?.forEach((a) => a.cancel());
          if (!duration || Math.hypot(from.x - to.x, from.y - to.y) < 1) return this.finish();
          ghost.style.translate = `${to.x}px ${to.y}px`;
          this.glide = ghost.animate(
            [{ translate: `${from.x}px ${from.y}px` }, { translate: `${to.x}px ${to.y}px` }],
            { duration, easing },
          );
          // A folded list is not hidden: the item goes into it.
          const hides = target.some((el) => el.matches("[data-move-item], [data-move-stand]"));
          this.veil = hides ? target.map((el) => el.animate({ opacity: [0, 0] }, { duration })) : [];
          this.glide.onfinish = () => this.finish();
        },

        finish() {
          // Without this the end of an old glide takes away what is in the hand by then.
          this.glide?.cancel();
          this.veil?.forEach((a) => a.cancel());
          this.veil = this.glide = this.ghost = this.line = null;
          this.layer.replaceChildren();
          if (this.layer.matches(":popover-open")) this.layer.hidePopover();
        },

        // Runs while something is held: the copy follows, edges scroll, and the place
        // under the pointer is looked up again, since the page may have moved by itself.
        frame() {
          cancelAnimationFrame(this.raf);
          if (!this.held()) return;
          if (this.move.pointer !== undefined) {
            this.carry();
            this.scroll();
            this.aim();
          }
          if (this.el.dataset.indicator === "line") this.rule();
          this.raf = requestAnimationFrame(() => this.frame());
        },

        carry() {
          const { grab } = this.move;
          this.ghost.style.translate = `${this.point.x - grab.x}px ${this.point.y - grab.y}px`;
        },

        aim() {
          const { x, y } = this.point;
          const lists = this.lists(this.move.kind);
          const far = (el) => {
            const box = el.getBoundingClientRect();
            return Math.hypot(near(x, box.left, box.right), near(y, box.top, box.bottom));
          };
          const over = lists.reduce((a, b) => (far(b) < far(a) ? b : a));
          const blocked = !this.takes(over);
          if (blocked && !this.ghost.hasAttribute("data-blocked")) this.say("full", over);
          this.ghost.toggleAttribute("data-blocked", blocked);
          const list = over;
          const box = this.ghost.getBoundingClientRect();
          // Where it may not go, it goes back to where it came from.
          if (blocked) return this.go({ ...this.move.from });
          const index = this.seek(list, box);
          let level = 0;
          if (Number(list.dataset.moveMaxDepth || 0)) {
            const flip = rtl(list) ? -1 : 1;
            const start = list.getBoundingClientRect();
            const inset = flip > 0 ? box.left - start.left : start.right - box.right;
            level = Math.round(inset / Number(list.dataset.moveIndent));
          }
          this.go({ list, index, depth: level });
        },

        // The place in a list for the copy in the hand, which is at `box`. Two items change
        // places when it is half way over the other one, and back at the same point.
        seek(list, box) {
          const { index, list: current } = this.move;
          const others = this.others(list);
          const axis = list.dataset.moveAxis;
          const at = { x: box.x + box.width / 2, y: box.y + box.height / 2 };
          const flip = axis !== "list" && rtl(list) ? -1 : 1;
          const boxes = others.map((el) => this.still(el));
          if (axis === "grid" && current === list && this.el.dataset.indicator !== "line") {
            // Over a tile it takes that place. Tiles of other sizes may then wrap to under
            // the pointer again, so nothing changes until it has gone on a little.
            const over = boxes.findIndex((b) => !near(at.x, b.x, b.x + b.width) && !near(at.y, b.y, b.y + b.height));
            if (over >= 0) {
              const { turned } = this.move;
              if (turned && Math.hypot(at.x - turned.x, at.y - turned.y) < 12) return index;
              this.move.turned = at;
              return over >= index ? over + 1 : over;
            }
            const last = boxes.at(-1);
            return last && at.y > last.y + last.height ? others.length : index;
          }
          return boxes.filter((b, i) => {
            if (axis === "grid" && at.y > b.y + b.height) return true;
            if (axis === "grid" && at.y < b.y) return false;
            const [middle, center, size] =
              axis === "list" ? [b.y + b.height / 2, at.y, box.height] : [b.x + b.width / 2, at.x, box.width];
            // The edge that goes first: the end for what comes after, the start for what came before.
            // With a line nothing makes room, so the middle decides, or the place would change each frame.
            const still = axis === "grid" || current !== list || this.el.dataset.indicator === "line";
            const edge = still ? 0 : (i < index ? -size : size) / 2;
            return (middle - center) * flip < edge;
          }).length;
        },

        // How many frames of 60 in a second have gone by, so that a slow or a fast screen
        // scrolls at the same speed. After a long halt it does not leap.
        elapsed() {
          const now = performance.now();
          const gone = clamp((now - (this.paced ?? now)) / (1000 / 60), 0, 6);
          this.paced = now;
          return gone;
        },

        scroll() {
          const { x, y } = this.point;
          const frames = this.elapsed();
          for (let el = this.move.list; el; el = el.parentElement) {
            const page = el === document.scrollingElement;
            const wide = el.scrollWidth > el.clientWidth;
            const tall = el.scrollHeight > el.clientHeight;
            if (!wide && !tall) continue;
            const style = getComputedStyle(el);
            const moves = (value) => page || /auto|scroll/.test(value);
            const box = page
              ? { left: 0, top: 0, right: innerWidth, bottom: innerHeight }
              : el.getBoundingClientRect();
            if (near(x, box.left, box.right) > EDGE || near(y, box.top, box.bottom) > EDGE) continue;
            const speed = (n, lo, hi) => {
              const edge = Math.min(EDGE, (hi - lo) / 4);
              if (n < lo + edge) return -Math.ceil(clamp((lo + edge - n) / edge, 0, 1) * 14 * frames);
              if (n > hi - edge) return Math.ceil(clamp((n - hi + edge) / edge, 0, 1) * 14 * frames);
              return 0;
            };
            const dx = wide && moves(style.overflowX) ? speed(x, box.left, box.right) : 0;
            const dy = tall && moves(style.overflowY) ? speed(y, box.top, box.bottom) : 0;
            if (dx || dy) el.scrollBy({ left: dx, top: dy, behavior: "instant" });
          }
        },

        // The line between two items, for `indicator="line"`.
        rule() {
          const { list, index, depth: level } = this.move;
          if (!this.line) {
            this.line = document.createElement("div");
            this.line.className = "absolute rounded-full bg-primary";
            this.line.setAttribute("data-move-line", "");
            this.layer.append(this.line);
            if (!this.layer.matches(":popover-open")) this.layer.showPopover();
          }
          this.line.hidden = !this.moved() || list.hasAttribute("data-move-folded");
          if (this.line.hidden) return;
          const all = this.others(list);
          const box = list.getBoundingClientRect();
          const before = all[index - 1]?.getBoundingClientRect();
          const after = all[index]?.getBoundingClientRect();
          const flow = list.dataset.moveAxis;
          const flip = rtl(list);
          let x, y, width, height;
          if (flow === "list") {
            const inset = level * Number(list.dataset.moveIndent || 0);
            y = before && after ? (before.bottom + after.top) / 2 : before ? before.bottom + 3 : after ? after.top - 3 : box.top + 3;
            x = box.left + (flip ? 0 : inset);
            [width, height, y] = [box.width - inset, 2, y - 1];
          } else {
            // Beside the item that follows, or after the last one of its row.
            const beside = after || before || box;
            const start = after ? !flip : flip;
            const gap = (parseFloat(getComputedStyle(list).columnGap) || 0) / 2;
            x = (start ? beside.left - gap : beside.right + gap) - 1;
            [y, width, height] = [beside.top, 2, beside.height];
          }
          Object.assign(this.line.style, { left: `${x}px`, top: `${y}px`, width: `${width}px`, height: `${height}px` });
        },

        // -- Sliding ------------------------------------------------------------

        // The length and the curve of the theme, as the browser works them out.
        pace() {
          const { transitionDuration, transitionTimingFunction } = getComputedStyle(this.layer);
          return { duration: parseFloat(transitionDuration) * 1000 || 0, easing: transitionTimingFunction };
        },

        // The box around some items.
        box(els, measure = (el) => el.getBoundingClientRect()) {
          const boxes = els.map(measure);
          const x = Math.min(...boxes.map((b) => b.x));
          const y = Math.min(...boxes.map((b) => b.y));
          const width = Math.max(...boxes.map((b) => b.x + b.width)) - x;
          return { x, y, width, height: Math.max(...boxes.map((b) => b.y + b.height)) - y };
        },

        // Where an item is going to be, without the slide it is in. The offsets of an element
        // do not know of its slide, so nothing has to be read back from a running animation.
        still(el) {
          const { x, y, width, height } = el.getBoundingClientRect();
          const slide = this.slides.get(el);
          if (!slide || slide.playState !== "running") return { x, y, width, height };
          const list = el.parentElement;
          if (el.offsetParent === list) {
            const box = list.getBoundingClientRect();
            return {
              x: box.x + list.clientLeft + el.offsetLeft - list.scrollLeft,
              y: box.y + list.clientTop + el.offsetTop - list.scrollTop,
              width,
              height,
            };
          }
          const [dx, dy = 0] = getComputedStyle(el).translate.split(" ").map(parseFloat);
          return { x: x - (dx || 0), y: y - (dy || 0), width, height };
        },

        // Every item as it is seen now, from the corner of the wrapper, so that a page
        // that scrolls or grows above it moves nothing. The held item is its stand-in.
        rects() {
          const root = this.el.getBoundingClientRect();
          const rects = new Map();
          for (const list of this.lists()) {
            for (const el of this.items(list)) {
              // A card in a held column is drawn with it.
              if (this.move?.block.some((held) => held !== el && held.contains(el))) continue;
              const held = this.move?.block.indexOf(el) ?? -1;
              const stand = held >= 0 && this.move.stands?.[held];
              if (held >= 0 && !stand?.isConnected && this.move.list.hasAttribute("data-move-folded")) continue;
              const box = (stand?.isConnected ? stand : el).getBoundingClientRect();
              rects.set(el, { x: box.x - root.x, y: box.y - root.y, list });
            }
          }
          return rects;
        },

        slide(before) {
          for (const slide of this.slides.values()) slide.cancel();
          this.slides.clear();
          const { duration, easing } = this.pace();
          if (!duration || !before) return;
          const shift = new Map();
          const now = this.rects();
          for (const [el, to] of now) {
            const from = before.get(el);
            if (!from) continue;
            const held = this.move?.block.indexOf(el) ?? -1;
            const moves = held < 0 ? el : this.move.stands?.[held];
            if (!moves?.isConnected) continue;
            // A card goes along with its column: only what is left is its own.
            const outer = shift.get(el.parentElement.closest("[data-move-item]")) || { x: 0, y: 0 };
            const dx = from.x - to.x;
            const dy = from.y - to.y;
            shift.set(el, { x: dx, y: dy });
            const [x, y] = [dx - outer.x, dy - outer.y];
            if (Math.abs(x) < 1 && Math.abs(y) < 1) continue;
            this.slides.set(
              moves,
              moves.animate([{ translate: `${x}px ${y}px` }, { translate: "0px 0px" }], { duration, easing }),
            );
          }
        },
      };
    </script>
    """
  end

  @doc """
  The attributes of a list inside `move_area/1`: `kind` (items move between lists of one
  kind), `label`, `axis` (`list`, `row` or `grid`), `grab` (`"item"` when the whole item is
  the grip), `on_move`, `target`, `full` (takes nothing from another list), `folded` with
  `count` (shows no items), `max_depth` and `indent`.
  """
  @spec list_attrs(term(), keyword()) :: map()
  def list_attrs(value, opts) do
    nested = Keyword.get(opts, :max_depth, 0) > 0

    %{
      "data-move-list": to_string(value),
      "data-move-kind": Keyword.fetch!(opts, :kind),
      "data-move-label": opts[:label],
      "data-move-axis": opts[:axis] || "list",
      "data-move-grab": opts[:grab],
      "data-move-full": opts[:full] == true,
      "data-move-folded": opts[:folded] == true,
      "data-move-count": opts[:count],
      "data-move-max-depth": nested && opts[:max_depth],
      "data-move-indent": nested && opts[:indent],
      "data-on-move": to_js(opts[:on_move], opts[:target])
    }
  end

  @doc "The attributes of an item inside `move_area/1`. `depth` and `disabled` are optional."
  @spec item_attrs(term(), String.t(), keyword()) :: map()
  def item_attrs(value, label, opts \\ []) do
    %{
      "data-move-item": to_string(value),
      "data-move-label": label,
      "data-move-depth": opts[:depth],
      "data-move-locked": opts[:disabled] == true
    }
  end

  @doc "The DOM id of an item: the value as it is, or encoded when it cannot stand in an id."
  @spec item_id(String.t(), term()) :: String.t()
  def item_id(id, value) do
    value = to_string(value)

    if value =~ ~r/\A[\w-]+\z/,
      do: "#{id}-item-#{value}",
      else: "#{id}-item-#{Base.url_encode64(value, padding: false)}"
  end

  @doc """
  Puts `items` in the order of an `on_change` event. `key` is the field that holds the
  value, `:id` unless you say otherwise.

  Only your own items come back, each once: a value that is not in the list is left out, and
  an item the event does not name stays, at the end. With nested items, the moved item and
  what is under it get their new `:depth`.
  """
  @spec reorder([map()], map(), atom()) :: [map()]
  def reorder(items, %{"value" => order} = params, key \\ :id) when is_list(order) do
    places = order |> Enum.with_index() |> Map.new()

    sorted =
      Enum.sort_by(items, &Map.get(places, to_string(Map.fetch!(&1, key)), map_size(places)))

    case params do
      %{"depth" => depth, "item" => item} when is_integer(depth) and depth >= 0 ->
        sink(sorted, to_string(item), depth, key)

      _flat ->
        sorted
    end
  end

  defp sink(items, value, depth, key) do
    case Enum.split_while(items, &(to_string(Map.fetch!(&1, key)) != value)) do
      {_all, []} ->
        items

      {before, [item | rest]} ->
        {under, rest} = Enum.split_while(rest, &(&1.depth > item.depth))
        shift = depth - item.depth
        before ++ Enum.map([item | under], &%{&1 | depth: &1.depth + shift}) ++ rest
    end
  end

  # What is said, by what happened: in one list, among several lists, and in nested items.
  defp announcements do
    b = %{
      label: "{label}",
      list: "{list}",
      position: "{position}",
      count: "{count}",
      level: "{level}"
    }

    %{
      lifted: %{
        one: dgettext("moja_ui", "%{label} picked up. Position %{position} of %{count}.", b),
        list:
          dgettext("moja_ui", "%{label} picked up. %{list}, position %{position} of %{count}.", b)
      },
      moved: %{
        one: dgettext("moja_ui", "Position %{position} of %{count}.", b),
        level: dgettext("moja_ui", "Position %{position} of %{count}, level %{level}.", b)
      },
      entered: %{
        one: dgettext("moja_ui", "%{list}, position %{position} of %{count}.", b)
      },
      dropped: %{
        one: dgettext("moja_ui", "%{label} moved to position %{position} of %{count}.", b),
        list:
          dgettext("moja_ui", "%{label} moved to %{list}, position %{position} of %{count}.", b)
      },
      same: %{one: dgettext("moja_ui", "%{label} put down in the same place.", b)},
      canceled: %{one: dgettext("moja_ui", "%{label} is back in its place.", b)},
      refused: %{one: dgettext("moja_ui", "%{label} was not moved.", b)},
      full: %{one: dgettext("moja_ui", "%{list} is full.", b)},
      gone: %{one: dgettext("moja_ui", "%{label} is no longer here.", b)}
    }
  end

  defp to_js(nil, _target), do: nil
  defp to_js(%JS{} = js, _target), do: js
  defp to_js(event, nil) when is_binary(event), do: JS.push(event)
  defp to_js(event, target) when is_binary(event), do: JS.push(event, target: target)
end
