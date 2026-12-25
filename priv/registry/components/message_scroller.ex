defmodule MojaUI.Components.MessageScroller do
  @moduledoc """
  A scrollable list of messages that follows the newest one.

  Markup plus a colocated hook (`phx-hook=".MessageScroller"`), no UI SDK. The
  look is shadcn/ui new-york v4's `message-scroller`; the behaviour is the hook,
  driven by a LiveView `stream`:

      <.message_scroller id="chat" class="h-96">
        <.message_scroller_viewport>
          <.message_scroller_content id="chat-messages" phx-update="stream">
            <.message_scroller_item :for={{dom_id, message} <- @streams.messages} id={dom_id}>
              <.message>…</.message>
            </.message_scroller_item>
          </.message_scroller_content>
        </.message_scroller_viewport>
        <.message_scroller_button />
      </.message_scroller>

  The hook keeps three rules:

    * **Follows only while the reader is at the bottom.** New items appended
      to the content — and content that grows, a reply that streams in or an
      image that loads — pull the viewport to the end only when it is within
      `threshold` pixels of the bottom. Once the reader scrolls away, nothing
      moves the view.
    * **Keeps its place when older messages land on top.** An item marked
      `scroll_anchor` that the reader can see — else the first one they can
      see — is kept stationary as items are inserted above it, so a "load
      older" prepend never jumps the view.
    * **Shows a jump button.** While the reader is away from the bottom, every
      `message_scroller_button` with `direction="end"` fades in
      (`data-active="true"`); it scrolls to the end smoothly, or instantly
      under reduced motion. A `direction="start"` button shows while away
      from the top. The scrollbar hides during a programmatic scroll.

  With `anchor_turns`, a new item marked `scroll_anchor` starts a turn: it moves to the
  top of the view, under the last lines of what came before, and the answer grows in the
  free room below it. Once the answer fills the view, the end is followed as always. Mark
  the reader's own message: it goes to the top also when they had scrolled away. Loading
  older messages, and opening a conversation, start no turn.

  The viewport fades its bottom edge (`mask-image`) in proportion to how much
  is left to scroll, sharpening as the end comes into view — shadcn's
  `scroll-fade-b`, done by the hook so it needs no custom utility. The
  viewport starts `data-pending-scroll` (invisible); the hook reveals it once
  positioned, so a chat never flashes unscrolled.

  The content is `role="log"` with `aria-live="polite"`: new messages are
  announced by screen readers. A `marker` with `role="status"` inside it —
  "Thinking…" — is announced the same way. An answer that streams in would be
  read out piece by piece: set `announce={false}` on the content, and say
  that it is ready in a `role="status"` outside the list.

  ## Keyboard

  Pattern: none

  No keys of its own. The jump button is an ordinary `button`: `Tab` reaches
  it, `Enter` or `Space` activates it. The viewport scrolls with `PageDown`,
  `PageUp` and the arrow keys once it has focus.
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Icon, only: [icon: 1]

  @moja_ui_name "message_scroller"

  # The class strings of the shadcn/ui new-york v4 `message-scroller` registry
  # item (MIT; THIRD_PARTY_NOTICES.md). `scroll-fade-b` on the viewport is not
  # a Tailwind utility — the hook sets a `mask-image` that follows the
  # remaining scroll distance, so it works without scroll-driven animations.
  # `motion-reduce:transition-none` is added to the button (the focus recipe).
  # `overflow-anchor: none` is added to the viewport: the hook keeps the place,
  # and Chrome and Firefox would otherwise correct it a second time.

  attr :id, :string, required: true, doc: "The scroller's id; the hook needs it."

  attr :auto_scroll, :boolean,
    default: true,
    doc: "When `false`, the hook never scrolls: no follow, no jump to end on mount."

  attr :threshold, :integer,
    default: 40,
    doc: "How many pixels from the bottom still count as \"at the bottom\"."

  attr :anchor_turns, :boolean,
    default: false,
    doc: "Moves a new `scroll_anchor` item to the top of the view, with room for its answer."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "`message_scroller_viewport` and `message_scroller_button`s."

  @doc "The scroller's outer frame."
  def message_scroller(assigns) do
    ~H"""
    <div
      id={@id}
      phx-hook=".MessageScroller"
      data-slot="message-scroller"
      data-auto-scroll={if @auto_scroll, do: "true", else: "false"}
      data-threshold={@threshold}
      data-anchor-turns={@anchor_turns && "true"}
      class={
        cn([
          "group/message-scroller relative flex size-full min-h-0 flex-col overflow-hidden",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".MessageScroller">
      // The scroller follows the newest message while the reader is at the
      // bottom, keeps the anchored item in place when content changes around
      // it, and fades the viewport's bottom edge by the distance left to
      // scroll (shadcn's `scroll-fade-b` as a mask-image, no utility needed).
      const FADE_PX = 40;
      // How much of the item before a new turn stays in view above it.
      const PEEK_PX = 48;

      export default {
        mounted() {
          this.reduced = window.matchMedia("(prefers-reduced-motion: reduce)");
          this.atBottom = true;
          this.atTop = true;
          this.bind();
          this.mutations = new MutationObserver(() => this.stabilize());
          this.resizer = new ResizeObserver(() => this.stabilize());
          this.observe();
          this.resetAnchor();
          this.stabilize();
          this.settle(2);
        },

        // The list stays hidden for two frames. Nobody can scroll what they
        // cannot see, so a move away from the end in that time is the browser
        // drawing rows it had skipped (WebKit shrinks and regrows them): the
        // end is held, and the list is shown after it.
        settle(frames) {
          this.settling = frames > 0;
          if (this.settling) {
            this.frame = requestAnimationFrame(() => this.settle(frames - 1));
          } else {
            this.stabilize();
            this.reveal();
          }
        },

        reveal() {
          if (this.viewport) this.viewport.removeAttribute("data-pending-scroll");
        },

        updated() {
          this.bind();
          this.observe();
          this.stabilize();
          // The server's markup still has the attribute, so a patch puts it
          // back; without this the list would vanish on the first new message.
          if (!this.settling) this.reveal();
        },

        destroyed() {
          cancelAnimationFrame(this.frame);
          cancelAnimationFrame(this.turnFrame);
          this.mutations && this.mutations.disconnect();
          this.resizer && this.resizer.disconnect();
          this.el.removeEventListener("click", this.onClick);
          if (this.viewport) {
            this.viewport.removeEventListener("scroll", this.onScroll);
            this.viewport.removeEventListener("scrollend", this.onScrollEnd);
          }
        },

        // Finds (or re-finds, after the server re-renders) the moving parts. Either
        // may be missing: a page can draw an empty state first and the list later.
        bind() {
          const viewport = this.el.querySelector('[data-slot="message-scroller-viewport"]');
          const content = this.el.querySelector('[data-slot="message-scroller-content"]');
          if (viewport === this.viewport && content === this.content) return;

          if (this.viewport) this.viewport.removeEventListener("scroll", this.onScroll);
          if (this.viewport) this.viewport.removeEventListener("scrollend", this.onScrollEnd);

          this.viewport = viewport;
          this.content = content;
          this.autoScroll = this.el.dataset.autoScroll !== "false";
          this.threshold = Math.max(0, parseInt(this.el.dataset.threshold, 10) || 40);

          this.onScroll = () => {
            if (this.settling && this.autoScroll && this.atBottom) return this.stabilize();
            // Rows drawn for the first time can change height before the
            // resize observer hears of it, so settle that first.
            if (!this.atBottom) this.holdAnchor();
            this.resetAnchor();
            this.sync();
          };
          this.onScrollEnd = (e) => e.currentTarget.removeAttribute("data-autoscrolling");
          if (viewport) {
            viewport.addEventListener("scroll", this.onScroll, { passive: true });
            viewport.addEventListener("scrollend", this.onScrollEnd);
          }

          // What is there when the list is first seen is no new turn.
          this.turn = null;
          this.anchorTurns = this.autoScroll && this.el.dataset.anchorTurns === "true";
          if (this.anchorTurns && content) {
            this.turnsSeen = new WeakSet(this.turnItems());
            // The room below a turn is a style of the list; a patch must not take it.
            this.js().ignoreAttributes(content, ["style"]);
          }

          if (!this.onClick) {
            this.onClick = (e) => {
              const btn = e.target.closest('[data-scroller-button]');
              if (!btn || !this.el.contains(btn)) return;
              this.scrollToEdge(btn.dataset.direction === "start" ? "start" : "end");
            };
            this.el.addEventListener("click", this.onClick);
          }
        },

        observe() {
          if (!this.mutations || !this.resizer) return;
          this.mutations.disconnect();
          this.resizer.disconnect();
          if (!this.viewport || !this.content) return;
          this.mutations.observe(this.content, {
            childList: true,
            subtree: true,
            characterData: true,
          });
          this.resizer.observe(this.content);
          this.resizer.observe(this.viewport);
        },

        turnItems() {
          return this.content.querySelectorAll(":scope > [data-scroll-anchor]");
        },

        // Whether the last `scroll-anchor` item is one that was not there before.
        newTurn() {
          const items = this.turnItems();
          const last = items[items.length - 1];
          if (!last || this.turnsSeen.has(last)) return false;
          this.turnsSeen.add(last);
          this.turn = last;
          return true;
        },

        // Makes the list so tall that its end is the turn at the top of the view. An
        // answer that grows fills this room before the list becomes any longer.
        makeRoom() {
          if (this.turn && !this.turn.isConnected) this.turn = null;
          let height = "";
          if (this.turn && this.turn.previousElementSibling) {
            const top =
              this.turn.getBoundingClientRect().top - this.content.getBoundingClientRect().top;
            height = Math.round(top - PEEK_PX + this.viewport.clientHeight) + "px";
          }
          if (this.content.style.minHeight !== height) this.content.style.minHeight = height;
        },

        // The item whose place the view keeps while the reader is away from
        // the bottom: a `scroll-anchor` item they can see, else the first one
        // they can see. Never one out of sight: rows between it and the view
        // change height as they are drawn, which would move the view.
        resetAnchor() {
          if (!this.viewport || !this.content) return;
          const items = this.content.children;
          const top = this.viewport.scrollTop;
          const end = top + this.viewport.clientHeight;
          // Distance from the top of the scrolled area, whatever the rows'
          // offset parent is.
          const shift = top - this.viewport.getBoundingClientRect().top;
          const at = (item) => item.getBoundingClientRect().top + shift;

          let low = 0;
          let high = items.length;
          while (low < high) {
            const mid = (low + high) >> 1;
            if (at(items[mid]) + items[mid].offsetHeight <= top) low = mid + 1;
            else high = mid;
          }

          this.anchor = items[low] || null;
          for (let i = low; i < items.length && at(items[i]) < end; i++) {
            if (items[i].hasAttribute("data-scroll-anchor")) {
              this.anchor = items[i];
              break;
            }
          }
          this.anchorTop = this.anchor ? this.anchor.offsetTop : 0;
        },

        // Called whenever the content changes: appended items, prepended
        // items, streamed text growth, a taller image. Follows the end while
        // the reader is at the bottom; otherwise re-anchors the view.
        stabilize() {
          if (!this.viewport || !this.content) return;
          if (this.anchorTurns) {
            if (this.newTurn()) {
              this.atBottom = true;
              // The rows above it are drawn only now, and may change height.
              cancelAnimationFrame(this.turnFrame);
              this.turnFrame = requestAnimationFrame(() => {
                this.turnFrame = requestAnimationFrame(() => this.stabilize());
              });
            }
            this.makeRoom();
          }
          if (this.autoScroll && this.atBottom) {
            this.jumpToEnd();
          } else {
            this.holdAnchor();
          }
          this.resetAnchor();
          this.sync();
        },

        // Moves the view by as much as the anchor has moved. Not during a
        // jump, which a change of position would stop halfway.
        holdAnchor() {
          if (!this.anchor || !this.anchor.isConnected) return;
          if (this.viewport.hasAttribute("data-autoscrolling")) return;
          const moved = this.anchor.offsetTop - this.anchorTop;
          if (moved !== 0) this.viewport.scrollTop += moved;
        },

        jumpToEnd() {
          const vp = this.viewport;
          vp.scrollTop = vp.scrollHeight - vp.clientHeight;
        },

        scrollToEdge(direction) {
          const vp = this.viewport;
          if (!vp) return;
          const top = direction === "end" ? vp.scrollHeight - vp.clientHeight : 0;
          if (this.reduced.matches) {
            vp.scrollTop = top;
          } else {
            vp.setAttribute("data-autoscrolling", "");
            vp.scrollTo({ top, behavior: "smooth" });
          }
        },

        // Keeps the at-edge state, the jump buttons and the bottom fade in
        // step with the scroll position.
        sync() {
          const vp = this.viewport;
          if (!vp) return;
          const remaining = vp.scrollHeight - vp.scrollTop - vp.clientHeight;
          this.atBottom = remaining <= this.threshold;
          this.atTop = vp.scrollTop <= this.threshold;

          for (const btn of this.el.querySelectorAll('[data-scroller-button]')) {
            const dir = btn.dataset.direction === "start" ? "start" : "end";
            const active = dir === "end" ? !this.atBottom : !this.atTop;
            btn.dataset.active = active ? "true" : "false";
          }

          if (vp.hasAttribute("data-autoscrolling") && (this.atBottom || this.atTop)) {
            vp.removeAttribute("data-autoscrolling");
          }

          const size = Math.max(0, Math.min(remaining, FADE_PX));
          if (size > 1) {
            vp.style.maskImage =
              "linear-gradient(to bottom, black 0, black calc(100% - " + size + "px), transparent 100%)";
          } else {
            vp.style.maskImage = "none";
          }
        },
      };
    </script>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "`message_scroller_content`."

  @doc """
  The scrollable area. `data-pending-scroll` keeps it invisible until the
  hook positions it.
  """
  def message_scroller_viewport(assigns) do
    ~H"""
    <div
      data-slot="message-scroller-viewport"
      data-pending-scroll
      tabindex="0"
      class={
        cn([
          "size-full min-h-0 min-w-0 scrollbar-thin scrollbar-gutter-stable overflow-y-auto " <>
            "overscroll-contain contain-content data-autoscrolling:scrollbar-none " <>
            "[overflow-anchor:none] " <>
            "data-pending-scroll:invisible",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :id, :string,
    default: nil,
    doc: "Set when the content is a LiveView stream container (`phx-update=\"stream\"`)."

  attr :announce, :boolean,
    default: true,
    doc:
      "Whether a screen reader is told what is added. Turn it off while text streams in, " <>
        "and say in a `role=\"status\"` of your own when the answer is ready."

  attr :class, :any, default: nil

  attr :rest, :global, doc: "Spread on the list: `phx-update`, `aria-label`."

  slot :inner_block,
    required: true,
    doc: "`message_scroller_item`s."

  @doc """
  The message list: a `role="log"` column, announced politely.
  """
  def message_scroller_content(assigns) do
    ~H"""
    <div
      id={@id}
      data-slot="message-scroller-content"
      role="log"
      aria-live={if @announce, do: "polite", else: "off"}
      aria-relevant="additions text"
      class={cn(["flex h-max min-h-full flex-col gap-8", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :id, :string,
    default: nil,
    doc: "The stream's DOM id when the item lives in a `phx-update=\"stream\"` list."

  attr :scroll_anchor, :boolean,
    default: false,
    doc:
      "Marks the item the hook keeps in place, while it is in view, when " <>
        "content changes — the reader's own message, for instance. With " <>
        "`anchor_turns`, a new one moves to the top."

  attr :class, :any, default: nil
  attr :rest, :global

  slot :inner_block,
    required: true,
    doc: "A `message`, `marker` or any row of the conversation."

  @doc """
  One row of the list. Off-screen rows keep an estimated 10 rem of space so
  the scrollbar size stays stable.
  """
  def message_scroller_item(assigns) do
    ~H"""
    <div
      id={@id}
      data-slot="message-scroller-item"
      data-scroll-anchor={if @scroll_anchor, do: "true"}
      class={
        cn(["min-w-0 shrink-0 [contain-intrinsic-size:auto_10rem] [content-visibility:auto]", @class])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :direction, :string,
    default: "end",
    values: ~w(start end),
    doc: "Which edge it scrolls to: `end` (the newest message) or `start`."

  attr :variant, :string,
    default: "secondary",
    values: ~w(default secondary outline ghost link destructive),
    doc: "The `button` variant."

  attr :size, :string,
    default: "icon-sm",
    values: ~w(default xs sm lg icon icon-xs icon-sm icon-lg),
    doc: "The `button` size."

  attr :label, :string,
    default: nil,
    doc: "The accessible name. Defaults to \"Scroll to end\" or \"Scroll to start\"."

  attr :class, :any, default: nil
  attr :rest, :global, doc: "Spread on the `button`: `phx-click`, `aria-*`."

  @doc """
  A floating button that jumps to an edge; the hook fades it in with
  `data-active` while the reader is away from that edge.
  """
  def message_scroller_button(assigns) do
    label =
      assigns.label ||
        if(assigns.direction == "end",
          do: dgettext("moja_ui", "Scroll to end"),
          else: dgettext("moja_ui", "Scroll to start")
        )

    assigns =
      assigns
      |> assign(:label, label)
      |> assign(
        :classes,
        cn([
          "absolute inset-s-1/2 -translate-x-1/2 border-border bg-background text-foreground " <>
            "transition-[translate,scale,opacity,visibility] duration-200 motion-reduce:transition-none " <>
            "hover:bg-muted hover:text-foreground data-[active=false]:invisible " <>
            "data-[active=false]:pointer-events-none " <>
            "data-[active=false]:scale-95 data-[active=false]:opacity-0 " <>
            "data-[active=false]:duration-400 data-[active=false]:ease-[cubic-bezier(0.7,0,0.84,0)] " <>
            "data-[active=true]:translate-y-0 data-[active=true]:scale-100 " <>
            "data-[active=true]:opacity-100 data-[active=true]:ease-[cubic-bezier(0.23,1,0.32,1)] " <>
            "data-[direction=end]:bottom-4 " <>
            "data-[direction=end]:data-[active=false]:translate-y-full " <>
            "data-[direction=start]:top-4 " <>
            "data-[direction=start]:data-[active=false]:-translate-y-full " <>
            "rtl:translate-x-1/2 data-[direction=start]:[&_svg]:rotate-180",
          assigns.class
        ])
      )

    ~H"""
    <.button
      type="button"
      variant={@variant}
      size={@size}
      label={@label}
      class={@classes}
      data-scroller-button
      data-direction={@direction}
      data-active="false"
      {@rest}
    >
      <.icon name="arrow-down" />
    </.button>
    """
  end
end
