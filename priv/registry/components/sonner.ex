defmodule MojaUI.Components.Sonner do
  @moduledoc """
  Short notices that appear in a corner of the screen and hide by themselves.

  Markup plus a colocated hook (`phx-hook=".Sonner"`), no UI SDK. Put one
  `toaster` in the app layout, where the flash used to be:

      <.toaster id="toaster" flash={@flash} />

  Toasts come from two places:

  - **The flash.** `put_flash(socket, :info, "Saved")`, and `:error`,
    `:success` and `:warning` the same way. The server renders the message and
    the hook shows it, then clears the flash with `lv:clear-flash`, so a toast
    already shown is not shown again after a live navigation. A flash set just
    before `push_navigate/2` appears on the next page.
  - **An event.** `MojaUI.Toast.push(socket, "Saved", description: "…",
    variant: "success")`, or the event itself:
    `push_event(socket, "moja:toast", %{title: "Saved", variant: "success"})`.
    The payload takes `title`, `description`, `variant` (`default`, `success`,
    `info`, `warning`, `error`, `loading`), `duration` (milliseconds, or
    `"infinity"`), `id` and `action` (`%{label: "Undo", event: "undo"}`, with
    `target`, a CSS selector inside a live component, for `phx-target`). The
    action button sends its `event` with `%{"id" => toast_id}` and closes the
    toast. A toast with the `id` of one already shown replaces it in place,
    so a `loading` toast can turn into a `success` toast.

  A toast hides after its `duration` (4 seconds unless set; a `loading` toast
  stays until it is replaced). The clock stops while the pointer is over the
  toasts or focus is inside them. At most `visible` toasts (3) show at once;
  the others wait and show as the first ones close. The region is
  `aria-live="polite"`, and `assertive` while an error toast is shown. Motion
  is off when the person asks for reduced motion.

  The look is shadcn/ui new-york v4's `sonner`: a 356 px card, `rounded-lg`,
  `bg-popover`, `shadow-lg`, 14 px between toasts, a Lucide icon per variant.
  Each toast also has a close button.

  ## Keyboard

  Pattern: none

  | Key | Action |
  |---|---|
  | `Alt + T` | Moves focus to the newest toast |
  | `Tab` | Moves between the toasts and their buttons |
  | `Escape` | Closes the focused toast and moves focus to the next one, or back to where it was |
  | `Enter`, `Space` | On the close button, closes the toast; on the action button, sends the action |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Button, only: [button_variants: 1]

  @moja_ui_name "sonner"

  @positions ~w(top-start top-center top-end bottom-start bottom-center bottom-end)
  @flash_kinds [
    {"info", "info"},
    {"success", "success"},
    {"warning", "warning"},
    {"error", "error"}
  ]

  # The region: shadcn's toaster sits 24 px from the edges (16 px on a phone).
  # `pointer-events-none` so the empty region never blocks the page; each toast
  # takes the pointer back.
  @position_classes %{
    "top-start" => "top-4 start-4 sm:top-6 sm:start-6",
    "top-center" => "top-4 start-1/2 -translate-x-1/2 rtl:translate-x-1/2 sm:top-6",
    "top-end" => "top-4 end-4 sm:top-6 sm:end-6",
    "bottom-start" => "bottom-4 start-4 sm:bottom-6 sm:start-6",
    "bottom-center" => "bottom-4 start-1/2 -translate-x-1/2 rtl:translate-x-1/2 sm:bottom-6",
    "bottom-end" => "bottom-4 end-4 sm:bottom-6 sm:end-6"
  }

  # One toast. shadcn's `sonner` sets the card with `--normal-bg: var(--popover)`,
  # `--normal-text: var(--popover-foreground)`, `--normal-border: var(--border)`
  # and `--border-radius: var(--radius)` over sonner's own CSS (16 px padding,
  # 13 px text, 6 px gap, 356 px wide). The same values as utilities, with a
  # short slide from the edge that `motion-reduce` turns off.
  @toast_class "pointer-events-auto relative flex w-full items-center gap-1.5 rounded-lg border " <>
                 "bg-popover p-4 text-[13px] text-popover-foreground shadow-lg " <>
                 "transition-[opacity,translate,scale] duration-(--motion-base) ease-enter " <>
                 "motion-reduce:transition-none " <>
                 "data-[state=opening]:translate-y-4 data-[state=opening]:opacity-0 " <>
                 "in-data-[y=top]:data-[state=opening]:-translate-y-4 " <>
                 "data-[state=closed]:scale-97 data-[state=closed]:opacity-0"

  # A filled mark: the shape in the status colour, its sign cut out of it.
  @glyph "size-4.5 stroke-popover"

  attr :id, :string, required: true, doc: "The region's id. One toaster per page."

  attr :flash, :map,
    default: %{},
    doc: "The LiveView's `@flash`. `info`, `success`, `warning` and `error` become toasts."

  attr :position, :string,
    default: "bottom-end",
    values: @positions,
    doc: "The corner or edge. `start` and `end` follow the text direction."

  attr :duration, :integer,
    default: 4000,
    doc: "How long a toast stays, in milliseconds, unless its payload sets `duration`."

  attr :visible, :integer, default: 3, doc: "How many toasts show at once. The rest wait."

  attr :label, :string,
    default: nil,
    doc: "The region's accessible name. Defaults to \"Notifications\"."

  attr :class, :any, default: nil
  attr :rest, :global, doc: "Spread on the region."

  def toaster(assigns) do
    flashes =
      Enum.flat_map(@flash_kinds, fn {kind, variant} ->
        case Phoenix.Flash.get(assigns.flash, kind) do
          msg when is_binary(msg) and msg != "" -> [{kind, variant, msg}]
          _ -> []
        end
      end)

    assigns =
      assigns
      |> assign(:flashes, flashes)
      |> assign(:flash_sig, flash_signature(flashes))
      |> assign(:y, if(String.starts_with?(assigns.position, "top"), do: "top", else: "bottom"))
      |> assign(:toast_class, @toast_class)
      |> assign(:glyph, @glyph)

    ~H"""
    <section
      id={@id}
      role="region"
      aria-label={@label || dgettext("moja_ui", "Notifications")}
      aria-live="polite"
      aria-relevant="additions text"
      aria-atomic="false"
      phx-hook=".Sonner"
      data-slot="toaster"
      data-position={@position}
      data-y={@y}
      data-duration={@duration}
      data-visible={@visible}
      data-flash-sig={@flash_sig}
      class={
        cn([
          "pointer-events-none fixed z-50 w-[356px] max-w-[calc(100vw-2rem)]",
          position_class(@position),
          @class
        ])
      }
      {@rest}
    >
      <ol
        id={"#{@id}-list"}
        phx-update="ignore"
        data-slot="toaster-list"
        class={["flex flex-col gap-[14px]", @y == "top" && "flex-col-reverse"]}
      >
      </ol>
      <div id={"#{@id}-flash"} hidden>
        <p :for={{kind, variant, msg} <- @flashes} data-flash={kind} data-variant={variant}>
          {msg}
        </p>
      </div>
      <template data-part="toast">
        <li data-slot="toast" data-state="opening" tabindex="0" class={@toast_class}>
          <span data-part="icon" class="flex shrink-0 items-center" hidden></span>
          <div class="flex min-w-0 flex-1 flex-col gap-0.5">
            <div data-slot="toast-title" class="font-medium leading-normal"></div>
            <div
              data-slot="toast-description"
              class="leading-snug text-muted-foreground"
              hidden
            >
            </div>
          </div>
          <button
            type="button"
            data-slot="toast-action"
            class={cn([button_variants(variant: "secondary", size: "xs"), "ms-auto shrink-0"])}
            hidden
          ></button>
          <button
            type="button"
            data-slot="toast-close"
            aria-label={dgettext("moja_ui", "Close")}
            class="inline-flex size-6 shrink-0 items-center justify-center rounded-sm text-muted-foreground opacity-70 transition-opacity hover:bg-accent hover:text-accent-foreground hover:opacity-100 motion-reduce:transition-none"
          >
            <.icon name="x" />
          </button>
        </li>
      </template>
      <template data-icon="success"><.icon name="circle-check" class={[@glyph, "fill-success"]} /></template>
      <template data-icon="info"><.icon name="info" class={[@glyph, "fill-info"]} /></template>
      <template data-icon="warning"><.icon name="triangle-alert" class={[@glyph, "fill-warning"]} /></template>
      <template data-icon="error"><.icon name="circle-x" class={[@glyph, "fill-destructive"]} /></template>
      <template data-icon="loading">
        <.icon name="loader-circle" class="animate-spin motion-reduce:animate-none" />
      </template>
    </section>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Sonner">
      const VARIANTS = ["default", "success", "info", "warning", "error", "loading"];
      const FLASH_VARIANTS = ["info", "success", "warning", "error"];
      const OUT_MS = 200;
      const SLIDE = { duration: 240, easing: "cubic-bezier(0.16, 1, 0.3, 1)" };

      export default {
        mounted() {
          this.list = this.el.querySelector("[data-slot=toaster-list]");
          this.template = this.el.querySelector("template[data-part=toast]");
          this.max = Math.max(1, parseInt(this.el.dataset.visible, 10) || 3);
          this.toasts = new Map();
          this.queue = [];
          this.seq = 0;
          this.hovered = false;
          this.focused = false;
          this.returnTo = null;
          this.flashSeen = new Set();
          this.reduced = window.matchMedia("(prefers-reduced-motion: reduce)");

          this.handleEvent("moja:toast", (payload) => this.show(payload || {}));
          this.handleEvent("moja:toast-dismiss", (payload) => {
            if (payload && payload.id != null) this.close(String(payload.id));
          });

          this.onClick = (e) => {
            const li = e.target.closest("[data-slot=toast]");
            if (!li) return;
            const id = li.dataset.toastId;
            if (e.target.closest("[data-slot=toast-close]")) {
              this.close(id, { refocus: li.contains(document.activeElement) });
            } else if (e.target.closest("[data-slot=toast-action]")) {
              this.runAction(id, li.contains(document.activeElement));
            }
          };
          this.onKeydown = (e) => {
            if (e.key !== "Escape") return;
            const li = e.target.closest("[data-slot=toast]");
            if (!li) return;
            e.preventDefault();
            e.stopPropagation();
            this.close(li.dataset.toastId, { refocus: true });
          };
          this.onHotkey = (e) => {
            if (!e.altKey || e.ctrlKey || e.metaKey || e.code !== "KeyT") return;
            const items = this.liveItems();
            if (items.length === 0) return;
            e.preventDefault();
            if (!this.el.contains(document.activeElement)) this.returnTo = document.activeElement;
            items[items.length - 1].focus();
          };
          this.onEnter = () => this.setHover(true);
          this.onLeave = () => this.setHover(false);
          this.onFocusIn = () => this.setFocus(true);
          this.onFocusOut = (e) => {
            if (!this.el.contains(e.relatedTarget)) this.setFocus(false);
          };

          this.list.addEventListener("click", this.onClick);
          this.list.addEventListener("keydown", this.onKeydown);
          this.list.addEventListener("mouseenter", this.onEnter);
          this.list.addEventListener("mouseleave", this.onLeave);
          this.el.addEventListener("focusin", this.onFocusIn);
          this.el.addEventListener("focusout", this.onFocusOut);
          window.addEventListener("keydown", this.onHotkey);

          this.readFlash();
        },

        updated() {
          this.readFlash();
        },

        destroyed() {
          window.removeEventListener("keydown", this.onHotkey);
          for (const rec of this.toasts.values()) clearTimeout(rec.timer);
        },

        // The flash the server rendered: show each new message once, then clear
        // it on the server so a later navigation does not carry it again.
        readFlash() {
          const present = new Set();
          this.el.querySelectorAll("[data-flash]").forEach((node) => {
            const key = node.dataset.flash;
            const title = node.textContent.trim();
            const sig = key + "\n" + title;
            present.add(sig);
            if (this.flashSeen.has(sig) || title === "") return;
            this.flashSeen.add(sig);
            const variant = FLASH_VARIANTS.includes(node.dataset.variant)
              ? node.dataset.variant
              : "default";
            this.show({ title, variant });
            this.pushEvent("lv:clear-flash", { key });
          });
          for (const sig of Array.from(this.flashSeen)) {
            if (!present.has(sig)) this.flashSeen.delete(sig);
          }
        },

        normalize(p) {
          const variant = VARIANTS.includes(p.variant) ? p.variant : "default";
          let duration = p.duration;
          if (duration === "infinity" || duration === Infinity) duration = Infinity;
          else if (typeof duration === "number" && duration > 0) duration = duration;
          else if (variant === "loading") duration = Infinity;
          else duration = parseInt(this.el.dataset.duration, 10) || 4000;
          const action =
            p.action && p.action.label && p.action.event
              ? {
                  label: String(p.action.label),
                  event: String(p.action.event),
                  target: p.action.target ? String(p.action.target) : null,
                }
              : null;
          return {
            title: p.title == null ? "" : String(p.title),
            description: p.description == null ? "" : String(p.description),
            variant,
            duration,
            action,
          };
        },

        show(payload) {
          const id = payload.id != null ? String(payload.id) : "toast-" + ++this.seq;
          const opts = this.normalize(payload);
          const rec = this.toasts.get(id);
          if (rec) {
            rec.opts = opts;
            this.fill(rec);
            this.stopTimer(rec);
            rec.remaining = opts.duration;
            this.startTimer(rec);
            this.syncLive();
            return;
          }
          const queued = this.queue.find((r) => r.id === id);
          if (queued) {
            queued.opts = opts;
            return;
          }
          const fresh = { id, opts, el: null, timer: null, remaining: opts.duration, started: 0 };
          if (this.toasts.size < this.max) this.mount(fresh);
          else this.queue.push(fresh);
        },

        mount(rec) {
          const li = this.template.content.firstElementChild.cloneNode(true);
          li.dataset.toastId = rec.id;
          rec.el = li;
          this.toasts.set(rec.id, rec);
          this.fill(rec);
          this.syncLive();
          this.slide(() => this.list.appendChild(li));
          if (this.still()) {
            li.dataset.state = "open";
          } else {
            requestAnimationFrame(() =>
              requestAnimationFrame(() => {
                if (li.dataset.state === "opening") li.dataset.state = "open";
              }),
            );
          }
          this.startTimer(rec);
        },

        still() {
          const motion = getComputedStyle(this.el).getPropertyValue("--motion").trim();
          return this.reduced.matches || motion === "0";
        },

        // Changes the list, and lets the toasts that stay glide to their new places.
        slide(change) {
          const open = this.still()
            ? []
            : this.liveItems().filter((li) => li.dataset.state === "open");
          const from = open.map((li) => li.getBoundingClientRect().top);
          change();
          open.forEach((li) => li.slideAnimation?.cancel());
          open.forEach((li, i) => {
            const by = from[i] - li.getBoundingClientRect().top;
            if (Math.abs(by) < 1) return;
            li.slideAnimation = li.animate([{ translate: `0 ${by}px` }, { translate: "0 0" }], SLIDE);
          });
        },

        fill(rec) {
          const li = rec.el;
          const { title, description, variant, action } = rec.opts;
          li.dataset.variant = variant;
          li.querySelector("[data-slot=toast-title]").textContent = title;
          const desc = li.querySelector("[data-slot=toast-description]");
          desc.textContent = description;
          desc.hidden = description === "";
          const icon = li.querySelector("[data-part=icon]");
          const tpl = this.el.querySelector('template[data-icon="' + variant + '"]');
          icon.replaceChildren(...(tpl ? [tpl.content.cloneNode(true)] : []));
          icon.hidden = !tpl;
          const button = li.querySelector("[data-slot=toast-action]");
          button.textContent = action ? action.label : "";
          button.hidden = !action;
        },

        runAction(id, refocus) {
          const rec = this.toasts.get(id);
          if (!rec || !rec.opts.action) return;
          const { event, target } = rec.opts.action;
          if (target) this.pushEventTo(target, event, { id });
          else this.pushEvent(event, { id });
          this.close(id, { refocus });
        },

        close(id, { refocus = false } = {}) {
          const queued = this.queue.findIndex((r) => r.id === id);
          if (queued >= 0) this.queue.splice(queued, 1);
          const rec = this.toasts.get(id);
          if (!rec) return;
          this.stopTimer(rec);
          this.toasts.delete(id);
          const li = rec.el;
          if (refocus) this.moveFocusFrom(li);
          li.dataset.state = "closed";
          li.removeAttribute("tabindex");
          li.setAttribute("aria-hidden", "true");
          li.querySelectorAll("button").forEach((b) => (b.disabled = true));
          if (this.still()) li.remove();
          else setTimeout(() => this.slide(() => li.remove()), OUT_MS);
          while (this.toasts.size < this.max && this.queue.length > 0) {
            this.mount(this.queue.shift());
          }
          this.syncLive();
        },

        // After a toast closes from the keyboard: the next toast, else the one
        // before, else where focus was before Alt+T.
        moveFocusFrom(li) {
          const items = this.liveItems();
          const at = items.indexOf(li);
          const next = items[at + 1] || items[at - 1];
          if (next && next !== li) {
            next.focus();
          } else if (this.returnTo && this.returnTo.isConnected && this.returnTo !== document.body) {
            this.returnTo.focus();
            this.returnTo = null;
          } else if (li.contains(document.activeElement)) {
            document.activeElement.blur();
          }
        },

        liveItems() {
          return Array.from(this.list.querySelectorAll("[data-slot=toast]")).filter(
            (li) => li.dataset.state !== "closed",
          );
        },

        syncLive() {
          let error = false;
          for (const rec of this.toasts.values()) if (rec.opts.variant === "error") error = true;
          this.el.setAttribute("aria-live", error ? "assertive" : "polite");
        },

        paused() {
          return this.hovered || this.focused;
        },

        setHover(on) {
          this.hovered = on;
          this.syncTimers();
        },

        setFocus(on) {
          this.focused = on;
          this.syncTimers();
        },

        syncTimers() {
          for (const rec of this.toasts.values()) {
            if (this.paused()) this.stopTimer(rec);
            else this.startTimer(rec);
          }
          this.el.toggleAttribute("data-paused", this.paused());
        },

        startTimer(rec) {
          if (rec.timer || this.paused() || !Number.isFinite(rec.remaining)) return;
          rec.started = Date.now();
          rec.timer = setTimeout(() => {
            rec.timer = null;
            this.close(rec.id);
          }, Math.max(0, rec.remaining));
        },

        stopTimer(rec) {
          if (!rec.timer) return;
          clearTimeout(rec.timer);
          rec.timer = null;
          rec.remaining -= Date.now() - rec.started;
        },
      };
    </script>
    """
  end

  defp position_class(position), do: Map.fetch!(@position_classes, position)

  # Changes whenever the flash does, so the hook's `updated` runs.
  defp flash_signature([]), do: nil

  defp flash_signature(flashes),
    do: flashes |> :erlang.phash2() |> Integer.to_string(36)
end
