defmodule MojaUI.Components.ImageCropper do
  @moduledoc """
  A picture that a person cuts to size before it is uploaded.

  The frame stays in the middle, and the picture is moved, zoomed, straightened, turned and
  flipped behind it. Markup and a colocated hook, with no other package.

      <form id="profile" phx-change="validate" phx-submit="save">
        <.image_cropper id="photo" label="Your photo" upload={@uploads.photo} aspect="1:1"
          shape="circle" width={512} />
      </form>

  The browser cuts the picture, and only that part goes up, through the `allow_upload` of your
  LiveView. Consume it as always. The upload takes one file, and its form needs `phx-change`:

      allow_upload(socket, :photo, accept: ~w(.jpg .jpeg .png), max_entries: 1, auto_upload: true)

  ## What goes up

  `format` is `jpeg`, `png` (keeps what is see-through) or `webp`; a browser that cannot write WebP
  sends a JPEG, so accept both. `width` is the greatest width of the result, in pixels. A
  small picture is not blown up. `min_width` and `min_height` say how much of the picture must
  be left, and a picture that is smaller than that is refused.

  With `shape="circle"` the frame is round, and the result is the square around it.

  ## Only the numbers

  To keep the whole picture and cut it on the server, or only when it is shown, leave out `upload`
  and give `src` and a `field` (or `name` and `value`). The value is a short JSON text, which
  `read/1` checks and reads:

      <.image_cropper field={@form[:crop]} label="Cover" src={@photo.url} aspect="16:9" />

      {:ok, crop} = MojaUI.Components.ImageCropper.read(params["crop"])
      #=> %{x: 120, y: 80, width: 1600, height: 900, rotate: 0.0, flip: false,
      #     source_width: 2400, source_height: 1600}

  All of it is in pixels of the picture. Do it in this order: flip it from left to right, turn it by
  `rotate` degrees with the clock (the canvas grows with it), then cut `width` by `height` at `x`
  and `y`. `cropped_image/1` shows a picture cut that way, without making a file.

  With `upload` and a `name` both are sent.

  ## Keyboard

  Pattern: none

  | Key | Action |
  |---|---|
  | `Tab` | Moves to the picture, then to the tools |
  | `ArrowLeft`, `ArrowRight`, `ArrowUp`, `ArrowDown` | Moves the picture behind the frame |
  | `+`, `-` | Brings the picture nearer or farther |
  | `Shift + ArrowLeft`, `Shift + ArrowRight` | Makes the frame narrower or wider, when its size is free |
  | `Shift + ArrowUp`, `Shift + ArrowDown` | Makes the frame lower or higher, when its size is free |
  | `0` | Starts again with the whole picture |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Progress, only: [progress: 1]
  import MojaUI.Components.Slider, only: [slider: 1]

  @moja_ui_name "image_cropper"

  @tools ~w(zoom straighten turn flip reset)

  attr :id, :string, default: nil, doc: "Required unless `field` is given."

  attr :label, :string,
    required: true,
    doc: "What the picture is for, such as \"Your photo\". The name for a screen reader."

  attr :upload, Phoenix.LiveView.UploadConfig,
    default: nil,
    doc:
      "The upload from `allow_upload`, with `max_entries: 1`. Without it only the numbers are sent."

  attr :src, :string,
    default: nil,
    doc: "A picture to begin with. To upload a part of it, it must come from your own site."

  attr :field, Phoenix.HTML.FormField,
    doc: "A form field for the numbers. Gives id, name and value."

  attr :name, :string, default: nil, doc: "The name the numbers are sent under."
  attr :value, :any, default: nil, doc: "The numbers to begin with, as text or as from `read/1`."

  attr :aspect, :string,
    default: "free",
    doc: "How wide to how high: `free`, `original`, or two numbers, such as `16:9`."

  attr :aspects, :list,
    default: [],
    doc: "Shapes to choose from, such as `~w(free 1:1 16:9)`, or maps with `value` and `label`."

  attr :shape, :string, default: "rectangle", values: ~w(rectangle circle)

  attr :width, :integer, default: 2048, doc: "The greatest width of the result, in pixels."
  attr :format, :string, default: "jpeg", values: ~w(jpeg png webp)
  attr :quality, :integer, default: 85, doc: "Of a JPEG or a WebP, from 1 to 100."
  attr :min_width, :integer, default: 1, doc: "How many pixels of the picture must be left."
  attr :min_height, :integer, default: 1
  attr :max_zoom, :integer, default: 8, doc: "How near the picture can come."

  attr :tools, :list,
    default: @tools,
    doc: "Which tools there are: `zoom`, `straighten`, `turn`, `flip` and `reset`."

  attr :guides, :string,
    default: "active",
    values: ~w(active always none),
    doc: "Lines at the thirds: while something moves, always, or never."

  attr :stage_class, :any,
    default: nil,
    doc: "On the ground. `h-96` makes it higher; it is `h-72`."

  attr :hint, :string, default: nil, doc: "Under the button that chooses a picture."
  attr :apply_label, :string, default: nil, doc: "The button that takes the part in the frame."

  attr :on_done, :any,
    default: nil,
    doc: "Event name or `%JS{}` when the part is taken, such as one that closes a dialog."

  attr :target, :any, default: nil, doc: "`phx-target` for `on_done`."
  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil
  attr :rest, :global

  def image_cropper(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    assigns
    |> assign(:field, nil)
    |> assign(:id, assigns.id || field.id)
    |> assign(:name, assigns.name || field.name)
    |> assign(:value, assigns.value || field.value)
    |> image_cropper()
  end

  def image_cropper(assigns) do
    check!(assigns)
    upload = assigns.upload
    entry = upload && List.first(upload.entries)
    errors = if upload, do: errors(upload, entry), else: []

    assigns =
      assigns
      |> assign(:entry, entry)
      |> assign(:errors, errors)
      |> assign(:choices, Enum.map(assigns.aspects, &choice/1))
      |> assign(:numbers, numbers(assigns.value))
      |> assign(:free?, assigns.shape == "rectangle")
      |> assign(:done, assigns.on_done && command(assigns.on_done, assigns.target))
      |> assign(:text, encode(texts()))

    ~H"""
    <div
      id={@id}
      role="group"
      aria-label={@label}
      phx-hook=".ImageCropper"
      phx-mounted={JS.ignore_attributes(["data-state", "data-over", "data-busy"])}
      data-slot="image-cropper"
      data-state={if @src, do: "edit", else: "empty"}
      data-upload={@upload && @upload.name}
      data-aspect={@aspect}
      data-shape={@shape}
      data-width={@width}
      data-format={@format}
      data-quality={@quality}
      data-min={"#{@min_width} #{@min_height}"}
      data-max-zoom={@max_zoom}
      data-guides={@guides}
      data-disabled={@disabled}
      data-on-done={@done}
      data-text={@text}
      class={cn(["group/crop flex w-full min-w-0 flex-col gap-3", @disabled && "opacity-50", @class])}
      {@rest}
    >
      <%!-- A picture for whatever rewrites addresses, such as a proxy; the hook shows its own. --%>
      <img :if={@src} data-source src={@src} alt="" hidden />
      <.live_file_input
        :if={@upload}
        upload={@upload}
        class="hidden"
        tabindex="-1"
        disabled={@disabled}
      />
      <input
        :if={@upload}
        id={"#{@id}-file"}
        type="file"
        accept="image/*"
        disabled={@disabled}
        aria-label={@label}
        aria-describedby={"#{@id}-hint"}
        data-file
        phx-update="ignore"
        class="peer sr-only"
      />
      <div
        :if={@upload}
        class={[
          "flex-col items-center gap-2 rounded-xl border border-dashed border-muted-foreground px-4 py-8 text-center",
          "hidden transition-colors group-data-[state=empty]/crop:flex group-data-over/crop:border-ring group-data-over/crop:bg-accent",
          "peer-focus-visible:outline-2 peer-focus-visible:outline-offset-2 peer-focus-visible:outline-ring"
        ]}
      >
        <.icon name="image" class="size-6 text-muted-foreground" />
        <label
          for={"#{@id}-file"}
          class="inline-flex h-9 cursor-pointer items-center rounded-md border bg-background px-4 text-sm font-medium shadow-xs hover:bg-accent hover:text-accent-foreground max-sm:h-10"
        >
          {dgettext("moja_ui", "Choose a picture")}
        </label>
        <p id={"#{@id}-hint"} class="text-xs text-muted-foreground">
          {@hint || dgettext("moja_ui", "or drop it here, or paste it")}
        </p>
      </div>

      <div
        id={"#{@id}-editor"}
        phx-update="ignore"
        class="hidden flex-col gap-3 group-data-[state=edit]/crop:flex"
      >
        <div
          id={"#{@id}-stage"}
          data-stage
          role="group"
          tabindex={if @disabled, do: "-1", else: "0"}
          aria-roledescription={dgettext("moja_ui", "picture in a frame")}
          aria-label={@label}
          aria-describedby={"#{@id}-help"}
          class={
            cn([
              "relative isolate h-72 w-full touch-none overflow-hidden rounded-lg bg-muted select-none",
              "outline-none focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ring",
              "not-group-data-disabled/crop:cursor-grab active:cursor-grabbing",
              @stage_class
            ])
          }
        >
          <img
            data-picture
            alt=""
            draggable="false"
            class="pointer-events-none absolute top-0 left-0 max-w-none origin-center opacity-0"
          />
          <div
            data-frame
            class={[
              "pointer-events-none absolute top-0 left-0 shadow-[0_0_0_200vmax] shadow-black/50 ring-2 ring-white",
              @shape == "circle" && "rounded-full"
            ]}
          >
            <div
              :if={@guides != "none"}
              aria-hidden="true"
              data-lines
              class={[
                "absolute inset-0 grid grid-cols-3 grid-rows-3 overflow-hidden transition-opacity duration-(--motion-base)",
                @shape == "circle" && "rounded-full",
                @guides == "active" && "opacity-0 group-data-busy/crop:opacity-100"
              ]}
            >
              <span
                :for={n <- 0..8}
                class={[
                  "border-white/60",
                  rem(n, 3) < 2 && "border-r",
                  n < 6 && "border-b"
                ]}
              ></span>
            </div>
            <span
              :for={edge <- ~w(n e s w ne se sw nw)}
              :if={@free?}
              aria-hidden="true"
              data-handle={edge}
              class={[
                "pointer-events-auto absolute flex items-center justify-center",
                handle(edge)
              ]}
            >
              <span class={["bg-white shadow-sm", knob(edge)]}></span>
            </span>
          </div>
        </div>
        <p id={"#{@id}-help"} class="sr-only">
          {dgettext(
            "moja_ui",
            "The arrow keys move the picture. Plus and minus change how near it is."
          )}
          {if @free?,
            do: dgettext("moja_ui", "Shift and the arrow keys change the size of the frame.")}
        </p>

        <div
          :if={@choices != []}
          role="group"
          aria-label={dgettext("moja_ui", "Shape of the frame")}
          class="flex flex-wrap gap-1"
        >
          <button
            :for={choice <- @choices}
            type="button"
            data-choose={choice.value}
            aria-pressed={to_string(choice.value == @aspect)}
            disabled={@disabled}
            class="h-8 rounded-md px-2.5 text-xs font-medium text-muted-foreground hover:bg-accent hover:text-accent-foreground focus-visible:outline-2 focus-visible:outline-offset-1 focus-visible:outline-ring aria-pressed:bg-secondary aria-pressed:text-secondary-foreground pointer-coarse:h-10"
          >
            {choice.label}
          </button>
        </div>

        <div :if={@tools != []} class="flex flex-wrap items-center gap-x-5 gap-y-2">
          <div :if={"zoom" in @tools} class="flex min-w-44 flex-1 items-center gap-2.5">
            <.icon name="image" class="size-3.5 text-muted-foreground" />
            <.slider
              id={"#{@id}-zoom"}
              data-range="zoom"
              value={0}
              min={0}
              max={100}
              disabled={@disabled}
              aria-label={dgettext("moja_ui", "Zoom")}
            />
            <.icon name="image" class="size-5 text-muted-foreground" />
          </div>
          <div :if={"straighten" in @tools} class="flex min-w-44 flex-1 items-center gap-2.5">
            <span class="text-xs text-muted-foreground" aria-hidden="true">
              {dgettext("moja_ui", "Straighten")}
            </span>
            <.slider
              id={"#{@id}-straighten"}
              data-range="straighten"
              value={0}
              min={-45}
              max={45}
              step={0.5}
              disabled={@disabled}
              aria-label={dgettext("moja_ui", "Straighten")}
            />
            <span
              data-degrees
              aria-hidden="true"
              class="w-10 text-end text-xs text-muted-foreground tabular-nums"
            >0°</span>
          </div>
          <div :if={Enum.any?(~w(turn flip reset), &(&1 in @tools))} class="flex gap-1">
            <.tool
              :if={"turn" in @tools}
              id={@id}
              tool="turn"
              icon="rotate-ccw-square"
              disabled={@disabled}
              label={dgettext("moja_ui", "Turn left")}
            />
            <.tool
              :if={"flip" in @tools}
              id={@id}
              tool="flip"
              icon="flip-horizontal-2"
              disabled={@disabled}
              label={dgettext("moja_ui", "Flip")}
            />
            <.tool
              :if={"reset" in @tools}
              id={@id}
              tool="reset"
              icon="undo-2"
              disabled={@disabled}
              label={dgettext("moja_ui", "Start again")}
            />
          </div>
        </div>

        <div class="flex flex-wrap items-center gap-2">
          <p data-pixels class="text-xs text-muted-foreground tabular-nums"></p>
          <div :if={@upload} class="ms-auto flex gap-2">
            <.button
              id={"#{@id}-cancel"}
              variant="ghost"
              size="sm"
              data-do="cancel"
              disabled={@disabled}
            >
              {dgettext("moja_ui", "Cancel")}
            </.button>
            <.button id={"#{@id}-apply"} size="sm" data-do="apply" disabled={@disabled}>
              {@apply_label || dgettext("moja_ui", "Use this part")}
            </.button>
          </div>
        </div>
      </div>

      <div
        :if={@upload}
        class="hidden flex-wrap items-center gap-4 group-data-[state=done]/crop:flex"
      >
        <div id={"#{@id}-result"} phx-update="ignore" class="shrink-0">
          <img
            data-result
            alt={dgettext("moja_ui", "The part you chose")}
            class={[
              "max-h-32 max-w-48 border object-contain",
              if(@shape == "circle", do: "rounded-full", else: "rounded-md")
            ]}
          />
        </div>
        <div class="flex min-w-40 flex-1 flex-col items-start gap-2">
          <.progress
            :if={@entry && @errors == [] && @entry.progress < 100 && @entry.progress > 0}
            value={@entry.progress}
            aria-label={dgettext("moja_ui", "Upload")}
          />
          <div class="flex flex-wrap gap-2">
            <.button
              id={"#{@id}-again"}
              variant="outline"
              size="sm"
              data-do="again"
              disabled={@disabled}
            >
              <.icon name="crop" />{dgettext("moja_ui", "Edit")}
            </.button>
            <.button
              id={"#{@id}-other"}
              variant="ghost"
              size="sm"
              data-do="other"
              disabled={@disabled}
            >
              {dgettext("moja_ui", "Another picture")}
            </.button>
          </div>
        </div>
      </div>

      <div :if={@errors != []} role="alert" class="text-sm text-destructive">
        <p :for={error <- @errors}>{error}</p>
      </div>
      <p
        id={"#{@id}-problem"}
        role="alert"
        phx-update="ignore"
        class="text-sm text-destructive empty:hidden"
        phx-no-format
      ></p>
      <div :if={@name} id={"#{@id}-numbers"} phx-update="ignore">
        <input
          type="text"
          name={@name}
          value={@numbers}
          data-value
          autocomplete="off"
          tabindex="-1"
          hidden
        />
      </div>
      <p id={"#{@id}-status"} role="status" phx-update="ignore" class="sr-only"></p>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".ImageCropper">
      // The picture lies turned and flipped around the point 0,0, in its own pixels, and the frame
      // is a box in that same space: its middle `x` and `y`, its `w` and `h`. The view is what is
      // in the middle of the stage and how large. Everything that is done changes the frame, and
      // the view follows it.
      const RAD = Math.PI / 180;
      const PAD = 24;
      const spin = (x, y, turn) => {
        const cos = Math.cos(turn * RAD), sin = Math.sin(turn * RAD);
        return [x * cos - y * sin, x * sin + y * cos];
      };
      const clamp = (n, a, b) => Math.max(a, Math.min(n, b));
      const still = () => matchMedia("(prefers-reduced-motion: reduce)").matches;

      export default {
        mounted() {
          const part = (name) => this.el.querySelector(`[data-${name}]`);
          this.stage = part("stage");
          this.img = part("picture");
          this.frame = part("frame");
          this.listening = new AbortController();
          const { signal } = this.listening;
          const on = (el, type, fn, options) => el?.addEventListener(type, fn.bind(this), { signal, ...options });

          on(part("file"), "change", (e) => {
            // Only the part goes up: LiveView and the form hear nothing of the whole picture.
            e.stopPropagation();
            const file = e.target.files[0];
            e.target.value = "";
            if (file) this.take(file);
          });
          on(part("file"), "input", (e) => e.stopPropagation());
          on(this.el, "dragover", (e) => {
            if (!this.takes(e.dataTransfer)) return;
            e.preventDefault();
            this.el.toggleAttribute("data-over", true);
          });
          on(this.el, "dragleave", (e) => this.el.contains(e.relatedTarget) || this.el.removeAttribute("data-over"));
          on(this.el, "drop", (e) => {
            this.el.removeAttribute("data-over");
            if (!this.takes(e.dataTransfer)) return;
            e.preventDefault();
            if (e.dataTransfer.files[0]) this.take(e.dataTransfer.files[0]);
          });
          on(document, "paste", (e) => {
            const at = document.activeElement;
            if (!this.takes(e.clipboardData) || !(this.el.contains(at) || at === document.body) || !this.el.checkVisibility()) return;
            const file = [...e.clipboardData.files].find((f) => f.type.startsWith("image/"));
            if (!file) return;
            e.preventDefault();
            this.take(file);
          });

          this.fingers = new Map();
          on(this.stage, "pointerdown", this.press);
          on(this.stage, "pointermove", this.follow);
          for (const type of ["pointerup", "pointercancel", "lostpointercapture"]) on(this.stage, type, this.release);
          on(this.stage, "wheel", this.wheel, { passive: false });
          on(this.stage, "keydown", this.key);
          on(this.el, "click", this.click);
          on(this.el, "input", (e) => {
            if (!e.target.matches("[data-range]")) return;
            // The tools are not fields of the form.
            e.stopPropagation();
            this.slide(e.target);
          });
          on(this.el, "change", (e) => e.target.matches("[data-range]") && e.stopPropagation());
          on(this.img, "load", this.loaded);
          on(this.img, "error", () => this.img.src && this.fail("broken"));
          this.sizes = new ResizeObserver(() => this.shape && this.show(true));
          this.sizes.observe(this.stage);

          this.aspect = this.given = this.el.dataset.aspect;
          this.src = this.source();
          if (this.src) this.open(this.src);
        },

        updated() {
          const { aspect } = this.el.dataset;
          const src = this.source();
          if (src !== this.src) {
            this.src = src;
            if (src) this.open(src);
          }
          if (aspect !== this.given) this.choose(aspect);
          this.given = aspect;
        },

        destroyed() {
          this.listening.abort();
          this.sizes.disconnect();
          cancelAnimationFrame(this.raf);
          clearTimeout(this.wait);
          for (const url of [this.url, this.result]) if (url) URL.revokeObjectURL(url);
        },

        source() {
          return this.el.querySelector("[data-source]")?.getAttribute("src");
        },

        text(name, values = {}) {
          const text = JSON.parse(this.el.dataset.text)[name];
          return Object.entries(values).reduce((all, [key, value]) => all.replace(`{${key}}`, value), text);
        },

        say(words) {
          document.getElementById(`${this.el.id}-status`).textContent = words;
        },

        problem(words) {
          document.getElementById(`${this.el.id}-problem`).textContent = words;
        },

        state(name) {
          if (this.el.dataset.state !== name) this.el.dataset.state = name;
        },

        locked() {
          return this.el.dataset.disabled !== undefined;
        },

        // -- The picture ---------------------------------------------------------

        takes(data) {
          return this.el.dataset.upload && !this.locked() && [...(data?.types ?? [])].includes("Files");
        },

        take(file) {
          this.before = this.el.dataset.state;
          if (this.before === "edit") this.before = this.result ? "done" : "empty";
          if (!file.type.startsWith("image/")) return this.fail("broken");
          this.next = file;
          this.open(URL.createObjectURL(file));
        },

        open(url) {
          this.problem("");
          this.loading = url;
          this.img.style.opacity = 0;
          this.img.src = url;
        },

        loaded() {
          // An SVG without a size has none here.
          const W = this.img.naturalWidth || 1000, H = this.img.naturalHeight || 1000;
          const [least, lowest] = this.el.dataset.min.split(" ").map(Number);
          if (W < least || H < lowest) return this.fail("small", { width: least, height: lowest });
          if (this.next) {
            if (this.url && this.url !== this.loading) URL.revokeObjectURL(this.url);
            this.url = this.loading;
            this.file = this.next;
            this.next = null;
          }
          this.size = { W, H };
          Object.assign(this.img.style, { width: `${W}px`, height: `${H}px`, opacity: 1 });
          this.state("edit");
          this.start();
          const value = this.el.querySelector("[data-value]");
          if (value?.value && !this.file) this.restore(value.value);
          this.show(true);
          // Nobody did anything yet, so the form hears nothing.
          this.done(!this.file);
          if (this.file) this.stage.focus({ preventScroll: true });
        },

        fail(name, values) {
          const bad = this.loading;
          this.loading = null;
          if (this.next && bad?.startsWith("blob:")) URL.revokeObjectURL(bad);
          this.next = null;
          this.problem(this.text(name, values));
          // The one before is still there.
          if (this.url && bad !== this.url) this.img.src = this.url;
          else this.state(this.before ?? "empty");
        },

        // -- The frame -------------------------------------------------------------

        turned() {
          return this.shape.quarter * 90 + this.shape.lean;
        },

        ratio() {
          const { W, H } = this.size;
          if (this.aspect === "free") return null;
          const side = this.shape && this.shape.quarter % 2 ? H / W : W / H;
          if (this.aspect === "original") return side;
          const [a, b] = this.aspect.split(":").map(Number);
          return a / b;
        },

        // The whole picture, or the largest part of the right shape in its middle.
        start() {
          this.shape = { x: 0, y: 0, w: 1, h: 1, quarter: 0, lean: 0, flip: false };
          this.largest();
        },

        largest() {
          const { W, H } = this.size;
          const wide = this.shape.quarter % 2 ? [H, W] : [W, H];
          const ratio = this.ratio();
          let [w, h] = wide;
          if (ratio) [w, h] = w / h > ratio ? [h * ratio, h] : [w, w / ratio];
          Object.assign(this.shape, { w, h });
          this.fit(w, h);
        },

        // How far the frame reaches along the sides of the picture itself.
        reach({ w, h }) {
          const cos = Math.abs(Math.cos(this.turned() * RAD)), sin = Math.abs(Math.sin(this.turned() * RAD));
          return [(cos * w + sin * h) / 2, (sin * w + cos * h) / 2];
        },

        inside(box) {
          const [x, y] = spin(box.x, box.y, -this.turned());
          const [a, b] = this.reach(box);
          return Math.abs(x) + a <= this.size.W / 2 + 0.01 && Math.abs(y) + b <= this.size.H / 2 + 0.01;
        },

        // As large as asked, or as there is room for, and then all of it on the picture.
        fit(w, h) {
          const { W, H } = this.size;
          const [a, b] = this.reach({ w, h });
          const k = Math.min(1, W / 2 / a, H / 2 / b);
          Object.assign(this.shape, { w: w * k, h: h * k });
          this.settle();
        },

        settle() {
          const { W, H } = this.size;
          const [a, b] = this.reach(this.shape);
          const [x, y] = spin(this.shape.x, this.shape.y, -this.turned());
          const [u, v] = [Math.max(0, W / 2 - a), Math.max(0, H / 2 - b)];
          [this.shape.x, this.shape.y] = spin(clamp(x, -u, u), clamp(y, -v, v), this.turned());
        },

        // The frame of this shape without any zoom, and the smallest there may be.
        room() {
          const { W, H } = this.size;
          const { w, h } = this.shape;
          const [a, b] = this.reach(this.shape);
          const most = Math.min(W / 2 / a, H / 2 / b);
          const [least, lowest] = this.el.dataset.min.split(" ").map(Number);
          const deep = Math.min(Number(this.el.dataset.maxZoom), (w * most) / least, (h * most) / lowest);
          return { most, deep: Math.max(1, deep) };
        },

        zoom() {
          return this.room().most;
        },

        // Nearer or farther, with the point under the pointer in its place.
        zoomTo(zoom, at) {
          const { most, deep } = this.room();
          const k = most / clamp(zoom, 1, deep);
          const s = this.shape;
          const [px, py] = at ?? [s.x, s.y];
          Object.assign(s, { x: px + (s.x - px) * k, y: py + (s.y - py) * k, w: s.w * k, h: s.h * k });
          this.settle();
          this.asked = { w: s.w, h: s.h };
        },

        lean(degrees) {
          const s = this.shape;
          this.asked ??= { w: s.w, h: s.h };
          [s.x, s.y] = spin(s.x, s.y, degrees - s.lean);
          s.lean = degrees;
          this.fit(this.asked.w, this.asked.h);
        },

        turn() {
          const s = this.shape;
          const { w, h } = s;
          s.quarter = (s.quarter + 3) % 4;
          [s.x, s.y] = spin(s.x, s.y, -90);
          const ratio = this.ratio();
          if (ratio === null || this.aspect === "original") this.fit(h, w);
          else this.fit(w, h);
          this.asked = null;
        },

        flip() {
          const s = this.shape;
          Object.assign(s, { x: -s.x, lean: -s.lean || 0, quarter: (4 - s.quarter) % 4, flip: !s.flip });
        },

        choose(aspect) {
          this.aspect = aspect;
          for (const button of this.el.querySelectorAll("[data-choose]"))
            button.setAttribute("aria-pressed", String(button.dataset.choose === aspect));
          if (!this.shape) return;
          const ratio = this.ratio();
          if (ratio) {
            // As much as before, in the new shape.
            const area = Math.sqrt(this.shape.w * this.shape.h);
            const root = Math.sqrt(ratio);
            const zoom = this.zoom();
            this.fit(area * root, area / root);
            this.zoomTo(zoom);
          }
          this.asked = null;
          this.show();
          this.done();
        },

        // -- The view --------------------------------------------------------------

        // Where the view belongs for this frame: all of it, in the middle.
        goal() {
          const s = this.shape;
          const { clientWidth: a, clientHeight: b } = this.stage;
          const scale = Math.min(Math.max(a - PAD * 2, 10) / s.w, Math.max(b - PAD * 2, 10) / s.h);
          return { x: s.x, y: s.y, scale, w: s.w, h: s.h, fx: s.x, fy: s.y, turn: this.turned() };
        },

        show(now) {
          cancelAnimationFrame(this.raf);
          const to = this.goal();
          this.labels();
          if (now || !this.view || still()) {
            this.view = to;
            return this.draw();
          }
          const from = { ...this.view };
          // The short way round.
          from.turn += Math.round((to.turn - from.turn) / 360) * 360;
          const began = performance.now();
          const step = (time) => {
            const t = clamp((time - began) / 260, 0, 1), k = 1 - (1 - t) ** 3;
            for (const key in to) this.view[key] = from[key] + (to[key] - from[key]) * k;
            this.draw();
            if (t < 1) this.raf = requestAnimationFrame(step);
          };
          this.raf = requestAnimationFrame(step);
        },

        draw() {
          const v = this.view, { W, H } = this.size;
          const a = this.stage.clientWidth / 2, b = this.stage.clientHeight / 2;
          this.img.style.transform =
            `translate(${a - v.x * v.scale - W / 2}px, ${b - v.y * v.scale - H / 2}px) ` +
            `rotate(${v.turn}deg) scale(${this.shape.flip ? -v.scale : v.scale}, ${v.scale})`;
          Object.assign(this.frame.style, {
            width: `${v.w * v.scale}px`,
            height: `${v.h * v.scale}px`,
            transform: `translate(${a + (v.fx - v.x - v.w / 2) * v.scale}px, ${b + (v.fy - v.y - v.h / 2) * v.scale}px)`,
          });
        },

        labels() {
          const zoom = this.el.querySelector("[data-range=zoom]");
          const { most, deep } = this.room();
          if (zoom) this.mark(zoom, deep > 1 ? (Math.log(Math.max(1, most)) / Math.log(deep)) * 100 : 0, `${Math.round(most * 100)}%`);
          const lean = this.el.querySelector("[data-range=straighten]");
          if (lean) this.mark(lean, this.shape.lean, `${this.shape.lean}°`);
          const degrees = this.el.querySelector("[data-degrees]");
          if (degrees) degrees.textContent = `${this.shape.lean}°`;
          const { width, height } = this.numbers();
          this.el.querySelector("[data-pixels]").textContent = `${width} × ${height} px`;
        },

        mark(input, value, text) {
          if (document.activeElement !== input || !this.sliding) input.value = value;
          input.style.setProperty("--moja-slider-fraction", (input.value - input.min) / (input.max - input.min));
          input.setAttribute("aria-valuetext", text);
        },

        // -- Pointer and keys ------------------------------------------------------

        // The point of the picture at a place on the stage.
        point(e) {
          const box = this.stage.getBoundingClientRect();
          const v = this.view;
          return [
            v.x + (e.clientX - box.left - box.width / 2) / v.scale,
            v.y + (e.clientY - box.top - box.height / 2) / v.scale,
          ];
        },

        busy(on) {
          this.el.toggleAttribute("data-busy", on);
        },

        press(e) {
          if (this.locked() || !this.shape || e.button || this.fingers.size > 1) return;
          this.show(true);
          this.stage.setPointerCapture(e.pointerId);
          this.fingers.set(e.pointerId, { clientX: e.clientX, clientY: e.clientY });
          this.edge = this.fingers.size === 1 ? e.target.closest("[data-handle]")?.dataset.handle : null;
          this.from = { ...this.shape };
          this.held = this.point(e);
          this.busy(true);
        },

        follow(e) {
          const before = this.fingers.get(e.pointerId);
          if (!before) return;
          const now = { clientX: e.clientX, clientY: e.clientY };
          if (this.fingers.size === 2) {
            const other = [...this.fingers].find(([id]) => id !== e.pointerId)[1];
            const mid = (a) => ({ clientX: (a.clientX + other.clientX) / 2, clientY: (a.clientY + other.clientY) / 2 });
            const far = (a) => Math.hypot(a.clientX - other.clientX, a.clientY - other.clientY) || 1;
            this.move(this.point(mid(before)), this.point(mid(now)));
            this.show(true);
            this.zoomTo((this.zoom() * far(now)) / far(before), this.point(mid(now)));
            this.show(true);
          } else if (this.edge) this.stretch(this.point(e));
          else {
            this.move(this.point(before), this.point(now));
            this.show(true);
          }
          this.fingers.set(e.pointerId, now);
        },

        release(e) {
          if (!this.fingers.delete(e.pointerId) || this.fingers.size) return;
          const edge = this.edge;
          this.edge = null;
          this.busy(false);
          if (edge) this.asked = null;
          this.show(!edge);
          this.done();
        },

        move([ax, ay], [bx, by]) {
          this.shape.x -= bx - ax;
          this.shape.y -= by - ay;
          this.settle();
        },

        // A side or a corner of the frame goes to the pointer; the other side stays.
        stretch([px, py]) {
          const f = this.from, edge = this.edge, s = this.shape;
          const dx = px - this.held[0], dy = py - this.held[1];
          const [least, lowest] = this.smallest();
          const sx = edge.includes("e") ? 1 : edge.includes("w") ? -1 : 0;
          const sy = edge.includes("s") ? 1 : edge.includes("n") ? -1 : 0;
          const ratio = this.ratio();
          const box = (w, h) => ({ w, h, x: f.x + (sx * (w - f.w)) / 2, y: f.y + (sy * (h - f.h)) / 2 });
          let to;
          if (ratio) {
            const w = Math.max(least, lowest * ratio, sx ? f.w + sx * dx : f.w + sy * dy * ratio);
            to = this.toward(f, box(w, w / ratio));
          } else {
            to = this.toward(f, box(Math.max(least, f.w + sx * dx), f.h));
            to = this.toward(to, { ...to, ...(({ h, y }) => ({ h, y }))(box(f.w, Math.max(lowest, f.h + sy * dy))) });
          }
          Object.assign(s, { x: to.x, y: to.y, w: to.w, h: to.h });
          Object.assign(this.view, { w: s.w, h: s.h, fx: s.x, fy: s.y });
          this.labels();
          this.draw();
        },

        smallest() {
          const [least, lowest] = this.el.dataset.min.split(" ").map(Number);
          // Not so small that it cannot be taken hold of.
          return [Math.max(least, 32 / this.view.scale), Math.max(lowest, 32 / this.view.scale)];
        },

        // From one frame as far towards another as the picture goes.
        toward(from, to) {
          if (this.inside(to)) return to;
          let [a, b] = [0, 1];
          const at = (t) => Object.fromEntries(["x", "y", "w", "h"].map((k) => [k, from[k] + (to[k] - from[k]) * t]));
          for (let i = 0; i < 14; i++) this.inside(at((a + b) / 2)) ? (a = (a + b) / 2) : (b = (a + b) / 2);
          return at(a);
        },

        // The wheel belongs to the page, until the picture has the focus or the wheel is a pinch.
        wheel(e) {
          if (this.locked() || !this.shape || !(e.ctrlKey || e.metaKey || document.activeElement === this.stage)) return;
          e.preventDefault();
          this.show(true);
          const speed = e.ctrlKey ? 0.01 : 0.002;
          this.zoomTo(this.zoom() * Math.exp(-e.deltaY * (e.deltaMode ? 20 : 1) * speed), this.point(e));
          this.show(true);
          this.later();
        },

        later() {
          this.write();
          clearTimeout(this.wait);
          this.wait = setTimeout(() => this.done(), 200);
        },

        key(e) {
          if (this.locked() || !this.shape || e.ctrlKey || e.metaKey || e.altKey) return;
          const side = { ArrowLeft: -1, ArrowRight: 1 }[e.key] ?? 0;
          const down = { ArrowUp: -1, ArrowDown: 1 }[e.key] ?? 0;
          const s = this.shape;
          if (e.shiftKey && (side || down)) {
            if (!this.el.querySelector("[data-handle]")) return;
            const k = 1 + (side || down) * 0.05;
            const [least, lowest] = this.smallest();
            const w = Math.max(least, side ? s.w * k : s.w), h = Math.max(lowest, down ? s.h * k : s.h);
            const ratio = this.ratio();
            const wide = side ? w : h * ratio;
            Object.assign(s, this.toward(s, ratio ? { ...s, w: wide, h: wide / ratio } : { ...s, w, h }));
            this.asked = null;
          } else if (side || down) {
            // The picture goes the way of the arrow.
            const step = 16 / this.view.scale;
            this.move([0, 0], [side * step, down * step]);
          } else if (e.key === "+" || e.key === "=") this.zoomTo(this.zoom() * 1.1);
          else if (e.key === "-" || e.key === "_") this.zoomTo(this.zoom() / 1.1);
          else if (e.key === "0") this.start();
          else return;
          e.preventDefault();
          this.show();
          this.later();
          const { width, height } = this.numbers();
          this.say(this.text("now", { width, height, zoom: Math.round(this.zoom() * 100) }));
        },

        slide(input) {
          // Before the picture is there, there is nothing to change.
          if (!this.shape) return this.mark(input, 0, "");
          this.sliding = true;
          if (input.dataset.range === "zoom") this.zoomTo(this.room().deep ** (input.value / 100));
          else {
            // It holds on to straight.
            const degrees = Math.abs(input.value) < 1 ? 0 : Number(input.value);
            this.lean(degrees);
          }
          this.busy(true);
          this.show(true);
          this.sliding = false;
          clearTimeout(this.calm);
          this.calm = setTimeout(() => this.busy(false), 600);
          this.later();
        },

        click(e) {
          if (this.locked()) return;
          const button = e.target.closest("[data-tool], [data-choose], [data-do]");
          if (!button) return;
          const { tool, choose, do: act } = button.dataset;
          if (choose) return this.choose(choose);
          if (act === "apply") return this.apply();
          if (act === "cancel") return this.cancel();
          if (act === "again") {
            this.state("edit");
            this.show(true);
            return this.stage.focus();
          }
          if (act === "other") return this.el.querySelector("[data-file]").click();
          if (!this.shape) return;
          if (tool === "turn") this.turn();
          if (tool === "flip") this.flip();
          if (tool === "reset") this.start(), (this.asked = null);
          this.show(tool === "flip");
          this.done();
          this.say(this.text(tool));
        },

        // -- What comes of it --------------------------------------------------------

        // Flipped, then turned, then cut: in pixels of the picture.
        numbers() {
          const { x, y, w, h, flip } = this.shape, { W, H } = this.size;
          const turn = this.turned();
          const cos = Math.abs(Math.cos(turn * RAD)), sin = Math.abs(Math.sin(turn * RAD));
          const wide = cos * W + sin * H, high = sin * W + cos * H;
          const width = Math.max(1, Math.round(w)), height = Math.max(1, Math.round(h));
          // Two halves that both round up would be a pixel past the picture.
          const place = (at, long, all) => Math.max(0, Math.min(Math.round(at), Math.round(all) - long));
          return {
            x: place(x - w / 2 + wide / 2, width, wide), y: place(y - h / 2 + high / 2, height, high),
            width, height, rotate: Math.round((((turn % 360) + 360) % 360) * 10) / 10, flip, source_width: W, source_height: H,
          };
        },

        restore(text) {
          let v;
          try { v = JSON.parse(text); } catch { return; }
          const { W, H } = this.size;
          // The same picture in another size.
          const k = W / (v.source_width || W);
          const quarter = Math.round(v.rotate / 90) % 4;
          let lean = v.rotate - Math.round(v.rotate / 90) * 90;
          Object.assign(this.shape, { quarter, lean, flip: !!v.flip });
          const cos = Math.abs(Math.cos(v.rotate * RAD)), sin = Math.abs(Math.sin(v.rotate * RAD));
          const w = v.width * k, h = v.height * k;
          this.shape.x = v.x * k + w / 2 - (cos * W + sin * H) / 2;
          this.shape.y = v.y * k + h / 2 - (sin * W + cos * H) / 2;
          this.fit(w, h);
        },

        // The numbers are in the form at once, for a submit that comes right after. It hears of them
        // when something came to an end.
        write() {
          const input = this.el.querySelector("[data-value]");
          if (input) input.value = JSON.stringify(this.numbers());
          return input;
        },

        done(quiet) {
          clearTimeout(this.wait);
          const input = this.write();
          if (!input || input.value === this.told) return;
          this.told = input.value;
          if (!quiet) input.dispatchEvent(new Event("input", { bubbles: true }));
        },

        async apply() {
          if (this.working || !this.shape) return;
          this.working = true;
          try {
            const blob = await this.cut();
            const type = blob.type.split("/")[1];
            const name = (this.file?.name ?? this.src?.split(/[?#]/)[0].split("/").pop() ?? "").replace(/\.[^.]*$/, "") || "picture";
            const file = new File([blob], `${name}.${type === "jpeg" ? "jpg" : type}`, { type: blob.type });
            if (this.result) URL.revokeObjectURL(this.result);
            this.result = URL.createObjectURL(blob);
            this.el.querySelector("[data-result]").src = this.result;
            this.problem("");
            const form = this.el.closest("form");
            if (!form?.hasAttribute(this.liveSocket.binding("change")))
              console.error(`mojaui image_cropper #${this.el.id}: its form needs a phx-change.`);
            this.uploadTo(this.el, this.el.dataset.upload, [file]);
            this.state("done");
            this.say(this.text("done"));
            this.el.querySelector("[data-do=again]").focus({ preventScroll: true });
            if (this.el.dataset.onDone) this.liveSocket.execJS(this.el, this.el.dataset.onDone);
          } catch (error) {
            // A picture of another site can be shown, but not read.
            console.error(error);
            this.problem(this.text("closed"));
          } finally {
            this.working = false;
          }
        },

        async cut() {
          const { x, y, w, h, flip } = this.shape, { W, H } = this.size;
          const { width, quality, format } = this.el.dataset;
          const k = Math.min(1, width / w);
          const canvas = document.createElement("canvas");
          canvas.width = Math.max(1, Math.round(w * k));
          canvas.height = Math.max(1, Math.round(h * k));
          const context = canvas.getContext("2d");
          const to = (type) => new Promise((resolve, reject) =>
            canvas.toBlob((blob) => (blob ? resolve(blob) : reject(new Error("no picture"))), type, quality / 100));
          const paint = (ground) => {
            context.resetTransform();
            context.clearRect(0, 0, canvas.width, canvas.height);
            if (ground) {
              context.fillStyle = "white";
              context.fillRect(0, 0, canvas.width, canvas.height);
            }
            context.imageSmoothingQuality = "high";
            context.translate(canvas.width / 2, canvas.height / 2);
            context.scale(canvas.width / w, canvas.height / h);
            context.translate(-x, -y);
            context.rotate(this.turned() * RAD);
            if (flip) context.scale(-1, 1);
            context.drawImage(this.img, -W / 2, -H / 2, W, H);
          };
          // A JPEG has nothing see-through: white, and not black.
          paint(format === "jpeg");
          const blob = await to(`image/${format}`);
          if (blob.type === `image/${format}`) return blob;
          paint(true);
          return to("image/jpeg");
        },

        cancel() {
          if (this.result) this.state("done");
          else if (this.src) {
            if (this.file) {
              this.file = null;
              return this.open(this.src);
            }
            this.start();
            return this.show();
          } else this.state("empty");
          (this.el.querySelector(this.result ? "[data-do=again]" : "[data-file]"))?.focus({ preventScroll: true });
        },
      };
    </script>
    """
  end

  attr :id, :string, required: true
  attr :tool, :string, required: true
  attr :icon, :string, required: true
  attr :disabled, :boolean, required: true
  attr :label, :string, required: true

  defp tool(assigns) do
    ~H"""
    <.button
      id={"#{@id}-#{@tool}"}
      variant="ghost"
      size="icon-sm"
      label={@label}
      title={@label}
      data-tool={@tool}
      disabled={@disabled}
    >
      <.icon name={@icon} />
    </.button>
    """
  end

  # A side is wide enough for a finger, and lies on the line of the frame.
  defp handle("n"), do: "inset-x-4 -top-3 h-6 cursor-ns-resize"
  defp handle("s"), do: "inset-x-4 -bottom-3 h-6 cursor-ns-resize"
  defp handle("e"), do: "inset-y-4 -right-3 w-6 cursor-ew-resize"
  defp handle("w"), do: "inset-y-4 -left-3 w-6 cursor-ew-resize"
  defp handle("ne"), do: "-top-3 -right-3 size-7 cursor-nesw-resize"
  defp handle("se"), do: "-right-3 -bottom-3 size-7 cursor-nwse-resize"
  defp handle("sw"), do: "-bottom-3 -left-3 size-7 cursor-nesw-resize"
  defp handle("nw"), do: "-top-3 -left-3 size-7 cursor-nwse-resize"

  defp knob(edge) when edge in ~w(n s), do: "h-1 w-6 rounded-full"
  defp knob(edge) when edge in ~w(e w), do: "h-6 w-1 rounded-full"
  defp knob(_corner), do: "size-3 rounded-full"

  # -- Shown again -------------------------------------------------------------------

  @doc """
  Shows the part of a picture that the numbers of an `image_cropper` name, without making a file.

      <.cropped_image src={@photo.url} crop={@photo.crop} alt="The harbour" class="w-64 rounded-lg" />

  It is as wide as its place and keeps its shape. Without numbers it shows all of the picture. The
  browser still loads the whole picture, so for a page with many of them, make files.
  """
  attr :src, :string, required: true
  attr :crop, :any, required: true, doc: "The value of the field, or the map from `read/1`."
  attr :alt, :string, required: true, doc: "Empty for a picture that says nothing new."
  attr :class, :any, default: nil
  attr :rest, :global

  def cropped_image(assigns) do
    crop =
      case read(assigns.crop) do
        {:ok, crop} -> crop
        :error -> nil
      end

    assigns = assign(assigns, crop: crop, canvas: crop && canvas(crop))

    ~H"""
    <img
      :if={!@crop}
      src={@src}
      alt={@alt}
      data-slot="cropped-image"
      class={cn(["block w-full", @class])}
      {@rest}
    />
    <svg
      :if={@crop}
      role={@alt != "" && "img"}
      aria-label={@alt != "" && @alt}
      aria-hidden={@alt == "" && "true"}
      data-slot="cropped-image"
      viewBox={"#{@crop.x} #{@crop.y} #{@crop.width} #{@crop.height}"}
      class={cn(["block w-full overflow-hidden", @class])}
      {@rest}
    >
      <image
        href={@src}
        x={-@crop.source_width / 2}
        y={-@crop.source_height / 2}
        width={@crop.source_width}
        height={@crop.source_height}
        transform={"translate(#{@canvas}) rotate(#{@crop.rotate})#{if @crop.flip, do: " scale(-1 1)"}"}
      />
    </svg>
    """
  end

  # The middle of the picture once it is turned.
  defp canvas(crop) do
    turn = crop.rotate * :math.pi() / 180
    {cos, sin} = {abs(:math.cos(turn)), abs(:math.sin(turn))}
    wide = cos * crop.source_width + sin * crop.source_height
    high = sin * crop.source_width + cos * crop.source_height
    "#{plain(wide / 2)} #{plain(high / 2)}"
  end

  # 1200.0 and not 1.2e3.
  defp plain(number), do: :erlang.float_to_binary(number, decimals: 1)

  # -- For the host --------------------------------------------------------------------

  @doc """
  Reads the numbers that a cropper sent, and checks them: `{:ok, map}` or `:error`.

  They come from the browser. This makes sure that they are numbers, that the part is on the turned
  picture, and that it is not empty; that `source_width` and `source_height` are those of your
  picture only you can check.
  """
  @spec read(term()) :: {:ok, map()} | :error
  def read(text) when is_binary(text) do
    case Phoenix.json_library().decode(text) do
      {:ok, %{} = map} -> read(map)
      _other -> :error
    end
  end

  def read(%{} = map) do
    [x, y, width, height, wide, high] =
      Enum.map(~w(x y width height source_width source_height)a, &get(map, &1))

    rotate = get(map, :rotate) || 0
    flip = get(map, :flip) || false

    with true <- Enum.all?([x, y, width, height, wide, high], &is_integer/1),
         true <- is_number(rotate) and rotate >= 0 and rotate < 360 and is_boolean(flip),
         true <- x >= 0 and y >= 0 and width > 0 and height > 0,
         true <- wide in 1..100_000 and high in 1..100_000,
         crop = %{
           x: x,
           y: y,
           width: width,
           height: height,
           rotate: rotate / 1,
           flip: flip,
           source_width: wide,
           source_height: high
         },
         true <- on_canvas?(crop) do
      {:ok, crop}
    else
      _no -> :error
    end
  end

  def read(_other), do: :error

  # A pixel or two over the edge comes from rounding.
  defp on_canvas?(crop) do
    turn = crop.rotate * :math.pi() / 180
    {cos, sin} = {abs(:math.cos(turn)), abs(:math.sin(turn))}

    crop.x + crop.width <= cos * crop.source_width + sin * crop.source_height + 2 and
      crop.y + crop.height <= sin * crop.source_width + cos * crop.source_height + 2
  end

  defp get(map, key), do: Map.get(map, key, Map.get(map, to_string(key)))

  defp numbers(value) do
    case read(value) do
      {:ok, crop} -> encode(crop)
      :error -> nil
    end
  end

  # -- Small things ----------------------------------------------------------------------

  defp check!(assigns) do
    if assigns.id == nil,
      do:
        raise(ArgumentError, "image_cropper needs an `id` (or a `field`), because its hook does")

    if assigns.upload == nil and assigns.src == nil,
      do: raise(ArgumentError, "image_cropper needs an `upload`, a `src`, or both")

    if assigns.upload && assigns.upload.max_entries != 1,
      do:
        raise(ArgumentError, "image_cropper takes one picture: give the upload `max_entries: 1`")

    for %{value: aspect} <- [%{value: assigns.aspect} | Enum.map(assigns.aspects, &choice/1)],
        not (aspect in ~w(free original) or aspect =~ ~r/\A[1-9]\d*(\.\d+)?:[1-9]\d*(\.\d+)?\z/),
        do:
          raise(
            ArgumentError,
            "image_cropper: `aspect` is \"free\", \"original\" or two numbers such as \"16:9\", not #{inspect(aspect)}"
          )

    if unknown = Enum.find(assigns.tools, &(&1 not in @tools)),
      do:
        raise(
          ArgumentError,
          "image_cropper: unknown tool #{inspect(unknown)}; there are #{Enum.join(@tools, ", ")}"
        )
  end

  defp choice(%{} = choice), do: %{value: get(choice, :value), label: get(choice, :label)}
  defp choice("free"), do: %{value: "free", label: dgettext("moja_ui", "Free")}
  defp choice("original"), do: %{value: "original", label: dgettext("moja_ui", "Original")}
  defp choice(aspect), do: %{value: aspect, label: aspect}

  defp errors(upload, entry),
    do:
      (upload_errors(upload) ++ if(entry, do: upload_errors(upload, entry), else: []))
      |> Enum.uniq()
      |> Enum.map(&error/1)

  defp error(:too_large), do: dgettext("moja_ui", "The picture is too large.")
  defp error(:not_accepted), do: dgettext("moja_ui", "This kind of picture is not accepted.")
  defp error(:too_many_files), do: dgettext("moja_ui", "Choose one picture.")
  defp error(_other), do: dgettext("moja_ui", "The picture could not be uploaded. Try again.")

  defp texts do
    %{
      broken: dgettext("moja_ui", "This picture cannot be opened. Choose another one."),
      small:
        dgettext(
          "moja_ui",
          "This picture is too small. It must be at least {width} by {height} pixels."
        ),
      closed: dgettext("moja_ui", "This picture cannot be cut here."),
      now: dgettext("moja_ui", "{width} by {height} pixels, zoom {zoom} percent"),
      done: dgettext("moja_ui", "The part you chose is ready."),
      turn: dgettext("moja_ui", "Turned to the left"),
      flip: dgettext("moja_ui", "Flipped"),
      reset: dgettext("moja_ui", "The whole picture again")
    }
  end

  defp command(%JS{ops: ops}, _target), do: encode(ops)
  defp command(event, nil), do: command(JS.push(event), nil)
  defp command(event, target), do: command(JS.push(event, target: target), nil)

  defp encode(term), do: Phoenix.json_library().encode!(term)
end
