defmodule MojaUI.Components.Carousel do
  @moduledoc """
  Slides you move through by swiping, with the keys or with previous and next buttons.

  Markup plus a colocated hook (`phx-hook=".Carousel"`), no UI SDK. The slides
  sit in a row (or a column) that scrolls with CSS scroll-snap, so a swipe, the
  wheel and a trackpad all work and always stop on a slide. The hook only does
  what CSS cannot: it moves one slide for the buttons and the arrow keys,
  disables the buttons at the ends, and labels each slide "1 of 5".

  `on_change` is sent when the slide in view changes, however it changed —
  a button, the arrow keys, a swipe or a wheel. It receives
  `%{"id" => id, "value" => index}` with the 0-based index of the new slide.
  Nothing is sent while the attribute is not set, and changing it sends no
  event back.

  - `value` is the slide to show, counted from 0. It is where the carousel
    starts, and the server moves it by changing it.
  - `per_view` shows several slides at once, `1` to `6`. For another number on
    another screen set the variable by class: `class="md:[--per-view:3]"`.
  - `align="center"` rests a slide in the middle, with its neighbours beside it.
  - `loop` goes round: after the last slide comes the first. It needs two slides
    more than are in view; with fewer, the buttons scroll back instead.

  ## Where you are

  `carousel_dots` draws a dot (or a `line`) for each slide and marks the one in view;
  a press goes to that slide. `carousel_thumbnails` holds small pictures that do the same:

      <.carousel_dots count={length(@photos)} />

      <.carousel_thumbnails>
        <.carousel_thumbnail :for={{photo, i} <- Enum.with_index(@photos)} index={i}>
          <img src={photo.small} alt="" />
        </.carousel_thumbnail>
      </.carousel_thumbnails>

  Both go inside the carousel, after `carousel_content`. With several slides in view the
  last ones never come first, so give `count` the places the row can stop at: 5 slides
  with 3 in view stop at 3.

  `effect` sets the slide in view apart from its neighbours, for a row where they
  show: `dim` makes them lighter, `scale` smaller too. It goes well with
  `align="center"`.

  ## Moving by itself

  `autoplay` is the time each slide stays, in milliseconds. It waits while the
  mouse is over the carousel, while the focus is inside it, while a finger is on
  it and while the page is hidden, and it does not start for a person who asked
  for reduced motion. Content that moves needs a way to stop it, also on a
  phone, so put a `carousel_play` button inside: it stops the slides until it is
  pressed again. Do not put the only copy of anything important on a slide.

      <.carousel id="photos" label={gettext("Photos")} class="mx-12 w-full max-w-xs">
        <.carousel_content>
          <.carousel_item :for={photo <- @photos}>…</.carousel_item>
        </.carousel_content>
        <.carousel_previous />
        <.carousel_next />
      </.carousel>

  Pass `orientation="vertical"` for a column (give `carousel_content` a height,
  for example `class="h-[200px]"`). Put `basis-1/2` or `basis-1/3` on a
  `carousel_item` to show several slides at once. The buttons sit outside the
  carousel, as in shadcn, so leave room for them (`mx-12`). `dir="rtl"` works
  as on any element: the slides run right to left, "previous" is on the right
  and the arrow keys swap.

  The root is `role="region"` with `aria-roledescription="carousel"`, and every
  slide is `role="group"` with `aria-roledescription="slide"` and an
  `aria-label` such as "2 of 5" (in Kiswahili "2 kati ya 5"). Give the carousel
  a `label`, so it has a name. A slide with its own `label` keeps it.

  The scrolling row is a tab stop (`tabindex="0"`), because it can scroll and a
  keyboard user must be able to reach it. Arrow keys inside the carousel move
  one slide, except in a text field.

  ## Keyboard

  Pattern: Carousel

  | Key | Action |
  |---|---|
  | `Tab` | Moves between the slides' row and the buttons |
  | `Enter` | Activates the focused button: previous, next, a dot, a small picture, or play and stop |
  | `Space` | Activates the focused button: previous, next, a dot, a small picture, or play and stop |
  | `ArrowRight` | Shows the next slide (the previous one in `dir="rtl"`); vertical: `ArrowDown` |
  | `ArrowLeft` | Shows the previous slide (the next one in `dir="rtl"`); vertical: `ArrowUp` |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Button, only: [button_variants: 1]
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "carousel"
  @hovers ~w(none grow)

  @orientations ~w(horizontal vertical)

  @per_view %{
    1 => "[--per-view:1]",
    2 => "[--per-view:2]",
    3 => "[--per-view:3]",
    4 => "[--per-view:4]",
    5 => "[--per-view:5]",
    6 => "[--per-view:6]"
  }

  # The size changes on what is in the slide: the hook measures the slide itself.
  # Nothing is lighter until the hook has marked the slide in view.
  @dim "[&_[data-slot=carousel-item]]:transition-opacity [&_[data-slot=carousel-item]]:duration-(--motion-slow) " <>
         "[&:has([data-slot=carousel-item][data-current])_[data-slot=carousel-item]:not([data-current])]:opacity-60"

  @effects %{
    "none" => nil,
    "dim" => @dim,
    "scale" =>
      @dim <>
        " [&_[data-slot=carousel-item]>*]:transition-[scale] [&_[data-slot=carousel-item]>*]:duration-(--motion-slow) " <>
        "[&_[data-slot=carousel-item]>*]:ease-enter " <>
        "[&:has([data-slot=carousel-item][data-current])_[data-slot=carousel-item]:not([data-current])>*]:scale-90"
  }

  @doc """
  The carousel: a region that holds the slides and the two buttons.
  """
  attr :id, :string, required: true, doc: "Required: the hook finds its slides and buttons by it."

  attr :orientation, :string,
    default: "horizontal",
    values: @orientations,
    doc: "`vertical` stacks the slides in a column; give `carousel_content` a height."

  attr :label, :string,
    default: nil,
    doc: "The accessible name of the region (`aria-label`), for example \"Photos\"."

  attr :value, :integer,
    default: nil,
    doc: "The slide to show, from 0. Changing it moves the carousel, and sends no event back."

  attr :per_view, :integer,
    default: 1,
    values: [1, 2, 3, 4, 5, 6],
    doc: "How many slides are in view. A `basis-…` class on a `carousel_item` wins."

  attr :align, :string,
    default: "start",
    values: ~w(start center),
    doc: "Where a slide rests: at the start, or in the middle."

  attr :effect, :string,
    default: "none",
    values: ~w(none dim scale),
    doc: "How the neighbours of the slide in view look: lighter, or smaller too."

  attr :loop, :boolean, default: false, doc: "After the last slide comes the first."

  attr :autoplay, :integer,
    default: nil,
    doc: "Moves on by itself after so many milliseconds. Put a `carousel_play` inside."

  attr :on_change, :any,
    default: nil,
    doc:
      ~s|An event name or a `%JS{}`, sent when the slide in view changes: `%{"id" => id, "value" => index}`.|

  attr :target, :any, default: nil, doc: "`phx-target` for `on_change`."
  attr :class, :any, default: nil

  attr :rest, :global,
    doc: "Spread on the root: `dir`, `aria-labelledby` (instead of `label`), `data-*`."

  slot :inner_block, required: true

  def carousel(assigns) do
    assigns =
      assigns
      |> assign(
        :slide_label,
        dgettext("moja_ui", "%{index} of %{total}", index: "{index}", total: "{total}")
      )
      |> assign(:per_view_class, @per_view[assigns.per_view])
      |> assign(:effect_class, effect(assigns.effect))
      |> assign(:push_change, to_js(assigns.on_change, assigns.target))

    ~H"""
    <div
      id={@id}
      role="region"
      aria-roledescription="carousel"
      aria-label={@label}
      class={
        cn(["group/carousel relative [--carousel-gap:1rem]", @per_view_class, @effect_class, @class])
      }
      data-slot="carousel"
      data-effect={@effect != "none" && @effect}
      data-orientation={@orientation}
      data-slide-label={@slide_label}
      data-value={@value}
      data-align={@align}
      data-loop={@loop && "true"}
      data-autoplay={@autoplay}
      data-on-change={@push_change}
      phx-hook=".Carousel"
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Carousel">
      const FIELD = "input, textarea, select, [contenteditable=''], [contenteditable='true']";

      export default {
        mounted() {
          this.frame = null;
          this.pending = null;
          this.current = null;
          // The slide the server asked for, until the scrolling reaches it.
          this.quiet = null;
          this.value = this.el.dataset.value;
          this.playing = this.el.dataset.autoplay !== undefined && !this.reduced();
          this.onScroll = () => {
            if (this.frame !== null) return;
            this.frame = requestAnimationFrame(() => {
              this.frame = null;
              this.sync();
            });
            // A smooth scroll is under way until the scrolling stops.
            clearTimeout(this.idle);
            this.idle = setTimeout(() => this.rest(), 150);
          };
          this.onClick = (event) => {
            const play = event.target.closest("[data-slot=carousel-play]");
            if (play && this.owns(play)) {
              this.playing = !this.playing;
              this.sync();
              return this.wait();
            }
            const go = event.target.closest("[data-carousel-go]");
            if (go && this.owns(go)) {
              if (this.round && this.pending !== null) this.arrange();
              this.show(Number(go.dataset.carouselGo));
              return this.wait();
            }
            const button = event.target.closest(
              "[data-slot=carousel-previous], [data-slot=carousel-next]",
            );
            if (!button || !this.owns(button) || button.disabled) return;
            this.move(button.dataset.slot === "carousel-next" ? 1 : -1);
          };
          this.onKeydown = (event) => {
            if (event.defaultPrevented || event.altKey || event.ctrlKey || event.metaKey) return;
            if (!this.owns(event.target) || event.target.closest(FIELD)) return;
            const vertical = this.el.dataset.orientation === "vertical";
            const rtl = !vertical && getComputedStyle(this.el).direction === "rtl";
            const forward = vertical ? "ArrowDown" : rtl ? "ArrowLeft" : "ArrowRight";
            const backward = vertical ? "ArrowUp" : rtl ? "ArrowRight" : "ArrowLeft";
            if (event.key !== forward && event.key !== backward) return;
            event.preventDefault();
            this.move(event.key === forward ? 1 : -1);
          };
          // What makes a carousel that moves by itself wait.
          this.onPointer = (event) => {
            if (event.pointerType === "mouse") this.over = event.type === "pointerenter";
            this.wait();
          };
          this.onTouch = (event) => {
            this.touching = event.type === "touchstart" || event.touches.length > 0;
            // A finger that lifts without a scroll leaves nothing else to end on.
            if (!this.touching) this.onScroll();
            this.wait();
          };
          this.onFocus = () => this.wait();
          this.listeners = [
            ["click", this.onClick],
            ["keydown", this.onKeydown],
            ["pointerenter", this.onPointer],
            ["pointerleave", this.onPointer],
            ["focusin", this.onFocus],
            ["focusout", this.onFocus],
            ["touchstart", this.onTouch],
            ["touchend", this.onTouch],
            ["touchcancel", this.onTouch],
          ];
          for (const [type, run] of this.listeners)
            this.el.addEventListener(type, run, { passive: type.startsWith("touch") });
          this.resizer = new ResizeObserver(this.onScroll);
          this.attach();
          const start = Number(this.value);
          if (this.content && start > 0) {
            // The server knows where it starts.
            this.quiet = start;
            this.show(start, "instant");
            this.sync();
          }
          this.arrange();
          this.wait();
        },

        // Belongs to a lost connection: the new process may not know where the
        // person is, so the carousel stays there and says so.
        disconnected() {
          this.lost = true;
        },

        reconnected() {
          setTimeout(() => {
            this.lost = false;
            const value = this.el.dataset.value;
            this.value = value;
            if (value !== undefined && this.current !== Number(value)) this.change(this.current);
          });
        },

        updated() {
          // A patch can replace the scrolling row and drops the attributes this
          // hook set, so connect to the new row and set them again.
          this.attach();
          const value = this.el.dataset.value;
          if (value !== this.value && !this.lost) {
            this.value = value;
            const index = Number(value);
            if (value !== undefined && index !== this.current) {
              this.quiet = index;
              this.show(index);
            }
          }
          if (this.pace !== this.el.dataset.autoplay) this.wait();
        },

        destroyed() {
          for (const [type, run] of this.listeners) this.el.removeEventListener(type, run);
          clearTimeout(this.timer);
          this.resizer.disconnect();
          this.content?.removeEventListener("scroll", this.onScroll);
          if (this.frame !== null) cancelAnimationFrame(this.frame);
          clearTimeout(this.idle);
        },

        // Belongs to this carousel, not to one nested inside it.
        owns(node) {
          return node.closest("[data-slot=carousel]") === this.el;
        },

        attach() {
          const content = [...this.el.querySelectorAll("[data-slot=carousel-content]")].find(
            (node) => this.owns(node),
          );
          if (content !== this.content) {
            this.content?.removeEventListener("scroll", this.onScroll);
            this.resizer.disconnect();
            this.content = content;
            if (content) {
              content.addEventListener("scroll", this.onScroll, { passive: true });
              this.resizer.observe(content);
            }
          }
          this.sync();
        },

        slides() {
          return [...this.el.querySelectorAll("[data-slot=carousel-item]")].filter((node) =>
            this.owns(node),
          );
        },

        buttons() {
          return [...this.el.querySelectorAll("[data-slot^=carousel-]")].filter(
            (node) =>
              this.owns(node) &&
              (node.dataset.slot === "carousel-previous" || node.dataset.slot === "carousel-next"),
          );
        },

        reduced() {
          return matchMedia("(prefers-reduced-motion: reduce)").matches;
        },

        // The scrolling has ended.
        rest() {
          this.pending = null;
          this.quiet = null;
          if (this.touching) return;
          this.arrange();
          this.sync();
        },

        // Starts the time of the slide in view again.
        wait() {
          clearTimeout(this.timer);
          this.pace = this.el.dataset.autoplay;
          const pace = Number(this.pace);
          if (!this.playing || !pace) return;
          this.timer = setTimeout(() => {
            const held =
              this.over ||
              this.touching ||
              document.hidden ||
              this.el.contains(document.activeElement);
            if (!held) this.move(1, true);
            this.wait();
          }, pace);
        },

        // A loop: while the row rests, the slides take turns at its ends (CSS
        // `order`; the page and a screen reader keep their own order), so that
        // there is always one before and one after the slide in view.
        arrange() {
          if (!this.content) return;
          const { vertical, slides, stops, position, current } = this.geometry();
          const count = slides.length;
          const size = (node) => (vertical ? node.offsetHeight : node.offsetWidth);
          const visible = count ? Math.round(size(this.content) / size(slides[0])) : 0;
          this.round = this.el.dataset.loop === "true" && count - visible >= 2;
          const before = Math.floor((count - visible) / 2);
          let moved = false;
          slides.forEach((slide, index) => {
            const order = this.round ? String((index - current + before + count) % count) : "";
            if (slide.style.order === order) return;
            // A patch leaves the slide's `style` alone from here on.
            if (!moved) for (const s of slides) this.js().ignoreAttributes(s, ["style", "data-current"]);
            slide.style.order = order;
            moved = true;
          });
          if (!moved) return;
          const delta = this.geometry().stops[current] - stops[current];
          const to = position + delta;
          this.content.scrollTo({ [vertical ? "top" : "left"]: to, behavior: "instant" });
        },

        // Where each slide stops, as a scroll offset, and where the row is now.
        geometry() {
          const vertical = this.el.dataset.orientation === "vertical";
          const slides = this.slides();
          const content = this.content;
          const position = vertical ? content.scrollTop : content.scrollLeft;
          const max = vertical
            ? content.scrollHeight - content.clientHeight
            : content.scrollWidth - content.clientWidth;
          let stops;
          if (this.el.dataset.align === "center") {
            const middle = (node) => {
              const box = node.getBoundingClientRect();
              return vertical ? box.top + box.height / 2 : box.left + box.width / 2;
            };
            const rtl = !vertical && getComputedStyle(content).direction === "rtl";
            const [low, high] = rtl ? [-max, 0] : [0, max];
            // The gap is padding on one side of a slide; what is seen is the rest.
            const gap = this.gap(slides[0], vertical) * (rtl ? -1 : 1);
            stops = slides.map((slide) =>
              Math.min(Math.max(position + middle(slide) + gap / 2 - middle(content), low), high),
            );
          } else {
            const first = slides.find((slide) => slide.style.order === "0") || slides[0];
            const origin = first ? this.start(first, vertical) : 0;
            stops = slides.map((slide) => this.start(slide, vertical) - origin);
          }
          let current = 0;
          stops.forEach((stop, index) => {
            if (Math.abs(position - stop) < Math.abs(position - stops[current])) current = index;
          });
          return { vertical, slides, stops, position, max, current };
        },

        start(node, vertical) {
          const box = node.getBoundingClientRect();
          if (vertical) return box.top;
          return getComputedStyle(node).direction === "rtl" ? box.right : box.left;
        },

        gap(slide, vertical) {
          if (!slide) return 0;
          const style = getComputedStyle(slide);
          return parseFloat(vertical ? style.paddingTop : style.paddingInlineStart) || 0;
        },

        sync() {
          if (!this.content) return;
          const { slides, position, max, current } = this.geometry();
          // The first sync sets the baseline without an event.
          if (this.current === null) this.current = current;
          else if (this.quiet !== null) {
            if (current === this.quiet) {
              this.current = current;
              this.quiet = null;
            }
          } else if (current !== this.current) {
            this.current = current;
            this.change(current);
          }
          const template = this.el.dataset.slideLabel || "{index} of {total}";
          slides.forEach((slide, index) => {
            if (slide.hasAttribute("data-labelled")) return;
            const label = template.replace("{index}", index + 1).replace("{total}", slides.length);
            if (slide.getAttribute("aria-label") !== label) slide.setAttribute("aria-label", label);
          });
          if (this.el.dataset.effect) {
            slides.forEach((slide, index) => {
              if (!this.round) this.js().ignoreAttributes(slide, ["data-current"]);
              slide.toggleAttribute("data-current", index === current);
            });
          }
          for (const go of this.el.querySelectorAll("[data-carousel-go]")) {
            if (!this.owns(go)) continue;
            // A patch leaves the mark alone, so it does not jump back and slide again.
            this.js().ignoreAttributes(go, ["aria-current"]);
            const on = Number(go.dataset.carouselGo) === current;
            if (on) go.setAttribute("aria-current", "true");
            else go.removeAttribute("aria-current");
          }
          this.el.toggleAttribute("data-playing", this.playing);
          const travelled = Math.abs(position);
          const loop = this.el.dataset.loop === "true" && max > 1;
          const canPrevious = slides.length > 1 && (loop || travelled > 1);
          const canNext = slides.length > 1 && (loop || travelled < max - 1);
          for (const button of this.buttons()) {
            const disabled = button.dataset.slot === "carousel-next" ? !canNext : !canPrevious;
            if (button.disabled !== disabled) button.disabled = disabled;
          }
        },

        // on_change: the index of the slide in view, pushed with the
        // component's `data-on-change` ops (the same merge as the runtime's).
        change(index) {
          const encoded = this.el.dataset.onChange;
          const liveSocket = this.liveSocket;
          if (!encoded || !liveSocket) return;
          let ops;
          try {
            ops = JSON.parse(encoded);
          } catch (_) {
            return;
          }
          const payload = { id: this.el.id, value: index };
          const merged = ops.map(([op, args]) =>
            op === "push"
              ? [op, { ...args, value: { ...(args.value || {}), ...payload } }]
              : [op, args],
          );
          liveSocket.execJS(this.el, JSON.stringify(merged));
        },

        move(step, alone = false) {
          if (!this.content) return;
          const { stops, position, current, max } = this.geometry();
          // Pressing again while a smooth scroll is under way goes on from the
          // slide it is heading for, not from the one it is passing.
          const from = this.pending ?? current;
          const count = stops.length;
          let target = Math.min(Math.max(from + step, 0), count - 1);
          if (this.el.dataset.loop === "true" || alone) {
            target = (from + step + count) % count;
            // The end of the row, with several in view: the last slides rest there too.
            const end = Math.abs(position) >= max - 1;
            if (!this.round && step > 0 && end) target = 0;
          }
          if (target === current && Math.abs(position - stops[current]) < 1) return;
          if (this.round && this.pending !== null) this.arrange();
          this.show(target);
          if (!alone) this.wait();
        },

        // Scrolls to a slide.
        show(target, how) {
          const { vertical, stops, position } = this.geometry();
          if (!(target in stops)) return;
          this.pending = target;
          clearTimeout(this.idle);
          this.idle = setTimeout(() => this.rest(), 600);
          const delta = stops[target] - position;
          const behavior = how || (this.reduced() ? "auto" : "smooth");
          this.content.scrollBy(vertical ? { top: delta, behavior } : { left: delta, behavior });
        },
      };
    </script>
    """
  end

  @doc """
  The scrolling row (or column) of slides.

  `class` goes on the inner row, as in shadcn: use it for the height of a
  vertical carousel. The gap between slides is `--carousel-gap` (1rem, shadcn's
  `pl-4`): the slides are padded by it and the row has the matching negative
  margin. Change it on the carousel, not on the parts:
  `<.carousel class="[--carousel-gap:0.25rem]">`.
  """
  attr :class, :any, default: nil
  attr :rest, :global, doc: "Spread on the inner row of slides."
  slot :inner_block, required: true

  def carousel_content(assigns) do
    ~H"""
    <div
      tabindex="0"
      data-slot="carousel-content"
      class={
        cn([
          "overflow-hidden [scrollbar-width:none] [&::-webkit-scrollbar]:hidden",
          "group-data-[orientation=horizontal]/carousel:snap-x group-data-[orientation=horizontal]/carousel:snap-mandatory",
          "group-data-[orientation=horizontal]/carousel:overflow-x-auto",
          "group-data-[orientation=vertical]/carousel:snap-y group-data-[orientation=vertical]/carousel:snap-mandatory",
          "group-data-[orientation=vertical]/carousel:overflow-y-auto"
        ])
      }
    >
      <div
        class={
          cn([
            "flex",
            "group-data-[orientation=horizontal]/carousel:ms-[calc(var(--carousel-gap)*-1)]",
            "group-data-[orientation=vertical]/carousel:mt-[calc(var(--carousel-gap)*-1)] group-data-[orientation=vertical]/carousel:flex-col",
            @class
          ])
        }
        {@rest}
      >
        {render_slot(@inner_block)}
      </div>
    </div>
    """
  end

  @doc """
  One slide. Its `aria-label` ("1 of 5") is set in the browser, from the slide's place in the row.
  """
  attr :label, :string,
    default: nil,
    doc: "Replaces the \"1 of 5\" label of this slide."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def carousel_item(assigns) do
    ~H"""
    <div
      role="group"
      aria-roledescription="slide"
      aria-label={@label}
      data-labelled={@label && ""}
      data-slot="carousel-item"
      class={
        cn([
          "min-w-0 shrink-0 grow-0 basis-[calc(100%/var(--per-view))] snap-start",
          "group-data-[align=center]/carousel:snap-center",
          "group-data-[orientation=horizontal]/carousel:ps-(--carousel-gap) group-data-[orientation=horizontal]/carousel:scroll-ms-[calc(var(--carousel-gap)*-1)]",
          "group-data-[orientation=vertical]/carousel:pt-(--carousel-gap) group-data-[orientation=vertical]/carousel:scroll-mt-[calc(var(--carousel-gap)*-1)]",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  @doc """
  The "previous slide" button. It starts disabled, because the first slide is showing.
  """
  attr :label, :string,
    default: nil,
    doc: "The accessible name. Defaults to \"Previous slide\" in the page's language."

  attr :class, :any, default: nil
  attr :rest, :global

  def carousel_previous(assigns) do
    ~H"""
    <button
      type="button"
      disabled
      data-slot="carousel-previous"
      class={
        cn([
          button_variants(variant: "outline", size: "icon"),
          "absolute size-8 rounded-full",
          "group-data-[orientation=horizontal]/carousel:top-1/2 group-data-[orientation=horizontal]/carousel:-start-12 group-data-[orientation=horizontal]/carousel:-translate-y-1/2",
          "group-data-[orientation=vertical]/carousel:-top-12 group-data-[orientation=vertical]/carousel:start-1/2 group-data-[orientation=vertical]/carousel:-translate-x-1/2 group-data-[orientation=vertical]/carousel:rotate-90 group-data-[orientation=vertical]/carousel:rtl:translate-x-1/2",
          @class
        ])
      }
      {@rest}
    >
      <.icon name="arrow-left" class="group-data-[orientation=horizontal]/carousel:rtl:rotate-180" />
      <span class="sr-only">{@label || dgettext("moja_ui", "Previous slide")}</span>
    </button>
    """
  end

  @doc """
  The "next slide" button. It is disabled while the last slide is showing.
  """
  attr :label, :string,
    default: nil,
    doc: "The accessible name. Defaults to \"Next slide\" in the page's language."

  attr :class, :any, default: nil
  attr :rest, :global

  def carousel_next(assigns) do
    ~H"""
    <button
      type="button"
      data-slot="carousel-next"
      class={
        cn([
          button_variants(variant: "outline", size: "icon"),
          "absolute size-8 rounded-full",
          "group-data-[orientation=horizontal]/carousel:top-1/2 group-data-[orientation=horizontal]/carousel:-end-12 group-data-[orientation=horizontal]/carousel:-translate-y-1/2",
          "group-data-[orientation=vertical]/carousel:-bottom-12 group-data-[orientation=vertical]/carousel:start-1/2 group-data-[orientation=vertical]/carousel:-translate-x-1/2 group-data-[orientation=vertical]/carousel:rotate-90 group-data-[orientation=vertical]/carousel:rtl:translate-x-1/2",
          @class
        ])
      }
      {@rest}
    >
      <.icon name="arrow-right" class="group-data-[orientation=horizontal]/carousel:rtl:rotate-180" />
      <span class="sr-only">{@label || dgettext("moja_ui", "Next slide")}</span>
    </button>
    """
  end

  @doc """
  A dot for each slide. The one in view is marked, and a press goes to a slide.
  """
  attr :count, :integer, required: true, doc: "How many dots: the places the row can stop at."

  attr :variant, :string,
    default: "dot",
    values: ~w(dot line),
    doc: "A `dot` that grows wide for the slide in view, or a `line` of one width."

  attr :label, :string,
    default: nil,
    doc: "The name of the group. Defaults to \"Choose a slide\" in the page's language."

  attr :class, :any, default: nil
  attr :rest, :global

  def carousel_dots(assigns) do
    if assigns.variant not in ~w(dot line) do
      raise ArgumentError,
            "<.carousel_dots> has no variant #{inspect(assigns.variant)}; use dot or line"
    end

    ~H"""
    <div
      role="group"
      aria-label={@label || dgettext("moja_ui", "Choose a slide")}
      data-slot="carousel-dots"
      class={cn(["mt-3 flex flex-wrap items-center justify-center", @class])}
      {@rest}
    >
      <button
        :for={index <- 0..(@count - 1)//1}
        type="button"
        data-carousel-go={index}
        aria-current={index == 0 && "true"}
        aria-label={go_label(index)}
        class="group/go flex h-6 min-w-6 cursor-pointer items-center justify-center rounded-sm px-0.5"
      >
        <span class={[
          "block rounded-full bg-muted-foreground/40 transition-[width,background-color] duration-(--motion-base) ease-enter",
          "group-hover/go:bg-muted-foreground group-aria-[current=true]/go:bg-primary",
          if(@variant == "line",
            do: "h-1 w-6",
            else: "h-2 w-2 group-aria-[current=true]/go:w-5"
          )
        ]}></span>
      </button>
    </div>
    """
  end

  @doc """
  A row of small pictures, one `carousel_thumbnail` for each slide.
  """
  attr :label, :string,
    default: nil,
    doc: "The name of the group. Defaults to \"Choose a slide\" in the page's language."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def carousel_thumbnails(assigns) do
    ~H"""
    <div
      role="group"
      aria-label={@label || dgettext("moja_ui", "Choose a slide")}
      data-slot="carousel-thumbnails"
      class={cn(["mt-3 flex flex-wrap items-center justify-center gap-2", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  @doc """
  One small picture. A press goes to its slide, and the one in view has a line around it.
  """
  attr :index, :integer, required: true, doc: "The slide it goes to, counted from 0."

  attr :label, :string,
    default: nil,
    doc: "The accessible name. Defaults to \"Go to slide 1\" in the page's language."

  attr :hover, :string,
    default: "none",
    values: @hovers,
    doc: "`grow`: the picture grows a little under the pointer and with the keyboard focus."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "A picture with an empty `alt`."

  def carousel_thumbnail(assigns) do
    ~H"""
    <button
      type="button"
      data-slot="carousel-thumbnail"
      data-hover={hover(@hover)}
      data-carousel-go={@index}
      aria-current={@index == 0 && "true"}
      aria-label={@label || go_label(@index)}
      class={
        cn([
          "size-14 cursor-pointer overflow-hidden rounded-md border opacity-60 transition-[opacity,box-shadow] duration-(--motion-base) ease-enter",
          "hover:opacity-100 aria-[current=true]:opacity-100 aria-[current=true]:ring-2 aria-[current=true]:ring-primary",
          "[&_img]:size-full [&_img]:object-cover",
          @hover != "none" && "transition-[opacity,box-shadow,scale]",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </button>
    """
  end

  defp hover("none"), do: nil
  defp hover(hover) when hover in @hovers, do: hover

  defp hover(hover) do
    raise ArgumentError,
          "<.carousel_thumbnail> has no hover #{inspect(hover)}; use one of #{inspect(@hovers)}"
  end

  defp go_label(index), do: dgettext("moja_ui", "Go to slide %{index}", index: index + 1)

  defp effect(effect) do
    case @effects do
      %{^effect => class} ->
        class

      _ ->
        raise ArgumentError,
              "<.carousel> has no effect #{inspect(effect)}; use none, dim or scale"
    end
  end

  @doc """
  Stops the slides of a carousel with `autoplay`, and starts them again. It sits
  in the upper corner, over the slides.
  """
  attr :stop_label, :string,
    default: nil,
    doc: "Its name while the slides move. Defaults to \"Stop the slides\" in the page's language."

  attr :play_label, :string,
    default: nil,
    doc: "Its name while they stand. Defaults to \"Play the slides\" in the page's language."

  attr :class, :any, default: nil
  attr :rest, :global

  def carousel_play(assigns) do
    ~H"""
    <button
      type="button"
      data-slot="carousel-play"
      class={
        cn([
          button_variants(variant: "outline", size: "icon"),
          "absolute end-3 top-3 z-10 size-8 rounded-full bg-background dark:bg-background",
          @class
        ])
      }
      {@rest}
    >
      <span class="hidden group-data-[playing]/carousel:contents">
        <.icon name="pause" />
        <span class="sr-only">{@stop_label || dgettext("moja_ui", "Stop the slides")}</span>
      </span>
      <span class="contents group-data-[playing]/carousel:hidden">
        <.icon name="play" />
        <span class="sr-only">{@play_label || dgettext("moja_ui", "Play the slides")}</span>
      </span>
    </button>
    """
  end

  defp to_js(nil, _target), do: nil
  defp to_js(%JS{} = js, _target), do: js
  defp to_js(event, nil) when is_binary(event), do: JS.push(event)
  defp to_js(event, target) when is_binary(event), do: JS.push(event, target: target)

  defp to_js(other, _target) do
    raise ArgumentError,
          "carousel expects on_change as an event name or a %JS{}, got: #{inspect(other)}"
  end
end
