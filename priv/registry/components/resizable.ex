defmodule MojaUI.Components.Resizable do
  @moduledoc """
  Panels side by side (or stacked) that the person can make bigger or smaller.

  Class B: markup plus a colocated hook (`phx-hook=".Resizable"`), no UI SDK.
  A group lays its panels out with flexbox; the handle between two panels is a
  focusable separator that moves with the arrow keys or a drag, and the hook
  keeps the panels' sizes, in percent of the group.

      <.resizable_panel_group id="layout" class="min-h-[200px] max-w-md rounded-lg border">
        <.resizable_panel id="layout-a" default_size={25} min_size={15}>One</.resizable_panel>
        <.resizable_handle with_handle />
        <.resizable_panel id="layout-b" default_size={75}>Two</.resizable_panel>
      </.resizable_panel_group>

  `orientation="vertical"` stacks the panels; give the group a height. Panels
  take `default_size`, `min_size` and `max_size` as percentages of the group
  (give every panel a `default_size`, and let them add up to 100). Panels need an
  `id`, because the handle names the panel it controls with `aria-controls`.
  Panels can nest: a vertical group can sit inside a panel of a horizontal one.

  A handle is the separator of the WAI-ARIA "Window Splitter" pattern. It
  controls the panel before it: `aria-valuenow` is that panel's size in percent,
  and `aria-valuemin` and `aria-valuemax` are the limits the neighbouring panel
  leaves it. The hook sets these three and `aria-controls` in the browser and
  sets them again after every patch, so a server update never resets the sizes
  the person chose. `dir="rtl"` works: the first panel is on the right, and the
  arrow keys swap.

  `on_resize` is sent once when a drag or a key step ends — not on every
  pointer move. It receives `%{"id" => id, "value" => sizes}`, where `sizes`
  maps each panel's `id` to its size in percent of the group. Nothing is sent
  while the attribute is not set.

  ## Keyboard

  Pattern: Window Splitter

  | Key | Action |
  |---|---|
  | `ArrowRight` | In a horizontal group, makes the panel before the handle bigger (smaller in `dir="rtl"`) |
  | `ArrowLeft` | In a horizontal group, makes it smaller (bigger in `dir="rtl"`) |
  | `ArrowDown` | In a vertical group, makes the panel above the handle bigger |
  | `ArrowUp` | In a vertical group, makes it smaller |
  | `Home` | Makes the panel before the handle as small as its limits allow |
  | `End` | Makes it as big as its limits allow |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "resizable"

  @orientations ~w(horizontal vertical)

  @doc """
  The group: lays its panels and handles in a row or a column.
  """
  attr :id, :string, required: true, doc: "Required: the hook finds its panels and handles by it."

  attr :orientation, :string,
    default: "horizontal",
    values: @orientations,
    doc: "`vertical` stacks the panels; give the group a height."

  attr :step, :integer,
    default: 10,
    doc: "How many percent one arrow key press moves a handle."

  attr :on_resize, :any,
    default: nil,
    doc:
      ~s|An event name or a `%JS{}`, sent when a drag or key step ends: `%{"id" => id, "value" => sizes}`.|

  attr :target, :any, default: nil, doc: "`phx-target` for `on_resize`."
  attr :class, :any, default: nil
  attr :rest, :global, doc: "Spread on the root: `dir`, `data-*`."
  slot :inner_block, required: true

  def resizable_panel_group(assigns) do
    assigns = assign(assigns, :push_resize, to_js(assigns.on_resize, assigns.target))

    ~H"""
    <div
      id={@id}
      data-slot="resizable-panel-group"
      data-orientation={@orientation}
      data-step={@step}
      data-on-resize={@push_resize}
      phx-hook=".Resizable"
      class={cn(["flex h-full w-full data-[orientation=vertical]:flex-col", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Resizable">
      const KEYS = {
        horizontal: { grow: "ArrowRight", shrink: "ArrowLeft" },
        vertical: { grow: "ArrowDown", shrink: "ArrowUp" },
      };

      const round = (value) => Math.round(value * 100) / 100;

      export default {
        mounted() {
          // Panel sizes in percent, by panel id. They live here, not in the
          // markup, because the person owns them and a patch must keep them.
          this.sizes = new Map();
          this.drag = null;
          this.onKeydown = (event) => {
            const handle = this.handleOf(event.target);
            if (!handle || event.defaultPrevented) return;
            if (event.altKey || event.ctrlKey || event.metaKey || event.shiftKey) return;
            const index = this.handles().indexOf(handle);
            const keys = KEYS[this.orientation()];
            const rtl = this.orientation() === "horizontal" && this.rtl();
            const step = Number(this.el.dataset.step) || 10;
            let delta;
            if (event.key === keys.grow) delta = rtl ? -step : step;
            else if (event.key === keys.shrink) delta = rtl ? step : -step;
            else if (event.key === "Home") delta = -Infinity;
            else if (event.key === "End") delta = Infinity;
            else return;
            event.preventDefault();
            const before = JSON.stringify([...this.sizes]);
            this.resize(index, delta);
            if (JSON.stringify([...this.sizes]) !== before) this.sendResize();
          };
          this.onPointerdown = (event) => {
            const handle = this.handleOf(event.target);
            if (!handle || event.button !== 0) return;
            const index = this.handles().indexOf(handle);
            const vertical = this.orientation() === "vertical";
            const panels = this.panels();
            const pixels = panels.map((panel) => this.extent(panel));
            const total = pixels.reduce((sum, value) => sum + value, 0);
            if (!total) return;
            event.preventDefault();
            handle.focus({ preventScroll: true });
            handle.setPointerCapture(event.pointerId);
            this.drag = {
              handle,
              index,
              vertical,
              pointer: event.pointerId,
              from: vertical ? event.clientY : event.clientX,
              ids: panels.map((panel) => panel.id),
              sizes: panels.map((panel) => this.sizes.get(panel.id)),
              total,
              sum: panels.reduce((sum, panel) => sum + this.sizes.get(panel.id), 0),
              sign: !vertical && this.rtl() ? -1 : 1,
            };
            handle.dataset.resizeHandleState = "drag";
          };
          this.onPointermove = (event) => {
            const drag = this.drag;
            if (!drag || event.pointerId !== drag.pointer) return;
            const moved = (drag.vertical ? event.clientY : event.clientX) - drag.from;
            const delta = ((moved * drag.sign) / drag.total) * drag.sum;
            this.resize(drag.index, delta, drag.sizes);
          };
          this.onPointerup = (event) => {
            const drag = this.drag;
            if (!drag || event.pointerId !== drag.pointer) return;
            this.drag = null;
            delete drag.handle.dataset.resizeHandleState;
            // on_resize goes once, when the drag ends, and only if it moved.
            if (drag.ids.some((id, i) => this.sizes.get(id) !== drag.sizes[i])) {
              this.sendResize();
            }
          };
          this.el.addEventListener("keydown", this.onKeydown);
          this.el.addEventListener("pointerdown", this.onPointerdown);
          this.el.addEventListener("pointermove", this.onPointermove);
          this.el.addEventListener("pointerup", this.onPointerup);
          this.el.addEventListener("pointercancel", this.onPointerup);
          this.layout();
        },

        updated() {
          this.layout();
        },

        destroyed() {
          this.el.removeEventListener("keydown", this.onKeydown);
          this.el.removeEventListener("pointerdown", this.onPointerdown);
          this.el.removeEventListener("pointermove", this.onPointermove);
          this.el.removeEventListener("pointerup", this.onPointerup);
          this.el.removeEventListener("pointercancel", this.onPointerup);
        },

        orientation() {
          return this.el.dataset.orientation === "vertical" ? "vertical" : "horizontal";
        },

        rtl() {
          return getComputedStyle(this.el).direction === "rtl";
        },

        // Only this group's own panels and handles, not those of a nested group.
        own(selector) {
          return [...this.el.querySelectorAll(selector)].filter(
            (node) => node.closest("[data-slot=resizable-panel-group]") === this.el,
          );
        },

        panels() {
          return this.own("[data-slot=resizable-panel]");
        },

        handles() {
          return this.own("[data-slot=resizable-handle]");
        },

        handleOf(node) {
          const handle = node.closest?.("[data-slot=resizable-handle]");
          return handle && this.handles().includes(handle) ? handle : null;
        },

        extent(panel) {
          const box = panel.getBoundingClientRect();
          return this.orientation() === "vertical" ? box.height : box.width;
        },

        limits(panel) {
          const min = Number(panel.dataset.minSize);
          const max = Number(panel.dataset.maxSize);
          return {
            min: Number.isFinite(min) ? min : 0,
            max: Number.isFinite(max) && panel.dataset.maxSize !== "" ? max : 100,
          };
        },

        // Gives every panel a size (the ones the person set, or the default
        // from the markup, or an equal share of what is left) and draws them.
        layout() {
          const panels = this.panels();
          const known = new Map();
          for (const panel of panels) {
            if (this.sizes.has(panel.id)) known.set(panel.id, this.sizes.get(panel.id));
            else if (panel.dataset.defaultSize) known.set(panel.id, Number(panel.dataset.defaultSize));
          }
          const missing = panels.filter((panel) => !known.has(panel.id));
          const left = Math.max(100 - [...known.values()].reduce((sum, value) => sum + value, 0), 0);
          for (const panel of missing) known.set(panel.id, left / missing.length);
          const sum = [...known.values()].reduce((total, value) => total + value, 0);
          this.sizes = new Map();
          for (const panel of panels) {
            // Sizes always add up to 100, also after a panel came or went.
            this.sizes.set(panel.id, sum ? round((known.get(panel.id) / sum) * 100) : 0);
          }
          this.paint();
        },

        // Moves the boundary after panel `index` by `delta` percent, within the
        // limits of the two panels it lies between. `from` is the start of a
        // drag, so a drag is measured from where it began.
        resize(index, delta, from) {
          const panels = this.panels();
          const before = panels[index];
          const after = panels[index + 1];
          if (!before || !after) return;
          const a = from ? from[index] : this.sizes.get(before.id);
          const b = from ? from[index + 1] : this.sizes.get(after.id);
          const lo = this.limits(before);
          const hi = this.limits(after);
          const smallest = Math.max(lo.min, a + b - hi.max);
          const biggest = Math.min(lo.max, a + b - hi.min);
          const next = Math.min(Math.max(a + delta, smallest), biggest);
          this.sizes.set(before.id, round(next));
          this.sizes.set(after.id, round(a + b - next));
          this.paint();
        },

        paint() {
          const panels = this.panels();
          for (const panel of panels) {
            const size = this.sizes.get(panel.id);
            panel.style.flex = `${size} 1 0px`;
          }
          this.handles().forEach((handle, index) => {
            const before = panels[index];
            const after = panels[index + 1];
            if (!before || !after) return;
            const total = this.sizes.get(before.id) + this.sizes.get(after.id);
            const lo = this.limits(before);
            const hi = this.limits(after);
            const set = (name, value) => {
              if (handle.getAttribute(name) !== value) handle.setAttribute(name, value);
            };
            set("aria-orientation", this.orientation() === "vertical" ? "horizontal" : "vertical");
            set("aria-controls", before.id);
            set("aria-valuemin", String(Math.round(Math.max(lo.min, total - hi.max))));
            set("aria-valuemax", String(Math.round(Math.min(lo.max, total - hi.min))));
            set("aria-valuenow", String(Math.round(this.sizes.get(before.id))));
          });
        },

        // on_resize: the panels' sizes by id, pushed with the component's
        // `data-on-resize` ops (the same merge as the runtime's).
        sendResize() {
          const encoded = this.el.dataset.onResize;
          const liveSocket = this.liveSocket;
          if (!encoded || !liveSocket) return;
          let ops;
          try {
            ops = JSON.parse(encoded);
          } catch (_) {
            return;
          }
          const payload = { id: this.el.id, value: Object.fromEntries(this.sizes) };
          const merged = ops.map(([op, args]) =>
            op === "push"
              ? [op, { ...args, value: { ...(args.value || {}), ...payload } }]
              : [op, args],
          );
          liveSocket.execJS(this.el, JSON.stringify(merged));
        },
      };
    </script>
    """
  end

  @doc """
  One panel. Its size is a share of the group, in percent.
  """
  attr :id, :string, required: true, doc: "Required: the handle before the next panel names it."

  attr :default_size, :any,
    default: nil,
    doc: "The size at the start, in percent. Give every panel one; they should add up to 100."

  attr :min_size, :any, default: 0, doc: "The smallest size in percent (a number)."
  attr :max_size, :any, default: 100, doc: "The biggest size in percent (a number)."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def resizable_panel(assigns) do
    ~H"""
    <div
      id={@id}
      data-slot="resizable-panel"
      data-default-size={@default_size}
      data-min-size={@min_size}
      data-max-size={@max_size}
      style={@default_size && "flex: #{@default_size} 1 0px"}
      class={cn(["min-h-0 min-w-0 overflow-hidden", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  @doc """
  The handle between two panels: a focusable separator.
  """
  attr :with_handle, :boolean,
    default: false,
    doc: "Shows a grip (a Lucide `grip-vertical`) on the handle."

  attr :label, :string,
    default: nil,
    doc: "The accessible name. Defaults to \"Resize\" in the page's language."

  attr :class, :any, default: nil
  attr :rest, :global

  def resizable_handle(assigns) do
    ~H"""
    <div
      role="separator"
      tabindex="0"
      aria-label={@label || dgettext("moja_ui", "Resize")}
      data-slot="resizable-handle"
      class={
        cn([
          "relative flex shrink-0 touch-none items-center justify-center bg-border",
          "after:absolute after:content-['']",
          "[[data-orientation=horizontal]>&]:w-px [[data-orientation=horizontal]>&]:cursor-col-resize",
          "[[data-orientation=horizontal]>&]:after:inset-y-0 [[data-orientation=horizontal]>&]:after:start-1/2 [[data-orientation=horizontal]>&]:after:w-1 [[data-orientation=horizontal]>&]:after:-translate-x-1/2 [[data-orientation=horizontal]>&]:after:rtl:translate-x-1/2",
          "[[data-orientation=vertical]>&]:h-px [[data-orientation=vertical]>&]:w-full [[data-orientation=vertical]>&]:cursor-row-resize",
          "[[data-orientation=vertical]>&]:after:inset-x-0 [[data-orientation=vertical]>&]:after:top-1/2 [[data-orientation=vertical]>&]:after:h-1 [[data-orientation=vertical]>&]:after:-translate-y-1/2",
          @class
        ])
      }
      {@rest}
    >
      <div
        :if={@with_handle}
        class="z-10 flex h-4 w-3 items-center justify-center rounded-xs border bg-border [[data-orientation=vertical]>*>&]:rotate-90"
      >
        <.icon name="grip-vertical" class="size-2.5" />
      </div>
    </div>
    """
  end

  defp to_js(nil, _target), do: nil
  defp to_js(%JS{} = js, _target), do: js
  defp to_js(event, nil) when is_binary(event), do: JS.push(event)
  defp to_js(event, target) when is_binary(event), do: JS.push(event, target: target)

  defp to_js(other, _target) do
    raise ArgumentError,
          "resizable expects on_resize as an event name or a %JS{}, got: #{inspect(other)}"
  end
end
