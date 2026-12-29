defmodule MojaUI.Components.SignaturePad do
  @moduledoc """
  A field that is signed with a finger, a pen or the mouse.

  Markup and a small colocated hook. The line is drawn as an SVG path whose width follows
  the pressure of a pen, or the speed of a finger or the mouse.

      <.field :let={c} field={@form[:signature]} label="Signature">
        <.signature_pad {c} />
      </.field>

  It is a form field: `phx-change` runs when a stroke ends, and a submit sends the ink under
  `name`. The whole field is one value, empty until someone signs.

  ## What the server gets

  With `format="path"`, the default, the value is the `d` of an SVG path in a box of
  600 by 200, whatever the size of the pad on the screen. It is short, it stays sharp in print,
  and `signature/1` shows it again:

      <.signature value={@contract.signature} label="Signed by the tenant" />

  With `format="png"` the value is a `data:image/png;base64,…` address: black ink on a clear
  ground, 1200 by 400 pixels, for a program that wants a picture. A picture has no strokes, so
  one that came from the server can be cleared but not undone.

  A value comes from the browser, so check it before you keep it: `valid?/1` says whether it is
  a path or a PNG of this pad.

  ## Without a pointer

  Not everyone can draw. A button under the pad changes it to a text field, where the person
  types their name as their signature. That text is sent beside the ink, under the same name with
  `_typed` after it: `contract[signature]` and `contract[signature_typed]`. The one that is not
  in use is empty. Accept either of them. `typed={false}` takes the button away; then
  offer another way to sign.

  With `field` the pad finds the typed name in the form. Inside `<.field :let={c}>` it does not see
  the form, so hand it over: `typed_value={@form.params["signature_typed"]}`.

  ## The server owns the value

  A new value from the server replaces the ink. A stroke in progress stays through a
  patch. The ink that the server has not been told of, in a form without `phx-change`, stays too.
  When the server answers a stroke and may refuse it, add `data-moja-controlled`: the pad then goes
  back to the server's value if that did not change.

  ## Keyboard

  Pattern: none

  | Key | Action |
  |---|---|
  | `Tab` | Moves to Undo, Clear and the button that lets you type your name |
  | `Enter`, `Space` | Presses the button |
  | `Ctrl + Z` | On one of the buttons: takes the last stroke back |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "signature_pad"

  # The box the ink is written in, whatever the size on the screen.
  @view "0 0 600 200"
  @path ~r/\A[MLQAZ0-9., -]+\z/
  @png "data:image/png;base64,"

  @tones %{
    "default" => "text-foreground",
    "primary" => "text-primary",
    "info" => "text-info"
  }

  @styles [
    base: "group/pad flex w-full flex-col gap-1.5",
    variants: [
      size: %{"sm" => "max-w-xs", "default" => "max-w-md", "lg" => "max-w-2xl", "full" => ""}
    ],
    defaults: [size: "default"]
  ]

  @surfaces [
    base:
      "relative aspect-3/1 w-full overflow-hidden rounded-md border " <>
        "transition-colors has-[input:focus-visible]:border-ring " <>
        "group-aria-invalid/pad:border-destructive",
    variants: [
      variant: %{
        "outline" => "border-input bg-transparent shadow-xs dark:bg-input/30",
        "filled" => "border-transparent bg-muted dark:bg-input/50",
        "dashed" => "border-dashed border-muted-foreground/50 bg-transparent"
      }
    ],
    defaults: [variant: "outline"]
  ]

  attr :id, :string,
    default: nil,
    doc: "Required unless `field` is given. The ids of the parts come from it."

  attr :name, :string, doc: "The name the ink is sent under. With `field`, it comes from it."

  attr :value, :any,
    doc: "A path or a PNG address, as this pad sends it. With `field`, it comes from it."

  attr :field, Phoenix.HTML.FormField,
    doc: "A form field, such as `@form[:signature]`. Gives id, name, value and `aria-invalid`."

  attr :format, :string,
    default: "path",
    values: ~w(path png),
    doc: "What is sent: the `d` of an SVG path, or a PNG as a `data:` address."

  attr :typed, :boolean,
    default: true,
    doc: "Offers a text field for the name instead of drawing."

  attr :typed_name, :string,
    default: nil,
    doc: "The name the typed name is sent under. Defaults to `name` with `_typed` after it."

  attr :typed_value, :string,
    default: nil,
    doc: "The typed name the server holds. With `field`, it comes from the form's params."

  attr :pen, :string,
    default: "medium",
    values: ~w(fine medium broad),
    doc: "How thick the line is."

  attr :tone, :string,
    default: "default",
    values: ~w(default primary info),
    doc: "The colour of the ink on the screen, from the theme."

  attr :guide, :string,
    default: "line",
    values: ~w(line cross none),
    doc: "The line to sign on: a line, a line with a cross before it, or none."

  attr :variant, :string,
    default: "outline",
    values: ~w(outline filled dashed),
    doc: "The look of the box."

  attr :size, :string,
    default: "default",
    values: ~w(sm default lg full),
    doc: "The greatest width: 320, 448 or 672 px, or all there is. It is always 3 wide by 1 high."

  attr :controls, :string,
    default: "below",
    values: ~w(below inside),
    doc: "Undo and Clear as words under the box, or as icons in its corner."

  attr :placeholder, :string,
    default: nil,
    doc: "Shown while it is empty. Defaults to the translated \"Sign here\"."

  attr :label, :string,
    default: nil,
    doc: "The accessible name. Inside `<.field>`, its label names the pad."

  attr :disabled, :boolean, default: false

  attr :readonly, :boolean,
    default: false,
    doc: "Shows the signature and sends it, without a way to change it."

  attr :on_change, :any,
    default: nil,
    doc:
      ~s(Event name or `%JS{}` for a pad outside a form: `%{"id" => id, "value" => value, "typed" => text}`.)

  attr :target, :any, default: nil, doc: "`phx-target` for `on_change`."
  attr :class, :any, default: nil, doc: "Merged after the base classes, on the root."
  attr :rest, :global, doc: "Spread on the root: `aria-*`, `data-*`."

  def signature_pad(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    errors = if Phoenix.Component.used_input?(field), do: field.errors, else: []

    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id)
    |> assign(:rest, if(errors == [], do: assigns.rest, else: invalid(assigns.rest)))
    |> assign(:typed_value, assigns.typed_value || field.form.params["#{field.field}_typed"])
    |> assign_new(:name, fn -> field.name end)
    |> assign_new(:value, fn -> field.value end)
    |> signature_pad()
  end

  def signature_pad(%{id: nil}) do
    raise ArgumentError, "signature_pad needs an `id` (or a `field`), because its hook does"
  end

  def signature_pad(assigns) do
    value = safe(assigns[:value])
    typed_value = if assigns.typed, do: assigns.typed_value || "", else: ""
    name = assigns[:name]

    assigns =
      assigns
      |> assign(:name, name)
      |> assign(:typed_name, assigns.typed_name || typed_name(name))
      |> assign(:value, value)
      |> assign(:typed_value, typed_value)
      |> assign(:empty?, value == "")
      |> assign(:mode, if(value == "" and typed_value != "", do: "type", else: "draw"))
      |> assign(:locked?, assigns.disabled or assigns.readonly)
      |> assign(:view, @view)
      |> assign(:tone_class, Map.fetch!(@tones, assigns.tone))
      |> assign(:surface, variants(@surfaces, assigns))
      |> assign(:classes, variants(@styles, assigns))
      |> assign(:rest, name_group(assigns))
      |> assign(:change, to_js(assigns.on_change, assigns.target))
      |> assign(
        :texts,
        JSON.encode!(%{
          empty: dgettext("moja_ui", "Not signed yet"),
          signed: dgettext("moja_ui", "Signed"),
          undone: dgettext("moja_ui", "Last stroke removed"),
          cleared: dgettext("moja_ui", "Signature cleared")
        })
      )

    ~H"""
    <div
      id={"#{@id}-pad"}
      role="group"
      phx-hook=".SignaturePad"
      phx-mounted={JS.ignore_attributes(["data-mode", "data-empty", "data-drawing"])}
      data-slot="signature-pad"
      data-mode={@mode}
      data-empty={@empty?}
      data-format={@format}
      data-pen={@pen}
      data-locked={@locked?}
      data-disabled={@disabled}
      data-moja-value={@value}
      data-text={@texts}
      data-on-change={@change}
      data-moja-id={@id}
      class={cn([@classes, @disabled && "opacity-50", @class])}
      {@rest}
    >
      <div data-slot="signature-pad-surface" class={@surface}>
        <span
          :if={@guide != "none"}
          aria-hidden="true"
          class="pointer-events-none absolute inset-x-[6%] bottom-[22%] flex items-end gap-1.5 text-muted-foreground"
        >
          <.icon :if={@guide == "cross"} name="x" class="-mb-0.5 size-3.5" />
          <span class="h-px flex-1 bg-muted-foreground/50"></span>
        </span>
        <span
          :if={not @locked?}
          aria-hidden="true"
          data-slot="signature-pad-placeholder"
          class={[
            "pointer-events-none absolute inset-0 flex items-center justify-center pb-[6%] text-sm text-muted-foreground",
            "transition-opacity duration-(--motion-fast) ease-enter group-not-data-empty/pad:opacity-0",
            "group-data-drawing/pad:opacity-0 group-data-[mode=type]/pad:opacity-0"
          ]}
        >
          {@placeholder || dgettext("moja_ui", "Sign here")}
        </span>
        <div
          id={"#{@id}-surface"}
          phx-update="ignore"
          role="img"
          aria-label={
            if @empty?, do: dgettext("moja_ui", "Not signed yet"), else: dgettext("moja_ui", "Signed")
          }
          class={[
            "absolute inset-0 group-data-[mode=type]/pad:hidden",
            "not-group-data-locked/pad:cursor-crosshair not-group-data-locked/pad:touch-none",
            "duration-(--motion-fast) ease-enter"
          ]}
        >
          <svg viewBox={@view} aria-hidden="true" class={["size-full select-none", @tone_class]}>
            <image :if={png?(@value)} href={@value} width="600" height="200" class="dark:invert" />
            <path :if={not @empty? and not png?(@value)} d={@value} fill="currentColor" />
          </svg>
          <%!-- No `type="hidden"`: LiveView counts such a field as used from the start, so after a
               lost connection its error would show before anyone signed. --%>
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
        </div>
        <input
          :if={@typed}
          type="text"
          id={"#{@id}-typed"}
          name={@typed_name}
          value={@typed_value}
          disabled={@disabled}
          readonly={@readonly}
          maxlength="120"
          autocomplete="name"
          spellcheck="false"
          aria-label={dgettext("moja_ui", "Your name as your signature")}
          placeholder={dgettext("moja_ui", "Type your name")}
          class={[
            "absolute inset-x-[4%] top-[18%] bottom-[23%] hidden min-w-0 rounded-md bg-transparent px-[2%]",
            "font-serif text-2xl italic outline-none placeholder:text-base placeholder:text-muted-foreground",
            "placeholder:not-italic group-data-[mode=type]/pad:block",
            "focus-visible:ring-[1.5px] focus-visible:ring-inset focus-visible:ring-ring",
            @tone_class
          ]}
        />
        <div
          :if={@controls == "inside" and not @locked?}
          class="absolute end-1 top-1 flex gap-0.5 group-data-[mode=type]/pad:hidden"
        >
          <.button
            id={"#{@id}-undo"}
            variant="ghost"
            size="icon-sm"
            label={dgettext("moja_ui", "Undo")}
            title={dgettext("moja_ui", "Undo")}
            data-pad="undo"
            class={tool()}
          >
            <.icon name="rotate-ccw" />
          </.button>
          <.button
            id={"#{@id}-clear"}
            variant="ghost"
            size="icon-sm"
            label={dgettext("moja_ui", "Clear")}
            title={dgettext("moja_ui", "Clear")}
            data-pad="clear"
            class={tool()}
          >
            <.icon name="trash-2" />
          </.button>
        </div>
      </div>
      <div
        :if={not @locked? and (@controls == "below" or @typed)}
        data-slot="signature-pad-controls"
        class="flex min-h-8 flex-wrap items-center gap-1"
      >
        <div :if={@controls == "below"} class="flex gap-1 group-data-[mode=type]/pad:hidden">
          <.button
            id={"#{@id}-undo"}
            variant="ghost"
            size="sm"
            data-pad="undo"
            class={tool()}
          >
            <.icon name="rotate-ccw" />{dgettext("moja_ui", "Undo")}
          </.button>
          <.button
            id={"#{@id}-clear"}
            variant="ghost"
            size="sm"
            data-pad="clear"
            class={tool()}
          >
            <.icon name="trash-2" />{dgettext("moja_ui", "Clear")}
          </.button>
        </div>
        <.button
          :if={@typed}
          id={"#{@id}-mode"}
          variant="ghost"
          size="sm"
          data-pad="mode"
        >
          <span class="group-data-[mode=type]/pad:hidden">
            {dgettext("moja_ui", "Type your name instead")}
          </span>
          <span class="hidden group-data-[mode=type]/pad:inline">
            {dgettext("moja_ui", "Draw instead")}
          </span>
        </.button>
      </div>
      <span id={"#{@id}-status"} role="status" phx-update="ignore" class="sr-only"></span>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".SignaturePad">
      // The strokes live here, between patches: the drawing and the hidden input are ignored
      // by LiveView. A stroke is the text of a closed path, and the value is those texts with
      // a space between them, so a value from the server can be undone stroke by stroke.
      const WIDTH = 600, HEIGHT = 200;
      const PENS = { fine: 2.4, medium: 3.6, broad: 5.6 };
      const PNG = "data:image/";
      const SVG = "http://www.w3.org/2000/svg";
      const n = (v) => String(Math.round(v * 10) / 10);

      // The outline of a line through points of their own width, as one or more closed
      // paths. All run the same way round, so where they cross nothing is cut out.
      function outline(points) {
        const parts = [];
        let from = 0;
        for (let i = 1; i < points.length - 1; i++) {
          const a = points[i - 1], b = points[i], c = points[i + 1];
          // A sharp turn starts a new part, with a round end on both.
          if ((b.x - a.x) * (c.x - b.x) + (b.y - a.y) * (c.y - b.y) < 0) {
            parts.push(points.slice(from, i + 1));
            from = i;
          }
        }
        parts.push(points.slice(from));
        return parts.map(part).join("");
      }

      function part(points) {
        const last = points.length - 1;
        const first = points[0];
        if (!last) {
          const r = n(first.w * 0.7), x = first.x, y = n(first.y), d = first.w * 0.7;
          return `M${n(x - d)},${y}A${r},${r},0,1,0,${n(x + d)},${y}A${r},${r},0,1,0,${n(x - d)},${y}Z`;
        }
        const near = [], far = [];
        points.forEach((p, i) => {
          const a = points[Math.max(0, i - 1)], b = points[Math.min(last, i + 1)];
          const long = Math.hypot(b.x - a.x, b.y - a.y) || 1;
          const dx = (-(b.y - a.y) / long) * (p.w / 2), dy = ((b.x - a.x) / long) * (p.w / 2);
          near.push([p.x + dx, p.y + dy]);
          far.unshift([p.x - dx, p.y - dy]);
        });
        const at = ([x, y]) => `${n(x)},${n(y)}`;
        const side = (line) => {
          let d = "";
          for (let i = 1; i < line.length - 1; i++) {
            const [x, y] = line[i], [u, v] = line[i + 1];
            d += `Q${at(line[i])},${at([(x + u) / 2, (y + v) / 2])}`;
          }
          return d + `L${at(line.at(-1))}`;
        };
        const cap = (p, to) => {
          const r = n(Math.max(p.w / 2, 0.1));
          return `A${r},${r},0,0,0,${at(to)}`;
        };
        return `M${at(near[0])}${side(near)}${cap(points[last], far[0])}${side(far)}${cap(first, near[0])}Z`;
      }

      export default {
        mounted() {
          this.input = document.getElementById(this.el.dataset.mojaId);
          this.surface = document.getElementById(`${this.el.dataset.mojaId}-surface`);
          this.svg = this.surface.querySelector("svg");
          this.status = document.getElementById(`${this.el.dataset.mojaId}-status`);
          this.text = JSON.parse(this.el.dataset.text);
          this.server = this.el.dataset.mojaValue || "";
          this.sent = new Map();
          this.adopt(this.server);

          this.surface.addEventListener("pointerdown", (e) => this.start(e));
          this.surface.addEventListener("pointermove", (e) => this.move(e));
          for (const type of ["pointerup", "pointercancel", "lostpointercapture"])
            this.surface.addEventListener(type, (e) => this.end(e));
          this.el.addEventListener("click", (e) => {
            const button = e.target.closest("[data-pad]"), tool = button?.dataset.pad;
            // Safari gives a pressed button no focus, and Ctrl+Z is for the one that has it.
            button?.focus();
            if (tool === "undo") this.undo();
            else if (tool === "clear") this.clear();
            else if (tool === "mode") this.toggleMode();
          });
          this.el.addEventListener("keydown", (e) => {
            if (e.key.toLowerCase() !== "z" || !(e.ctrlKey || e.metaKey) || e.shiftKey) return;
            if (e.target.matches("input")) return;
            e.preventDefault();
            this.undo();
          });
          this.typed()?.addEventListener("input", () => this.tell());
          this.reset = (e) => e.target.contains(this.el) && setTimeout(() => this.adopt(this.server));
          document.addEventListener("reset", this.reset);
          // LiveView's mark on an input goes with the server's answer to its change.
          this.answers = new MutationObserver(() => {
            if (this.input.hasAttribute("data-phx-ref-lock") || this.live) return;
            if (!this.el.hasAttribute("data-moja-controlled")) return;
            const server = this.el.dataset.mojaValue || "";
            if (this.input.value !== server) this.adopt(server);
          });
          this.answers.observe(this.input, { attributeFilter: ["data-phx-ref-lock"] });
        },

        updated() {
          this.text = JSON.parse(this.el.dataset.text);
          this.input.disabled = "disabled" in this.el.dataset;
          if (this.locked()) this.drop();
          this.marks();
          const server = this.el.dataset.mojaValue || "";
          if (server === this.server) return;
          this.server = server;
          // The ink of a moment ago, which the server gives back after more was drawn, is no news.
          const at = this.sent.get(server);
          if (at && Date.now() - at < 3000) return;
          if (server !== this.input.value) this.adopt(server);
        },

        destroyed() {
          document.removeEventListener("reset", this.reset);
          this.answers.disconnect();
          cancelAnimationFrame(this.frame);
        },

        locked() {
          return "locked" in this.el.dataset;
        },

        typed() {
          return document.getElementById(`${this.el.dataset.mojaId}-typed`);
        },

        // The server's value, drawn with no event.
        adopt(value) {
          this.sent.clear();
          this.kept = null;
          this.picture = value.startsWith(PNG) ? value : null;
          this.strokes = this.picture || !value ? [] : value.split(" ");
          this.input.value = value;
          if (value) this.el.dataset.mode = "draw";
          this.draw();
        },

        draw() {
          this.svg.replaceChildren();
          if (this.picture) {
            const image = document.createElementNS(SVG, "image");
            image.setAttribute("href", this.picture);
            image.setAttribute("width", WIDTH);
            image.setAttribute("height", HEIGHT);
            image.setAttribute("class", "dark:invert");
            this.svg.append(image);
          }
          for (const d of this.strokes) this.svg.append(this.path(d));
          if (this.live) this.svg.append(this.live.path);
          this.marks();
        },

        path(d) {
          const path = document.createElementNS(SVG, "path");
          path.setAttribute("fill", "currentColor");
          path.setAttribute("d", d);
          return path;
        },

        // What is there to undo or clear. A button stays in the tab order with nothing to do,
        // so a press on it does not lose the focus.
        marks() {
          const empty = !this.strokes.length && !this.picture;
          this.el.toggleAttribute("data-empty", empty);
          this.surface.setAttribute("aria-label", empty ? this.text.empty : this.text.signed);
          for (const button of this.el.querySelectorAll("[data-pad=undo], [data-pad=clear]")) {
            const idle = button.dataset.pad === "undo" ? !this.strokes.length : empty;
            button.setAttribute("aria-disabled", String(idle));
          }
        },

        point(e) {
          const box = this.surface.getBoundingClientRect();
          return {
            x: ((e.clientX - box.left) / box.width) * WIDTH,
            y: ((e.clientY - box.top) / box.height) * HEIGHT,
            t: e.timeStamp,
            pressure: e.pointerType === "pen" ? e.pressure : 0,
          };
        },

        start(e) {
          if (this.live || this.locked() || e.button !== 0) return;
          e.preventDefault();
          this.surface.setPointerCapture(e.pointerId);
          const base = PENS[this.el.dataset.pen];
          const p = this.point(e);
          p.w = p.pressure ? this.weight(p, null, base) : base;
          this.live = { id: e.pointerId, base, points: [p], raw: p, path: this.path("") };
          this.svg.append(this.live.path);
          this.el.toggleAttribute("data-drawing", true);
          this.show();
        },

        // A pen says how hard it presses. For the others a fast line is a thin one.
        weight(p, before, base) {
          if (p.pressure) return base * (0.4 + 1.3 * p.pressure);
          const far = Math.hypot(p.x - before.x, p.y - before.y);
          const speed = far / Math.max(1, p.t - before.t);
          return base * (1.3 - 0.85 * Math.min(1, speed / 2));
        },

        move(e) {
          const live = this.live;
          if (!live || e.pointerId !== live.id) return;
          const all = e.getCoalescedEvents?.() ?? [];
          for (const event of all.length ? all : [e]) {
            const raw = this.point(event), last = live.points.at(-1);
            // A little behind the pointer, which takes the shake out of the line.
            const x = last.x + (raw.x - last.x) * 0.7, y = last.y + (raw.y - last.y) * 0.7;
            if (Math.hypot(x - last.x, y - last.y) < 2) continue;
            const w = last.w + (this.weight(raw, live.raw, live.base) - last.w) * 0.35;
            live.points.push({ x, y, w });
            live.raw = raw;
          }
          live.end = this.point(e);
          this.frame ??= requestAnimationFrame(() => this.show());
        },

        show() {
          this.frame = null;
          if (this.live) this.live.path.setAttribute("d", outline(this.live.points));
        },

        end(e) {
          const live = this.live;
          if (!live || e.pointerId !== live.id) return;
          const last = live.points.at(-1), to = live.end;
          if (to && live.points.length > 1 && Math.hypot(to.x - last.x, to.y - last.y) > 0.5)
            live.points.push({ x: to.x, y: to.y, w: last.w * 0.7 });
          this.show();
          const first = !this.strokes.length && !this.picture;
          this.strokes.push(live.path.getAttribute("d"));
          this.live = null;
          this.el.removeAttribute("data-drawing");
          this.changed(first ? this.text.signed : "");
        },

        // A stroke that may not be finished: the server has locked the pad.
        drop() {
          if (!this.live) return;
          this.live.path.remove();
          this.live = null;
          this.el.removeAttribute("data-drawing");
        },

        undo() {
          if (this.locked() || this.live || !this.strokes.length) return;
          this.strokes.pop();
          this.fade(this.ink().slice(-1));
          this.changed(this.text.undone);
        },

        clear() {
          if (this.locked() || this.live || !(this.strokes.length || this.picture)) return;
          this.strokes = [];
          this.picture = null;
          this.fade(this.ink());
          this.changed(this.text.cleared);
        },

        // What is drawn, without what is fading out.
        ink() {
          return [...this.svg.children].filter((el) => !el.dataset.gone);
        },

        // The ink goes at once for the form, and fades for the eye.
        fade(elements) {
          const style = getComputedStyle(this.surface);
          const duration = Number.parseFloat(style.transitionDuration) * 1000 || 0;
          for (const el of elements) {
            el.dataset.gone = "";
            if (!duration) el.remove();
            else el.animate({ opacity: [1, 0] }, { duration }).finished.then(() => el.remove(), () => {});
          }
        },

        toggleMode() {
          if (this.locked()) return;
          const typing = this.el.dataset.mode !== "type", typed = this.typed();
          this.el.dataset.mode = typing ? "type" : "draw";
          // Only the one in use is sent; the other waits here for its turn.
          const ink = this.strokes, picture = this.picture, name = typed.value;
          this.strokes = typing ? [] : this.kept?.ink || [];
          this.picture = typing ? null : this.kept?.picture || null;
          typed.value = typing ? this.kept?.name || "" : "";
          this.kept = typing ? { ink, picture } : { name };
          this.draw();
          if (typing) typed.focus();
          if (name !== typed.value) typed.dispatchEvent(new Event("input", { bubbles: true }));
          if (ink.length || picture || this.strokes.length || this.picture) this.changed("");
        },

        async changed(said) {
          this.marks();
          if (said) this.status.textContent = said;
          const turn = (this.turn = (this.turn || 0) + 1);
          const value = this.el.dataset.format === "png" ? await this.png() : this.strokes.join(" ");
          // Another stroke ended while the picture was made.
          if (turn !== this.turn || value === this.input.value) return;
          this.input.value = value;
          this.sent.set(value, Date.now());
          this.input.dispatchEvent(new Event("input", { bubbles: true }));
          this.tell();
        },

        async png() {
          if (!this.strokes.length) return this.picture || "";
          const canvas = document.createElement("canvas");
          canvas.width = WIDTH * 2;
          canvas.height = HEIGHT * 2;
          const pen = canvas.getContext("2d");
          pen.scale(2, 2);
          const strokes = [...this.strokes];
          if (this.picture) {
            const image = new Image();
            image.src = this.picture;
            await image.decode().then(() => pen.drawImage(image, 0, 0, WIDTH, HEIGHT), () => {});
          }
          for (const d of strokes) pen.fill(new Path2D(d));
          return canvas.toDataURL("image/png");
        },

        // `on_change`, for a pad outside a form.
        tell() {
          if (!this.el.dataset.onChange) return;
          const value = {
            id: this.el.dataset.mojaId,
            value: this.input.value,
            typed: this.typed()?.value ?? "",
          };
          const ops = JSON.parse(this.el.dataset.onChange).map(([op, args]) =>
            op === "push" ? [op, { ...args, value: { ...args.value, ...value } }] : [op, args],
          );
          this.js().exec(JSON.stringify(ops));
        },
      };
    </script>
    """
  end

  @doc "A signature that was given, to look at: what `signature_pad` sent, or a typed name."
  attr :id, :string, default: nil
  attr :value, :string, default: nil, doc: "The path or the PNG address that the pad sent."
  attr :typed, :string, default: nil, doc: "The typed name, shown when `value` is empty."

  attr :label, :string,
    default: nil,
    doc: "Its accessible name. Defaults to the translated \"Signature\"."

  attr :tone, :string,
    default: "default",
    values: ~w(default primary info),
    doc: "The colour of the ink. A PNG is black, and white in the dark theme."

  attr :animate, :boolean, default: false, doc: "The ink appears from its start when it is shown."
  attr :class, :any, default: nil, doc: "Its width: `w-48` unless you give another."
  attr :rest, :global

  def signature(assigns) do
    value = safe(assigns.value)

    assigns =
      assigns
      |> assign(:value, value)
      |> assign(:view, @view)
      |> assign(:text, if(value == "" and assigns.typed not in [nil, ""], do: assigns.typed))
      |> assign(:label, assigns.label || dgettext("moja_ui", "Signature"))
      |> assign(
        :classes,
        cn([
          "block w-48 max-w-full",
          Map.fetch!(@tones, assigns.tone),
          assigns.animate && "animate-reveal",
          assigns.class
        ])
      )

    ~H"""
    <span
      :if={@text}
      id={@id}
      data-slot="signature"
      class={["truncate font-serif text-2xl italic", @classes]}
      {@rest}
    >
      <span class="sr-only">{@label}:</span> {@text}
    </span>
    <svg
      :if={!@text}
      id={@id}
      viewBox={@view}
      role="img"
      aria-label={
        if @value == "", do: "#{@label}: #{dgettext("moja_ui", "Not signed yet")}", else: @label
      }
      data-slot="signature"
      class={@classes}
      {@rest}
    >
      <image :if={png?(@value)} href={@value} width="600" height="200" class="dark:invert" />
      <path :if={@value != "" and not png?(@value)} d={@value} fill="currentColor" />
    </svg>
    """
  end

  @doc """
  Whether a value has the form that this pad sends: a path, or a PNG as a `data:` address.
  The browser sends it, so ask before you keep it. An empty text is not a signature.
  """
  @spec valid?(term()) :: boolean()
  def valid?(@png <> data) when byte_size(data) < 2_000_000 do
    match?({:ok, <<137, "PNG\r\n", 26, "\n", _::binary>>}, Base.decode64(data))
  end

  def valid?("M" <> _ = path) when byte_size(path) < 500_000, do: path =~ @path
  def valid?(_value), do: false

  # What may be drawn. The whole picture is read only by `valid?/1`.
  defp safe(@png <> _data = value), do: value
  defp safe(value), do: if(valid?(value), do: value, else: "")

  defp png?(value), do: String.starts_with?(value, @png)

  defp tool, do: "aria-disabled:cursor-default aria-disabled:opacity-50"

  defp typed_name(nil), do: nil

  defp typed_name(name) do
    if String.ends_with?(name, "]"),
      do: String.replace_suffix(name, "]", "_typed]"),
      else: name <> "_typed"
  end

  # `<.field>` passes `aria-describedby`, also when it is empty, and its label has
  # the id `<id>-label`: that label names the group.
  defp name_group(%{rest: rest} = assigns) do
    cond do
      assigns.label ->
        Map.put(rest, :"aria-label", assigns.label)

      rest[:"aria-label"] || rest[:"aria-labelledby"] ->
        rest

      Map.has_key?(rest, :"aria-describedby") ->
        Map.put(rest, :"aria-labelledby", "#{assigns.id}-label")

      true ->
        Map.put(rest, :"aria-label", dgettext("moja_ui", "Signature"))
    end
  end

  defp invalid(rest), do: Map.put_new(rest, :"aria-invalid", "true")

  defp to_js(nil, _target), do: nil
  defp to_js(%JS{} = js, _target), do: js
  defp to_js(event, nil), do: JS.push(event)
  defp to_js(event, target), do: JS.push(event, target: target)
end
