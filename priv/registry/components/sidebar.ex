defmodule MojaUI.Components.Sidebar do
  @moduledoc """
  An app's side navigation that collapses to an icon rail or off the page, and becomes a sheet on phones.

  Markup and a colocated hook (`.Sidebar`), plus `sheet` for phones.

      <.sidebar_provider>
        <.sidebar id="app-sidebar" open={@sidebar_open} collapsible="icon" :let={sb}>
          <.sidebar_header>…</.sidebar_header>
          <.sidebar_content>
            <.sidebar_group>
              <.sidebar_group_label>Platform</.sidebar_group_label>
              <.sidebar_menu>
                <.sidebar_menu_item>
                  <.sidebar_menu_button navigate="/calls" current>
                    <.icon name="phone" /><span>Calls</span>
                  </.sidebar_menu_button>
                  <.sidebar_menu_badge>3</.sidebar_menu_badge>
                </.sidebar_menu_item>
              </.sidebar_menu>
            </.sidebar_group>
          </.sidebar_content>
          <.sidebar_footer>…</.sidebar_footer>
          <.sidebar_rail />
        </.sidebar>
        <.sidebar_inset>
          <header><.sidebar_trigger for="app-sidebar" /></header>
          …
        </.sidebar_inset>
      </.sidebar_provider>

  The parts are shadcn's, one function each, with its class strings.

  ## Desktop and phone

  From the `md` breakpoint (768 px) up, the sidebar sits beside the page and
  collapses: off the page (`collapsible="offcanvas"`, the default) or to a rail
  of icons (`collapsible="icon"`). Below it, the sidebar is hidden and
  `sidebar_trigger` opens the same content in a `sheet` from the sidebar's
  side. A link pressed inside the sheet closes it.

  So the sidebar renders its content twice: once beside the page and once in
  the sheet. Its slot gets `%{mobile: boolean, suffix: "" | "-mobile"}`
  (`:let={sb}`). Anything inside that has an `id` (a `dropdown_menu`, a
  `sidebar_menu_button` with a `tooltip`) must add `sb.suffix` to it, so the two
  copies never share an id: `id={"user-menu" <> sb.suffix}`.

  ## Open, collapsed and the cookie

  - `open` is the server's state: `true` expanded, `false` collapsed. When the
    server changes it, the sidebar follows without sending an event back.
  - The person collapses or expands it with `sidebar_trigger`, `sidebar_rail`,
    `Ctrl + B` or `⌘ + B`, or `MojaUI.JS.toggle("#app-sidebar")`. That sends
    `on_open_change` with `%{"id" => "app-sidebar", "open" => false}`, and saves
    the state in the cookie `sidebar_state` for a week, as shadcn does.
  - When the hook mounts (a page load, a live navigation), a saved cookie wins
    over `open`. So the state survives a reload and a live navigation even when
    the server does not track it.
  - To render the saved state on the first paint, read the cookie into the
    session in a plug, and pass it as `open`:

        # router.ex, in the :browser pipeline after :fetch_session
        plug :sidebar_state
        defp sidebar_state(conn, _opts),
          do: put_session(conn, "sidebar_state", conn.req_cookies["sidebar_state"])

        # the LiveView
        def mount(_params, session, socket),
          do: {:ok, assign(socket, :sidebar_open, Sidebar.sidebar_open?(session))}

  ## Keyboard

  Pattern: none

  | Key | Action |
  |---|---|
  | `Ctrl + B`, `⌘ + B` | Collapses or expands the sidebar; on a phone, opens or closes the sheet |
  | `Tab` | Moves through the links and buttons in the sidebar. A sidebar collapsed off the page is skipped |
  | `Escape` | Closes the sheet on a phone and returns focus to the trigger |
  """
  use MojaUI.Component
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Button, only: [button: 1]
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Input, only: [input: 1]
  import MojaUI.Components.Separator, only: [separator: 1]
  import MojaUI.Components.Skeleton, only: [skeleton: 1]
  import MojaUI.Components.Tooltip

  import MojaUI.Components.Sheet,
    only: [sheet: 1, sheet_content: 1, sheet_header: 1, sheet_title: 1, sheet_description: 1]

  @moja_ui_name "sidebar"

  @cookie "sidebar_state"

  # Class strings of the shadcn/ui new-york v4 `sidebar` registry item, in
  # order. Changed on purpose:
  # - D7 focus: shadcn's `ring-sidebar-ring outline-hidden … focus-visible:ring-2`
  #   is gone from every part, so the 2 px outline of moja_ui.css shows.
  # - Logical direction: `side` is `start` or `end`, and `left-*`, `right-*`,
  #   `pr-*`, `border-l`, `border-r`, `text-left` are their logical forms, with
  #   `rtl:` variants that undo the translates.
  # - The desktop container moves with `inset-inline-start/end`, so its
  #   transition lists those properties in place of `left,right`.
  # - `group-data-instant:transition-none`: no slide when the hook applies the
  #   saved state on mount.
  # - Parts built on another component (`sidebar_trigger` on `button`,
  #   `sidebar_separator` on `separator`, `sidebar_input` on `input`) keep that
  #   component's `data-slot` and add `data-sidebar`, since an element cannot
  #   carry two. `sidebar_separator` adds `data-[orientation=horizontal]:w-auto!`,
  #   because `separator`'s `w-full` would otherwise beat shadcn's `w-auto`.
  # - The menu button's `group-data-[collapsible=icon]:p-2!` moved from the base
  #   into the `default` and `sm` sizes: TwMerge does not let `lg`'s `p-0!`
  #   replace it, as tailwind-merge does, so both stayed and `p-2!` won.
  # - The phone sheet's width is `w-(--sidebar-width)!` (18rem): TwMerge keeps
  #   `sheet`'s `data-[side=left]:w-3/4` beside a plain override, so the
  #   override needs `!`.

  ## Helpers

  @doc """
  Reads the saved state from cookies or a session map: `true` (expanded) unless
  it holds `"false"`. Pass `conn.req_cookies`, or the LiveView session after a
  plug copied the cookie into it (see the moduledoc).

      iex> MojaUI.Components.Sidebar.sidebar_open?(%{"sidebar_state" => "false"})
      false

      iex> MojaUI.Components.Sidebar.sidebar_open?(%{})
      true
  """
  def sidebar_open?(cookies, name \\ @cookie, default \\ true)

  def sidebar_open?(%{} = cookies, name, default) do
    case Map.get(cookies, name) do
      "true" -> true
      "false" -> false
      _ -> default
    end
  end

  def sidebar_open?(_other, _name, default), do: default

  ## Provider

  attr :style, :string,
    default: nil,
    doc: "Added after the width variables, so it can change them."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "One `sidebar` and one `sidebar_inset`."

  @doc """
  The page's frame: a flex row with the sidebar and the inset. It sets
  `--sidebar-width` (16rem) and `--sidebar-width-icon` (3rem); change them with
  `style`.
  """
  def sidebar_provider(assigns) do
    ~H"""
    <div
      data-slot="sidebar-wrapper"
      style={"--sidebar-width: 16rem; --sidebar-width-icon: 3rem;#{@style && " " <> @style}"}
      class={
        cn([
          "group/sidebar-wrapper flex min-h-svh w-full has-data-[variant=inset]:bg-sidebar",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  ## Sidebar

  attr :id, :string,
    required: true,
    doc:
      "The sidebar's id. `sidebar_trigger` takes it as `for`; the phone sheet is `<id>-mobile`."

  attr :side, :string,
    default: "start",
    values: ~w(start end),
    doc: "The edge it sits on. `start` and `end` follow the page's direction."

  attr :variant, :string, default: "sidebar", values: ~w(sidebar floating inset)

  attr :collapsible, :string,
    default: "offcanvas",
    values: ~w(offcanvas icon none),
    doc: "How it collapses: off the page, to an icon rail, or not at all (no hook, no sheet)."

  attr :open, :boolean,
    default: true,
    doc: "Expanded or collapsed. The server owns it; changing it sends no event back."

  attr :on_open_change, :any,
    default: nil,
    doc:
      ~s|Event name or `%JS{}`, sent when the person collapses or expands it: `%{"id" => id, "open" => boolean}`.|

  attr :target, :any, default: nil, doc: "`phx-target` for `on_open_change`."

  attr :cookie, :any,
    default: @cookie,
    doc: "The cookie that keeps the state, or `false` to keep none."

  attr :shortcut, :any,
    default: "b",
    doc: "The letter that toggles it with `Ctrl` or `⌘`, or `false` for none."

  attr :label, :string,
    default: nil,
    doc:
      ~s|The phone sheet's title for assistive technology. Defaults to the translated "Sidebar".|

  attr :class, :any, default: nil, doc: "Merged onto the container (shadcn's `className`)."
  attr :rest, :global, doc: "Spread on the container."

  slot :inner_block,
    required: true,
    doc: "The parts. Rendered twice; gets `%{mobile: boolean, suffix: string}`."

  def sidebar(%{collapsible: "none"} = assigns) do
    ~H"""
    <div
      id={@id}
      data-slot="sidebar"
      class={
        cn([
          "flex h-full w-(--sidebar-width) flex-col bg-sidebar text-sidebar-foreground",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block, %{mobile: false, suffix: ""})}
    </div>
    """
  end

  def sidebar(assigns) do
    assigns =
      assigns
      |> assign(:push, push_js(assigns.on_open_change, assigns.target))
      |> assign(:mobile_id, "#{assigns.id}-mobile")

    ~H"""
    <div
      id={@id}
      phx-hook=".Sidebar"
      phx-mounted={JS.ignore_attributes(["data-state", "data-collapsible", "data-instant"])}
      class="group peer hidden text-sidebar-foreground md:block"
      data-state={if @open, do: "expanded", else: "collapsed"}
      data-collapsible={if @open, do: "", else: @collapsible}
      data-collapsible-mode={@collapsible}
      data-variant={@variant}
      data-side={@side}
      data-slot="sidebar"
      data-open={to_string(@open)}
      data-cookie={@cookie || nil}
      data-shortcut={@shortcut || nil}
      data-mobile-id={@mobile_id}
      data-on-open-change={@push}
    >
      <div
        data-slot="sidebar-gap"
        class={
          cn([
            "relative w-(--sidebar-width) bg-transparent transition-[width] duration-(--motion-base) ease-enter group-data-instant:transition-none",
            "group-data-[collapsible=offcanvas]:w-0",
            if(@variant in ["floating", "inset"],
              do: "group-data-[collapsible=icon]:w-[calc(var(--sidebar-width-icon)+(--spacing(4)))]",
              else: "group-data-[collapsible=icon]:w-(--sidebar-width-icon)"
            )
          ])
        }
      >
      </div>
      <div
        id={"#{@id}-container"}
        data-slot="sidebar-container"
        class={
          cn([
            "fixed inset-y-0 z-10 hidden h-svh w-(--sidebar-width) transition-[inset-inline-start,inset-inline-end,width] duration-(--motion-base) ease-enter group-data-instant:transition-none md:flex",
            if(@side == "start",
              do: "start-0 group-data-[collapsible=offcanvas]:start-[calc(var(--sidebar-width)*-1)]",
              else: "end-0 group-data-[collapsible=offcanvas]:end-[calc(var(--sidebar-width)*-1)]"
            ),
            if(@variant in ["floating", "inset"],
              do:
                "p-2 group-data-[collapsible=icon]:w-[calc(var(--sidebar-width-icon)+(--spacing(4))+2px)]",
              else:
                "group-data-[collapsible=icon]:w-(--sidebar-width-icon) group-data-[side=start]:border-e group-data-[side=end]:border-s"
            ),
            @class
          ])
        }
        {@rest}
      >
        <div
          data-sidebar="sidebar"
          data-slot="sidebar-inner"
          class="flex h-full w-full flex-col bg-sidebar group-data-[variant=floating]:rounded-lg group-data-[variant=floating]:border group-data-[variant=floating]:border-sidebar-border group-data-[variant=floating]:shadow-sm"
        >
          {render_slot(@inner_block, %{mobile: false, suffix: ""})}
        </div>
      </div>
    </div>
    <.sheet id={@mobile_id} side={@side}>
      <.sheet_content
        for={@mobile_id}
        show_close={false}
        data-sidebar="sidebar"
        data-slot="sidebar"
        data-mobile="true"
        class="gap-0 bg-sidebar p-0 text-sidebar-foreground [--sidebar-width:18rem] data-[side=left]:w-(--sidebar-width)! data-[side=right]:w-(--sidebar-width)!"
      >
        <.sheet_header class="sr-only">
          <.sheet_title for={@mobile_id}>{@label || dgettext("moja_ui", "Sidebar")}</.sheet_title>
          <.sheet_description for={@mobile_id}>
            {dgettext("moja_ui", "Displays the mobile sidebar.")}
          </.sheet_description>
        </.sheet_header>
        <div class="flex h-full w-full flex-col">
          {render_slot(@inner_block, %{mobile: true, suffix: "-mobile"})}
        </div>
      </.sheet_content>
    </.sheet>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".Sidebar">
      // The sidebar's state lives in data-state and data-collapsible, which a
      // patch leaves alone (JS.ignore_attributes). The server's value comes in
      // data-open; the hook applies it only when it changes, so nothing is
      // echoed back.
      const MOBILE = "(max-width: 767.98px)";
      const MAX_AGE = 60 * 60 * 24 * 7;

      const readCookie = (name) => {
        for (const part of document.cookie.split(";")) {
          const [k, v] = part.trim().split("=");
          if (k === name && (v === "true" || v === "false")) return v === "true";
        }
        return null;
      };

      export default {
        mounted() {
          this.server = this.el.dataset.open === "true";
          const cookie = this.el.dataset.cookie;
          const saved = cookie ? readCookie(cookie) : null;
          this.apply(saved ?? this.server, { instant: true });

          this.commands = {
            "moja:toggle": () => this.toggle(),
            "moja:open": () => (this.mobile() ? this.sheet("moja:open") : this.set(true)),
            "moja:close": () => (this.mobile() ? this.sheet("moja:close") : this.set(false)),
          };
          this.onCommand = (e) => {
            if (e.target !== this.el) return;
            e.stopPropagation();
            this.commands[e.type]();
          };
          for (const type of Object.keys(this.commands))
            this.el.addEventListener(type, this.onCommand);

          this.onKey = (e) => {
            const key = this.el.dataset.shortcut;
            if (key && (e.metaKey || e.ctrlKey) && !e.altKey && e.key.toLowerCase() === key) {
              e.preventDefault();
              this.toggle();
            }
          };
          window.addEventListener("keydown", this.onKey);

          // A link pressed in the phone sheet closes it.
          this.onClick = (e) => {
            const content = document.getElementById(`${this.el.dataset.mobileId}-content`);
            const link = e.target.closest && e.target.closest("a[href]");
            if (link && content && content.contains(link)) this.sheet("moja:close");
          };
          document.addEventListener("click", this.onClick);

          // Growing past the breakpoint closes the sheet.
          this.mql = window.matchMedia(MOBILE);
          this.onMedia = () => {
            if (!this.mql.matches) this.sheet("moja:close");
          };
          this.mql.addEventListener("change", this.onMedia);
        },

        updated() {
          const server = this.el.dataset.open === "true";
          if (server !== this.server) {
            this.server = server;
            this.apply(server, { save: true });
          } else {
            // A remounted tooltip comes back enabled.
            this.tooltips();
          }
        },

        destroyed() {
          window.removeEventListener("keydown", this.onKey);
          document.removeEventListener("click", this.onClick);
          this.mql.removeEventListener("change", this.onMedia);
        },

        mobile() {
          return this.mql.matches;
        },

        isOpen() {
          return this.el.dataset.state === "expanded";
        },

        toggle() {
          if (this.mobile()) this.sheet("moja:toggle");
          else this.set(!this.isOpen());
        },

        // The person's change: apply, save, tell the server.
        set(open) {
          if (open === this.isOpen()) return;
          this.apply(open, { save: true });
          this.push(open);
        },

        apply(open, { save = false, instant = false } = {}) {
          const el = this.el;
          if (instant) {
            el.setAttribute("data-instant", "");
            requestAnimationFrame(() =>
              requestAnimationFrame(() => el.removeAttribute("data-instant"))
            );
          }
          el.dataset.state = open ? "expanded" : "collapsed";
          el.dataset.collapsible = open ? "" : el.dataset.collapsibleMode;
          // Off the page, its links must not take focus.
          const container = document.getElementById(`${el.id}-container`);
          if (container) container.inert = !open && el.dataset.collapsibleMode === "offcanvas";
          this.tooltips();
          const cookie = el.dataset.cookie;
          if (save && cookie)
            document.cookie = `${cookie}=${open}; path=/; max-age=${MAX_AGE}; samesite=lax`;
        },

        // Tooltips show on the icon rail only, never in the phone sheet
        // (shadcn: hidden unless collapsed and not on a phone). A disabled
        // tooltip also leaves Escape to the sheet.
        tooltips() {
          const rail = this.el.dataset.state === "collapsed";
          for (const t of this.el.querySelectorAll("ui-tooltip"))
            t.toggleAttribute("disabled", !rail);
          const sheet = document.getElementById(`${this.el.dataset.mobileId}-content`);
          if (sheet) for (const t of sheet.querySelectorAll("ui-tooltip")) t.setAttribute("disabled", "");
        },

        push(open) {
          const encoded = this.el.dataset.onOpenChange;
          if (!encoded) return;
          const payload = { id: this.el.id, open };
          const ops = JSON.parse(encoded).map(([op, args]) =>
            op === "push" ? [op, { ...args, value: { ...(args.value || {}), ...payload } }] : [op, args]
          );
          this.js().exec(JSON.stringify(ops));
        },

        sheet(command) {
          const root = document.getElementById(this.el.dataset.mobileId);
          if (root) root.dispatchEvent(new CustomEvent(command, { bubbles: true }));
        },
      };
    </script>
    """
  end

  defp push_js(nil, _target), do: nil
  defp push_js(%JS{} = js, _target), do: js
  defp push_js(event, nil) when is_binary(event), do: JS.push(event)
  defp push_js(event, target) when is_binary(event), do: JS.push(event, target: target)

  defp push_js(other, _target) do
    raise ArgumentError,
          "sidebar expects on_open_change as an event name or a %JS{}, got: #{inspect(other)}"
  end

  ## Trigger, rail, inset

  attr :for, :string, required: true, doc: "The `id` of the `sidebar` it toggles."

  attr :label, :string,
    default: nil,
    doc: ~s|Its name for assistive technology. Defaults to the translated "Toggle Sidebar".|

  attr :class, :any, default: nil
  attr :rest, :global

  @doc "A ghost icon button that collapses or expands the sidebar, or opens the sheet on a phone."
  def sidebar_trigger(assigns) do
    ~H"""
    <.button
      data-sidebar="trigger"
      variant="ghost"
      size="icon"
      label={@label || dgettext("moja_ui", "Toggle Sidebar")}
      class={cn(["size-7", @class])}
      phx-click={MojaUI.JS.toggle("##{@for}")}
      aria-controls={@for}
      {@rest}
    >
      <.icon name="panel-left" class="rtl:-scale-x-100" />
    </.button>
    """
  end

  attr :label, :string,
    default: nil,
    doc: ~s|Its name and title. Defaults to the translated "Toggle Sidebar".|

  attr :class, :any, default: nil
  attr :rest, :global

  @doc "A thin strip on the sidebar's inner edge that toggles it when pressed. It takes no focus."
  def sidebar_rail(assigns) do
    ~H"""
    <button
      type="button"
      data-sidebar="rail"
      data-slot="sidebar-rail"
      aria-label={@label || dgettext("moja_ui", "Toggle Sidebar")}
      title={@label || dgettext("moja_ui", "Toggle Sidebar")}
      tabindex="-1"
      phx-click={JS.dispatch("moja:toggle", to: {:closest, "[data-slot=sidebar]"})}
      class={
        cn([
          "absolute inset-y-0 z-20 hidden w-4 -translate-x-1/2 rtl:translate-x-1/2 transition-all ease-linear group-data-[side=start]:-end-4 group-data-[side=end]:start-0 after:absolute after:inset-y-0 after:start-1/2 after:w-[2px] hover:after:bg-sidebar-border sm:flex",
          "in-data-[side=start]:cursor-w-resize in-data-[side=end]:cursor-e-resize",
          "[[data-side=start][data-state=collapsed]_&]:cursor-e-resize [[data-side=end][data-state=collapsed]_&]:cursor-w-resize",
          "group-data-[collapsible=offcanvas]:translate-x-0 group-data-[collapsible=offcanvas]:after:start-full hover:group-data-[collapsible=offcanvas]:bg-sidebar",
          "[[data-side=start][data-collapsible=offcanvas]_&]:-end-2",
          "[[data-side=end][data-collapsible=offcanvas]_&]:-start-2",
          @class
        ])
      }
      {@rest}
    ></button>
    """
  end

  attr :tag, :string,
    default: "main",
    values: ~w(main div),
    doc: "`div` inside a page that has a `<main>` already: a page may hold only one."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  @doc "The page beside the sidebar."
  def sidebar_inset(assigns) do
    ~H"""
    <.dynamic_tag
      tag_name={@tag}
      data-slot="sidebar-inset"
      class={
        cn([
          "relative flex w-full flex-1 flex-col bg-background",
          "md:peer-data-[variant=inset]:m-2 md:peer-data-[variant=inset]:ms-0 md:peer-data-[variant=inset]:rounded-xl md:peer-data-[variant=inset]:shadow-sm md:peer-data-[variant=inset]:peer-data-[state=collapsed]:ms-2",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </.dynamic_tag>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(name value placeholder type autocomplete)

  @doc "A small search or filter field, as `input` with the sidebar's height."
  def sidebar_input(assigns) do
    ~H"""
    <.input
      data-sidebar="input"
      class={cn(["h-8 w-full bg-background shadow-none", @class])}
      {@rest}
    />
    """
  end

  ## Layout parts

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def sidebar_header(assigns) do
    ~H"""
    <div
      data-slot="sidebar-header"
      data-sidebar="header"
      class={cn(["flex flex-col gap-2 p-2", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def sidebar_footer(assigns) do
    ~H"""
    <div
      data-slot="sidebar-footer"
      data-sidebar="footer"
      class={cn(["flex flex-col gap-2 p-2", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global

  def sidebar_separator(assigns) do
    ~H"""
    <.separator
      data-sidebar="separator"
      class={cn(["mx-2 w-auto bg-sidebar-border data-[orientation=horizontal]:w-auto!", @class])}
      {@rest}
    />
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  @doc "The scrolling middle, between header and footer."
  def sidebar_content(assigns) do
    ~H"""
    <div
      data-slot="sidebar-content"
      data-sidebar="content"
      class={
        cn([
          "flex min-h-0 flex-1 flex-col gap-2 overflow-auto group-data-[collapsible=icon]:overflow-hidden",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  ## Groups

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def sidebar_group(assigns) do
    ~H"""
    <div
      data-slot="sidebar-group"
      data-sidebar="group"
      class={cn(["relative flex w-full min-w-0 flex-col p-2", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  @doc "The group's small heading. It fades out on the icon rail."
  def sidebar_group_label(assigns) do
    ~H"""
    <div
      data-slot="sidebar-group-label"
      data-sidebar="group-label"
      class={
        cn([
          "flex h-8 shrink-0 items-center rounded-md px-2 text-xs font-medium text-sidebar-foreground/70 transition-[margin,opacity] duration-(--motion-base) ease-enter [&>svg]:size-4 [&>svg]:shrink-0",
          "group-data-[collapsible=icon]:-mt-8 group-data-[collapsible=icon]:opacity-0",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :label, :string, required: true, doc: "Its name for assistive technology."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "Usually one icon."

  @doc "A small icon button at the end of a group's label row."
  def sidebar_group_action(assigns) do
    ~H"""
    <button
      type="button"
      data-slot="sidebar-group-action"
      data-sidebar="group-action"
      aria-label={@label}
      class={
        cn([
          "absolute top-3.5 end-3 flex aspect-square w-5 items-center justify-center rounded-md p-0 text-sidebar-foreground transition-transform hover:bg-sidebar-accent hover:text-sidebar-accent-foreground [&>svg]:size-4 [&>svg]:shrink-0",
          "after:absolute after:-inset-2 md:after:hidden",
          "group-data-[collapsible=icon]:hidden",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </button>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def sidebar_group_content(assigns) do
    ~H"""
    <div
      data-slot="sidebar-group-content"
      data-sidebar="group-content"
      class={cn(["w-full text-sm", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  ## Menu

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def sidebar_menu(assigns) do
    ~H"""
    <ul
      data-slot="sidebar-menu"
      data-sidebar="menu"
      class={cn(["flex w-full min-w-0 flex-col gap-1", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ul>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def sidebar_menu_item(assigns) do
    ~H"""
    <li
      data-slot="sidebar-menu-item"
      data-sidebar="menu-item"
      class={cn(["group/menu-item relative", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </li>
    """
  end

  @menu_button [
    base:
      "peer/menu-button flex w-full items-center gap-2 overflow-hidden rounded-md p-2 text-start text-sm transition-[width,height,padding] group-has-data-[sidebar=menu-action]/menu-item:pe-8 group-data-[collapsible=icon]:size-8! hover:bg-sidebar-accent hover:text-sidebar-accent-foreground active:bg-sidebar-accent active:text-sidebar-accent-foreground disabled:pointer-events-none disabled:opacity-50 aria-disabled:pointer-events-none aria-disabled:opacity-50 data-[active=true]:bg-sidebar-accent data-[active=true]:font-medium data-[active=true]:text-sidebar-accent-foreground data-[state=open]:hover:bg-sidebar-accent data-[state=open]:hover:text-sidebar-accent-foreground [&>span:last-child]:truncate [&>svg]:size-4 [&>svg]:shrink-0",
    variants: [
      variant: %{
        "default" => "hover:bg-sidebar-accent hover:text-sidebar-accent-foreground",
        "outline" =>
          "bg-background shadow-[0_0_0_1px_var(--sidebar-border)] hover:bg-sidebar-accent hover:text-sidebar-accent-foreground hover:shadow-[0_0_0_1px_var(--sidebar-accent)]"
      },
      size: %{
        "default" => "h-8 text-sm group-data-[collapsible=icon]:p-2!",
        "sm" => "h-7 text-xs group-data-[collapsible=icon]:p-2!",
        "lg" => "h-12 text-sm group-data-[collapsible=icon]:p-0!"
      }
    ],
    defaults: [variant: "default", size: "default"]
  ]

  attr :id, :string, default: nil, doc: "Required with `tooltip`. Add the slot's `suffix`."

  attr :current, :boolean,
    default: false,
    doc:
      "The item of the page being shown (shadcn's `isActive`): the accent background, and `aria-current=\"page\"` on a link."

  attr :variant, :string, default: "default", values: ~w(default outline)

  attr :size, :string,
    default: "default",
    values: ~w(default sm lg),
    doc: "`default` is 32 px high, `sm` 28 px, `lg` 48 px (two lines, an avatar)."

  attr :tooltip, :string,
    default: nil,
    doc: "Text shown beside the button on the icon rail only. Needs `id`."

  attr :navigate, :string, default: nil, doc: "Renders a link that navigates (a new LiveView)."
  attr :patch, :string, default: nil, doc: "Renders a link that patches the current LiveView."
  attr :href, :string, default: nil, doc: "Renders a plain link."
  attr :class, :any, default: nil

  attr :rest, :global,
    include: ~w(type disabled method download target rel),
    doc: "Spread on the button or link."

  slot :inner_block,
    required: true,
    doc: "An icon and a `<span>` with the text; the last `span` is truncated."

  @doc "A row of the menu: a link with `navigate`, `patch` or `href`, else a button."
  def sidebar_menu_button(assigns) do
    if assigns.tooltip && is_nil(assigns.id) do
      raise ArgumentError,
            "sidebar_menu_button with a `tooltip` needs an `id` (the tooltip's id derives from it)"
    end

    assigns =
      assigns
      |> assign(
        :classes,
        cn([variants(@menu_button, variant: assigns.variant, size: assigns.size), assigns.class])
      )
      |> assign(:link?, !!(assigns.navigate || assigns.patch || assigns.href))

    ~H"""
    <.tooltip_trigger
      :if={@tooltip}
      class="peer/menu-button flex w-full"
      data-size={@size}
      data-active={to_string(@current)}
      {tooltip_trigger_attrs(@id)}
    >
      {menu_button(assigns)}
    </.tooltip_trigger>
    <.tooltip :if={@tooltip} id={"#{@id}-tooltip"} type="description" class="absolute">
      <.tooltip_content side="right">{@tooltip}</.tooltip_content>
    </.tooltip>
    {if !@tooltip, do: menu_button(assigns)}
    """
  end

  # The tooltip's trigger wraps the button outside the tooltip and names it
  # with `for`, so the button stays a plain patched element. Inside the
  # tooltip it would sit under `phx-update="ignore"`, `current` could not
  # change, and a remount loses LiveView's skipped parts (the icon). UI SDK
  # writes the description on the button and its own attributes on the
  # trigger, which a patch must keep. The trigger is also the `peer` that the
  # row's badge and action place themselves by: they are its siblings, not the
  # button's.
  defp tooltip_trigger_attrs(id) do
    %{
      "for" => "#{id}-tooltip",
      "phx-mounted" => JS.ignore_attributes(MojaUI.SDK.ignored_attributes())
    }
  end

  defp menu_button(assigns) do
    assigns =
      assign(
        assigns,
        :keep,
        assigns.tooltip &&
          JS.ignore_attributes(["aria-describedby", "data-slot", "data-state", "data-popup-open"])
      )

    ~H"""
    <.link
      :if={@link?}
      id={@id}
      data-slot="sidebar-menu-button"
      data-sidebar="menu-button"
      data-size={@size}
      data-active={to_string(@current)}
      aria-current={@current && "page"}
      navigate={@navigate}
      patch={@patch}
      href={@href}
      class={@classes}
      phx-mounted={@keep}
      {@rest}
    >
      {render_slot(@inner_block)}
    </.link>
    <button
      :if={!@link?}
      id={@id}
      type="button"
      data-slot="sidebar-menu-button"
      data-sidebar="menu-button"
      data-size={@size}
      data-active={to_string(@current)}
      class={@classes}
      phx-mounted={@keep}
      {@rest}
    >
      {render_slot(@inner_block)}
    </button>
    """
  end

  attr :label, :string, required: true, doc: "Its name for assistive technology."

  attr :show_on_hover, :boolean,
    default: false,
    doc: "Hidden until the item is hovered or has focus (from `md` up)."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "Usually one icon."

  @doc "A small icon button at the end of a menu row, such as a menu of more actions."
  def sidebar_menu_action(assigns) do
    ~H"""
    <button
      type="button"
      data-slot="sidebar-menu-action"
      data-sidebar="menu-action"
      aria-label={@label}
      class={
        cn([
          "absolute top-1.5 end-1 flex aspect-square w-5 items-center justify-center rounded-md p-0 text-sidebar-foreground transition-transform peer-hover/menu-button:text-sidebar-accent-foreground hover:bg-sidebar-accent hover:text-sidebar-accent-foreground [&>svg]:size-4 [&>svg]:shrink-0",
          "after:absolute after:-inset-2 md:after:hidden",
          "peer-data-[size=sm]/menu-button:top-1",
          "peer-data-[size=default]/menu-button:top-1.5",
          "peer-data-[size=lg]/menu-button:top-2.5",
          "group-data-[collapsible=icon]:hidden",
          @show_on_hover &&
            "group-focus-within/menu-item:opacity-100 group-hover/menu-item:opacity-100 peer-data-[active=true]/menu-button:text-sidebar-accent-foreground data-[state=open]:opacity-100 md:opacity-0",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </button>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "A count, such as `3`."

  @doc "A count at the end of a menu row. It hides on the icon rail."
  def sidebar_menu_badge(assigns) do
    ~H"""
    <div
      data-slot="sidebar-menu-badge"
      data-sidebar="menu-badge"
      class={
        cn([
          "pointer-events-none absolute end-1 flex h-5 min-w-5 items-center justify-center rounded-sm px-1 text-xs font-medium text-sidebar-foreground tabular-nums select-none",
          "peer-hover/menu-button:text-sidebar-accent-foreground peer-data-[active=true]/menu-button:text-sidebar-accent-foreground",
          "peer-data-[size=sm]/menu-button:top-1",
          "peer-data-[size=default]/menu-button:top-1.5",
          "peer-data-[size=lg]/menu-button:top-2.5",
          "group-data-[collapsible=icon]:hidden",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </div>
    """
  end

  attr :show_icon, :boolean, default: false

  attr :width, :string,
    default: "70%",
    doc:
      "The text bar's width. shadcn picks 50 to 90 % at random; a fixed one does not move on every patch."

  attr :class, :any, default: nil
  attr :rest, :global

  @doc "A placeholder row while the menu loads."
  def sidebar_menu_skeleton(assigns) do
    ~H"""
    <div
      data-slot="sidebar-menu-skeleton"
      data-sidebar="menu-skeleton"
      class={cn(["flex h-8 items-center gap-2 rounded-md px-2", @class])}
      {@rest}
    >
      <.skeleton :if={@show_icon} class="size-4 rounded-md" data-sidebar="menu-skeleton-icon" />
      <.skeleton
        class="h-4 max-w-(--skeleton-width) flex-1"
        data-sidebar="menu-skeleton-text"
        style={"--skeleton-width: #{@width};"}
      />
    </div>
    """
  end

  ## Sub-menu

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  @doc "A nested list under a menu item, with a line on its start edge."
  def sidebar_menu_sub(assigns) do
    ~H"""
    <ul
      data-slot="sidebar-menu-sub"
      data-sidebar="menu-sub"
      class={
        cn([
          "mx-3.5 flex min-w-0 translate-x-px rtl:-translate-x-px flex-col gap-1 border-s border-sidebar-border px-2.5 py-0.5",
          "group-data-[collapsible=icon]:hidden",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </ul>
    """
  end

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def sidebar_menu_sub_item(assigns) do
    ~H"""
    <li
      data-slot="sidebar-menu-sub-item"
      data-sidebar="menu-sub-item"
      class={cn(["group/menu-sub-item relative", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </li>
    """
  end

  attr :current, :boolean, default: false, doc: "The page being shown: `aria-current=\"page\"`."
  attr :size, :string, default: "md", values: ~w(sm md)
  attr :navigate, :string, default: nil
  attr :patch, :string, default: nil
  attr :href, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(download target rel)
  slot :inner_block, required: true

  @doc "A link in a sub-menu."
  def sidebar_menu_sub_button(assigns) do
    ~H"""
    <.link
      data-slot="sidebar-menu-sub-button"
      data-sidebar="menu-sub-button"
      data-size={@size}
      data-active={to_string(@current)}
      aria-current={@current && "page"}
      navigate={@navigate}
      patch={@patch}
      href={@href}
      class={
        cn([
          "flex h-7 min-w-0 -translate-x-px rtl:translate-x-px items-center gap-2 overflow-hidden rounded-md px-2 text-sidebar-foreground hover:bg-sidebar-accent hover:text-sidebar-accent-foreground active:bg-sidebar-accent active:text-sidebar-accent-foreground disabled:pointer-events-none disabled:opacity-50 aria-disabled:pointer-events-none aria-disabled:opacity-50 [&>span:last-child]:truncate [&>svg]:size-4 [&>svg]:shrink-0 [&>svg]:text-sidebar-accent-foreground",
          "data-[active=true]:bg-sidebar-accent data-[active=true]:text-sidebar-accent-foreground",
          @size == "sm" && "text-xs",
          @size == "md" && "text-sm",
          "group-data-[collapsible=icon]:hidden",
          @class
        ])
      }
      {@rest}
    >
      {render_slot(@inner_block)}
    </.link>
    """
  end
end
