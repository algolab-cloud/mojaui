defmodule MojaUI.Components.ScrollSpy do
  @moduledoc """
  A list of links to the sections of a page that marks the one in view.

  Markup and a small colocated hook.

      <.scroll_spy
        id="contents"
        items={[{"Overview", "overview"}, {"Rent", "rent"}, {"Repairs", "repairs"}]}
      />
      …
      <section id="rent">…</section>

  Every item is a link to the `id` of a section, so it works before the script and
  without it. The mark slides to the section in view, and the link gets
  `aria-current="location"`.

  An item is `{label, id}`, or a map with `:label`, `:id` and `:level`; level 2 and 3 are set in
  under the item before them.

  A section counts as in view when its top has passed a line near the top of the page. `offset`
  moves that line, for a page with a header that stays. Towards the end of the page the
  line moves down, so the last short sections get their turn. A link that was pressed stays marked
  until the person scrolls on.

  Where a box scrolls and not the page, give `root` its selector.

  The mark has three looks, `variant`: `line`, `fill` (the line is filled up to the section in
  view) and `soft` (a coloured box). With `orientation="horizontal"` the list is a row, which
  scrolls sideways when it is too long and keeps the marked link in sight.

  ## Keyboard

  Pattern: none

  | Key | Action |
  |---|---|
  | `Tab` | Moves through the links |
  | `Enter` | Goes to the section |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext

  @moja_ui_name "scroll_spy"

  @mark "pointer-events-none absolute opacity-0 transition-[translate,width,height,opacity] " <>
          "duration-(--motion-base) ease-enter data-ready:opacity-100"

  @marks %{
    {"line", "vertical"} => "start-0 top-0 h-(--long) w-0.5 translate-y-(--at) bg-foreground",
    {"line", "horizontal"} =>
      "start-0 bottom-0 h-0.5 w-(--long) translate-x-(--from) bg-foreground rtl:-translate-x-(--from)",
    {"fill", "vertical"} => "start-0 top-0 h-[calc(var(--at)+var(--long))] w-0.5 bg-foreground",
    {"fill", "horizontal"} =>
      "start-0 bottom-0 h-0.5 w-[calc(var(--from)+var(--long))] bg-foreground",
    {"soft", "vertical"} => "inset-x-0 top-0 h-(--long) translate-y-(--at) rounded-md bg-accent",
    {"soft", "horizontal"} =>
      "start-0 bottom-0 h-full w-(--long) translate-x-(--from) rounded-md bg-accent rtl:-translate-x-(--from)"
  }

  @links [
    base:
      "relative block transition-colors duration-(--motion-fast) text-muted-foreground " <>
        "hover:text-foreground aria-[current]:text-foreground",
    variants: [
      size: %{"sm" => "py-1 text-xs", "default" => "py-1.5 text-sm", "lg" => "py-2 text-base"}
    ],
    defaults: [size: "default"]
  ]

  attr :id, :string, required: true, doc: "The hook needs it."

  attr :items, :list,
    required: true,
    doc: "`{label, id}` for each section, or a map with `:label`, `:id` and `:level` (1 to 3)."

  attr :value, :string,
    default: nil,
    doc: "The id of the section that is marked at first. Defaults to the first one."

  attr :orientation, :string, default: "vertical", values: ~w(vertical horizontal)

  attr :variant, :string,
    default: "line",
    values: ~w(line fill soft),
    doc: "The mark: a line beside the link, a line filled so far, or a box behind it."

  attr :size, :string,
    default: "default",
    values: ~w(sm default lg),
    doc: "The text: 12, 14 or 16 px."

  attr :root, :string,
    default: nil,
    doc: "The selector of the box that scrolls. Without it, the page does."

  attr :offset, :integer,
    default: 96,
    doc: "How far below the top, in pixels, a section counts as in view."

  attr :smooth, :boolean,
    default: true,
    doc: "A pressed link scrolls there, not under reduced motion. `false` jumps."

  attr :title, :string, default: nil, doc: "A line above the list, which names it too."

  attr :label, :string,
    default: nil,
    doc: "The accessible name when there is no `title`. Defaults to \"On this page\"."

  attr :on_change, :any,
    default: nil,
    doc:
      ~s(Event name or `%JS{}`, when another section is in view: `%{"id" => id, "value" => section}`.)

  attr :target, :any, default: nil, doc: "`phx-target` for `on_change`."
  attr :class, :any, default: nil
  attr :rest, :global

  def scroll_spy(assigns) do
    items = Enum.map(assigns.items, &item/1)
    first = List.first(items)

    assigns =
      assigns
      |> assign(:item_list, items)
      |> assign(:current, assigns.value || (first && first.id))
      |> assign(:horizontal?, assigns.orientation == "horizontal")
      |> assign(:mark, [@mark, Map.fetch!(@marks, {assigns.variant, assigns.orientation})])
      |> assign(:link, variants(@links, assigns))
      |> assign(:change, to_js(assigns.on_change, assigns.target))

    ~H"""
    <nav
      id={@id}
      phx-hook=".ScrollSpy"
      aria-label={!@title && (@label || dgettext("moja_ui", "On this page"))}
      aria-labelledby={@title && "#{@id}-title"}
      data-slot="scroll-spy"
      data-orientation={@orientation}
      data-root={@root}
      data-offset={@offset}
      data-smooth={@smooth}
      data-on-change={@change}
      class={cn(["text-sm", @horizontal? && "min-w-0", @class])}
      {@rest}
    >
      <p :if={@title} id={"#{@id}-title"} data-slot="scroll-spy-title" class="mb-2 font-medium">
        {@title}
      </p>
      <div
        data-spy-list
        class={[
          "relative isolate",
          @horizontal? && "overflow-x-auto [scrollbar-width:none]"
        ]}
      >
        <div class={["relative", @horizontal? && "w-max min-w-full"]}>
          <span aria-hidden="true" data-spy-mark data-slot="scroll-spy-mark" class={@mark}></span>
          <ul class={[
            if(@horizontal?, do: "flex", else: "flex flex-col"),
            @variant == "soft" && "gap-0.5",
            @variant != "soft" && if(@horizontal?, do: "border-b", else: "border-s")
          ]}>
            <li :for={item <- @item_list}>
              <a
                href={"##{item.id}"}
                data-spy={item.id}
                aria-current={item.id == @current && "location"}
                class={[
                  @link,
                  if(@horizontal?, do: "px-3 whitespace-nowrap", else: indent(item.level))
                ]}
              >
                {item.label}
              </a>
            </li>
          </ul>
        </div>
      </div>
    </nav>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".ScrollSpy">
      // Marks the link of the section in view and moves the mark to it. The links themselves
      // are plain links; nothing here decides where they go.
      export default {
        mounted() {
          this.current = this.el.querySelector("[aria-current]")?.dataset.spy;
          this.later = () => (this.frame ??= requestAnimationFrame(() => this.look()));
          this.free = () => (this.pressed = null);
          this.el.addEventListener("click", (e) => this.press(e));
          this.observer = new ResizeObserver(() => {
            this.place(false);
            this.later();
          });
          this.observer.observe(this.el.querySelector("ul"));
          this.listen();
          this.look();
          this.place(false);
        },

        updated() {
          this.listen();
          this.mark();
          this.later();
        },

        destroyed() {
          this.deaf();
          this.observer.disconnect();
          cancelAnimationFrame(this.frame);
          clearTimeout(this.calm);
        },

        links() {
          return [...this.el.querySelectorAll("[data-spy]")];
        },

        // The box that scrolls may come later than this list, or be drawn again.
        listen() {
          const box = this.el.dataset.root ? document.querySelector(this.el.dataset.root) : document;
          if (box === this.box) return;
          this.deaf();
          this.box = box;
          if (!box) return;
          this.box.addEventListener("scroll", this.later, { passive: true });
          // The person scrolls: a pressed link is no longer held.
          for (const type of ["wheel", "touchmove", "keydown", "pointerdown"])
            this.box.addEventListener(type, this.free, { passive: true });
          this.observer.observe(box === document ? document.body : box);
        },

        deaf() {
          if (!this.box) return;
          this.box.removeEventListener("scroll", this.later);
          for (const type of ["wheel", "touchmove", "keydown", "pointerdown"])
            this.box.removeEventListener(type, this.free);
        },

        look() {
          this.frame = null;
          if (!this.box) return;
          const page = this.box === document;
          const el = page ? document.scrollingElement : this.box;
          const top = page ? 0 : el.getBoundingClientRect().top + el.clientTop;
          const height = page ? window.innerHeight : el.clientHeight;
          const most = el.scrollHeight - height;
          const offset = Math.min(Number(this.el.dataset.offset), height / 2);
          // In the last stretch the line goes from its place down to the bottom.
          const stretch = Math.min(height, most);
          const part = stretch > 0 ? Math.max(0, 1 - (most - el.scrollTop) / stretch) : 0;
          const line = top + offset + part * (height - offset);
          let found = null, first = null;
          for (const link of this.links()) {
            const section = document.getElementById(link.dataset.spy);
            if (!section) continue;
            first ??= link.dataset.spy;
            if (section.getBoundingClientRect().top <= line + 1) found = link.dataset.spy;
          }
          const now = this.pressed ?? found ?? first;
          if (!now || now === this.current) return;
          this.current = now;
          this.mark();
          this.tell();
        },

        mark() {
          for (const link of this.links()) {
            if (link.dataset.spy === this.current) link.setAttribute("aria-current", "location");
            else link.removeAttribute("aria-current");
          }
          this.place(true);
        },

        place(slide) {
          const mark = this.el.querySelector("[data-spy-mark]");
          const link = this.links().find((a) => a.dataset.spy === this.current);
          if (!link) return mark.removeAttribute("data-ready");
          const flat = this.el.dataset.orientation === "horizontal";
          const list = mark.parentElement.getBoundingClientRect(), box = link.getBoundingClientRect();
          const set = (name, value) => mark.style.setProperty(name, `${value}px`);
          const rtl = getComputedStyle(this.el).direction === "rtl";
          set("--at", box.top - list.top);
          set("--from", rtl ? list.right - box.right : box.left - list.left);
          set("--long", flat ? box.width : box.height);
          // Its first place, and a new one after the list was drawn again, is not a move.
          if (!slide || !this.placed) {
            mark.style.transition = "none";
            mark.getBoundingClientRect();
            requestAnimationFrame(() => (mark.style.transition = ""));
          }
          this.placed = true;
          mark.toggleAttribute("data-ready", true);
          if (flat) this.show(link, slide);
        },

        // Only this row moves, never the page.
        show(link, slide) {
          const row = this.el.querySelector("[data-spy-list]");
          const a = row.getBoundingClientRect(), b = link.getBoundingClientRect();
          const by = b.left < a.left + 24 ? b.left - a.left - 24 : Math.max(0, b.right - a.right + 24);
          if (by) row.scrollBy({ left: by, behavior: slide && this.moves() ? "smooth" : "auto" });
        },

        // The theme's movement, which is 0 under reduced motion.
        moves() {
          const mark = this.el.querySelector("[data-spy-mark]");
          return Number.parseFloat(getComputedStyle(mark).transitionDuration) > 0;
        },

        press(e) {
          const link = e.target.closest("[data-spy]");
          if (!link || e.ctrlKey || e.metaKey || e.shiftKey || !this.box) return;
          if (!document.getElementById(link.dataset.spy)) return;
          this.pressed = link.dataset.spy;
          this.later();
          if (!("smooth" in this.el.dataset) || !this.moves()) return;
          // The browser goes there itself, so the focus and the address are right; it only
          // takes its time.
          const el = this.box === document ? document.documentElement : this.box;
          el.style.scrollBehavior = "smooth";
          clearTimeout(this.calm);
          this.calm = setTimeout(() => (el.style.scrollBehavior = ""), 1000);
        },

        tell() {
          if (!this.el.dataset.onChange) return;
          clearTimeout(this.telling);
          // Past a few sections in one go, the server hears of the last one.
          this.telling = setTimeout(() => {
            const value = { id: this.el.id, value: this.current };
            const ops = JSON.parse(this.el.dataset.onChange).map(([op, args]) =>
              op === "push" ? [op, { ...args, value: { ...args.value, ...value } }] : [op, args],
            );
            this.js().exec(JSON.stringify(ops));
          }, 150);
        },
      };
    </script>
    """
  end

  defp item({label, id}), do: %{label: label, id: to_string(id), level: 1}

  defp item(%{label: label, id: id} = item),
    do: %{label: label, id: to_string(id), level: item[:level] || 1}

  defp indent(1), do: "px-3"
  defp indent(2), do: "ps-6 pe-3"
  defp indent(_level), do: "ps-9 pe-3"

  defp to_js(nil, _target), do: nil
  defp to_js(%JS{} = js, _target), do: js
  defp to_js(event, nil), do: JS.push(event)
  defp to_js(event, target), do: JS.push(event, target: target)
end
