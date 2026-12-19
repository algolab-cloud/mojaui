defmodule MojaUI.Components.Carousel do
  @moduledoc """
  Slides you move through by swiping, with the keys or with previous and next buttons.

  Class B: markup plus a colocated hook (`phx-hook=".Carousel"`), no UI SDK. The
  slides sit in a row (or a column) that scrolls with CSS scroll-snap, so a
  swipe, the wheel and a trackpad all work and always stop on a slide. The hook
  only does what CSS cannot: it moves one slide for the buttons and the arrow
  keys, disables the buttons at the ends, and labels each slide "1 of 5".

  `on_change` is sent when the slide in view changes, however it changed —
  a button, the arrow keys, a swipe or a wheel. It receives
  `%{"id" => id, "value" => index}` with the 0-based index of the new slide.
  Nothing is sent while the attribute is not set, and changing it sends no
  event back.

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
  | `Tab` | Moves between the slides' row and the previous and next buttons |
  | `Enter` | Activates the focused previous or next button |
  | `Space` | Activates the focused previous or next button |
  | `ArrowRight` | Shows the next slide (the previous one in `dir="rtl"`); vertical: `ArrowDown` |
  | `ArrowLeft` | Shows the previous slide (the next one in `dir="rtl"`); vertical: `ArrowUp` |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Button, only: [button_variants: 1]
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "carousel"

  @orientations ~w(horizontal vertical)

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
      |> assign(:push_change, to_js(assigns.on_change, assigns.target))

    ~H"""
    <div
      id={@id}
      role="region"
      aria-roledescription="carousel"
      aria-label={@label}
      class={cn(["group/carousel relative [--carousel-gap:1rem]", @class])}
      data-slot="carousel"
      data-orientation={@orientation}
      data-slide-label={@slide_label}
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
          this.onScroll = () => {
            if (this.frame !== null) return;
            this.frame = requestAnimationFrame(() => {
              this.frame = null;
              this.sync();
            });
            // A smooth scroll is under way until the scrolling stops.
            clearTimeout(this.idle);
            this.idle = setTimeout(() => (this.pending = null), 150);
          };
          this.onClick = (event) => {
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
          this.el.addEventListener("click", this.onClick);
          this.el.addEventListener("keydown", this.onKeydown);
          this.resizer = new ResizeObserver(this.onScroll);
          this.attach();
        },

        updated() {
          // A patch can replace the scrolling row and drops the attributes this
          // hook set, so connect to the new row and set them again.
          this.attach();
        },

        destroyed() {
          this.el.removeEventListener("click", this.onClick);
          this.el.removeEventListener("keydown", this.onKeydown);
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

        // Where each slide stops, as a scroll offset, and where the row is now.
        geometry() {
          const vertical = this.el.dataset.orientation === "vertical";
          const slides = this.slides();
          const origin = slides.length ? this.start(slides[0], vertical) : 0;
          const stops = slides.map((slide) => this.start(slide, vertical) - origin);
          const content = this.content;
          const position = vertical ? content.scrollTop : content.scrollLeft;
          const max = vertical
            ? content.scrollHeight - content.clientHeight
            : content.scrollWidth - content.clientWidth;
          let current = 0;
          stops.forEach((stop, index) => {
            if (Math.abs(position - stop) < Math.abs(position - stops[current])) current = index;
          });
          return { vertical, slides, stops, position, max, current };
        },

        start(node, vertical) {
          const box = node.getBoundingClientRect();
          return vertical ? box.top : box.left;
        },

        sync() {
          if (!this.content) return;
          const { slides, position, max, current } = this.geometry();
          // The first sync sets the baseline without an event.
          if (this.current === null) this.current = current;
          else if (current !== this.current) {
            this.current = current;
            this.change(current);
          }
          const template = this.el.dataset.slideLabel || "{index} of {total}";
          slides.forEach((slide, index) => {
            if (slide.hasAttribute("data-labelled")) return;
            const label = template.replace("{index}", index + 1).replace("{total}", slides.length);
            if (slide.getAttribute("aria-label") !== label) slide.setAttribute("aria-label", label);
          });
          const travelled = Math.abs(position);
          const canPrevious = slides.length > 1 && travelled > 1;
          const canNext = slides.length > 1 && travelled < max - 1;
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

        move(step) {
          if (!this.content) return;
          const { vertical, stops, position, current } = this.geometry();
          // Pressing again while a smooth scroll is under way goes on from the
          // slide it is heading for, not from the one it is passing.
          const from = this.pending ?? current;
          const target = Math.min(Math.max(from + step, 0), stops.length - 1);
          if (target === current && Math.abs(position - stops[current]) < 1) return;
          this.pending = target;
          clearTimeout(this.idle);
          this.idle = setTimeout(() => (this.pending = null), 600);
          const delta = stops[target] - position;
          const behavior = matchMedia("(prefers-reduced-motion: reduce)").matches
            ? "auto"
            : "smooth";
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
          "min-w-0 shrink-0 grow-0 basis-full snap-start",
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

  defp to_js(nil, _target), do: nil
  defp to_js(%JS{} = js, _target), do: js
  defp to_js(event, nil) when is_binary(event), do: JS.push(event)
  defp to_js(event, target) when is_binary(event), do: JS.push(event, target: target)

  defp to_js(other, _target) do
    raise ArgumentError,
          "carousel expects on_change as an event name or a %JS{}, got: #{inspect(other)}"
  end
end
