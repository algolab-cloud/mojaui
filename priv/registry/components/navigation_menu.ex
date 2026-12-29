defmodule MojaUI.Components.NavigationMenu do
  @moduledoc """
  A row of site links, grouped into panels that open from buttons.

  Built on UI SDK's navigation menu (`import "moja_ui/navigation_menu"`). The
  links stay live, and the server can move the current page (`current`) without a
  panel closing, except with `viewport`.

      <.navigation_menu id="site-nav" label="Main">
        <.navigation_menu_list for="site-nav">
          <.navigation_menu_item for="site-nav" value="guides">
            <.navigation_menu_trigger for="site-nav" value="guides">Guides</.navigation_menu_trigger>
            <.navigation_menu_content for="site-nav" value="guides">
              <ul class="grid w-[400px] gap-2">
                <li>
                  <.navigation_menu_link for="site-nav" navigate="/docs/start">
                    Getting started
                  </.navigation_menu_link>
                </li>
              </ul>
            </.navigation_menu_content>
          </.navigation_menu_item>
          <.navigation_menu_item for="site-nav" value="docs">
            <.navigation_menu_link for="site-nav" navigate="/docs" class={navigation_menu_trigger_style()}>
              Docs
            </.navigation_menu_link>
          </.navigation_menu_item>
        </.navigation_menu_list>
      </.navigation_menu>

  This is the disclosure navigation pattern, not a menu of actions: the buttons
  show groups of ordinary links, so `navigate`, `patch` and `href` work as they
  do on `Phoenix.Component.link/1`. For a list of actions use `dropdown_menu`.

  Every part takes `for`, the `id` of its `navigation_menu`. Function components
  share no context, and UI SDK needs a stable server-rendered `id` on every
  part, so each part derives its own from it: `site-nav-list`,
  `site-nav-item-guides`, `site-nav-trigger-guides`,
  `site-nav-trigger-guides-button`, `site-nav-content-guides`. An item, its
  trigger and its content share one `value`, which also goes into those ids, so
  keep values to letters, digits, `-` and `_` (anything else becomes `-`). An
  item that is only a link needs a `value` too, for its id. A link's id comes
  from where it goes (`site-nav-link-docs-start`); give `id` when two links go
  to the same place.

  ## Where a panel opens

  By default each panel is its own box, in the top layer, placed against its
  own trigger: under it, its start edge lined up with the trigger's, 6 px away
  (`side_offset`), flipping above when there is no room. It stays where the
  server rendered it, so the links in it can be patched while it is open: that
  is what `current` needs.

  `viewport` gives shadcn's shared box instead: one box under the bar that the
  open panel is shown in, which grows or shrinks to the next panel's size as the
  person moves along the bar. UI SDK does this by moving the open panel's markup
  into the viewport, which a LiveView patch would move back, so with `viewport`
  the menu is not patched after it is mounted (`phx-update="ignore"`, as
  `dropdown_menu`). The server still sets `value`. To change what the panels
  show, such as which link is `current`, give `remount` a term that changes with
  it (`remount={@live_action}`): the menu is then mounted again, closed, and
  focus on it is lost. Change the term only while the menu is closed and its
  last panel has finished leaving (a few hundred milliseconds after the
  close): a menu mounted again while a panel is open or leaving can be left
  showing a stale panel. The viewport example waits for the close.

  `navigation_menu_indicator` is optional: a small arrow under the open trigger
  (or under the current top-level link while every panel is closed).

  ## The open panel

  - The person opens a panel by resting the pointer on its trigger, or with
    `Enter`, `Space` or a tap, and closes it with `Escape`, a press outside,
    moving focus out of the menu, or by following one of its links.
    `open_on_hover={false}` makes it open on a press only.
  - The server owns `value`, the open item's `value` (`nil`: every panel is
    closed). Changing it opens or closes a panel without an event coming back.
  - When the person opens or closes a panel, `on_change` receives
    `%{"id" => "site-nav", "value" => "guides"}`, with `nil` for `value` when
    everything closed, so the server's state can follow. Without `on_change`
    the server is not told.
  - A reconnect mounts the LiveView again, and the browser keeps what is open;
    the server's `value` takes over at the next change.
  - `MojaUI.JS.open/1` and `MojaUI.JS.close/1` are for widgets with an
    `open` state and do nothing here: use `value`.

  ## The current page

  `current` on a `navigation_menu_link` marks the link for the page being shown:
  it gets `aria-current="page"` and the accent style. Set it from the route
  (`current={@live_action == :start}`); it follows a `patch` or a `navigate`
  without the panels closing. Following a link closes the menu.

  ## Links that move

  `hover` on a `navigation_menu_link` is for a link with a title and a text in a panel:
  `lift` raises it a little, and `nudge` moves the arrow that is its last icon. The keyboard
  focus does the same.

  ## Keyboard

  Pattern: Disclosure Navigation Menu

  | Key | Action |
  |---|---|
  | `Tab` | Moves through the triggers and top-level links in order; from an open trigger, into its panel; past the panel's last link, to the next item |
  | `Shift + Tab` | Moves back; from the first link of a panel, to its trigger |
  | `Enter`, `Space` | On a trigger: opens or closes its panel and leaves focus on the trigger |
  | `ArrowRight`, `ArrowLeft` | Move focus to the next or previous top-level item. They follow `dir`: in right-to-left text `ArrowLeft` goes to the next item |
  | `ArrowDown` | On a trigger: opens its panel and moves focus to its first link |
  | `ArrowDown`, `ArrowUp` | In a panel, move between its links |
  | `Home`, `End` | Move to the first or last top-level item, or the first or last link of a panel |
  | `Escape` | Closes the panel and returns focus to its trigger |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  use Gettext, backend: MojaUI.Host.Gettext
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.SDK, only: [sdk_root: 1]

  @moja_ui_name "navigation_menu"

  # Class strings of the shadcn/ui new-york v4 `navigation-menu` registry item,
  # in order. Changed on purpose:
  # - The focus ring follows D7 (CONVENTIONS.md, "Focus"): `outline-none`,
  #   `focus-visible:ring-[3px]`, `focus-visible:ring-ring/50` and
  #   `focus-visible:outline-1` are gone. The accent background on `focus:` is
  #   the registry's and stays.
  # - Radix's `data-[state=open]` is UI SDK's `data-open` (on the trigger's
  #   button too), and `data-[active=true]` on a link is `aria-current=page`,
  #   which UI SDK writes on the link for `current`.
  # - Logical direction: `pr-2.5` is `pe-2.5`, `ml-1` is `ms-1`, `left-0` is
  #   `start-0`.
  # - Radix sizes the viewport with `--radix-navigation-menu-viewport-*`; UI SDK
  #   gives `--viewport-width` and `--viewport-height`. UI SDK places the
  #   viewport against the open trigger (a top-layer popup), so the wrapper
  #   `div` (`absolute top-full left-0 isolate z-50 flex justify-center`) is
  #   gone, and the viewport's and a panel's `mt-1.5` are `side-offset="6"`.
  # - Radix's `data-[state=…]:animate-*`, `zoom-*`, `fade-*` and
  #   `slide-*-52` classes need tw-animate-css, which mojaui does not ship. UI
  #   SDK marks the first and last frame with `data-starting-style` and
  #   `data-ending-style`, and says which way a panel moves with `data-motion`,
  #   so the same zoom, fade and 13 rem slide are plain transitions, off under
  #   reduced motion. A slide is physical, so `rtl:` turns it round.
  # - The registry's `md:absolute md:w-auto` on the content: a panel is always
  #   absolute inside the viewport (UI SDK sizes the viewport from it), and as
  #   wide as its own content.
  @root "group/navigation-menu relative flex max-w-max flex-1 items-center justify-center"

  @list "group flex flex-1 list-none items-center justify-center gap-1"

  @item "relative"

  @trigger_style "group inline-flex h-9 w-max items-center justify-center rounded-md bg-background " <>
                   "px-4 py-2 text-sm font-medium transition-[color,box-shadow] " <>
                   "hover:bg-accent hover:text-accent-foreground focus:bg-accent focus:text-accent-foreground " <>
                   "disabled:pointer-events-none disabled:opacity-50 data-disabled:pointer-events-none " <>
                   "data-disabled:opacity-50 data-open:bg-accent/50 data-open:text-accent-foreground " <>
                   "data-open:hover:bg-accent data-open:focus:bg-accent"

  @chevron "relative top-px ms-1 size-3 transition duration-(--motion-base) ease-enter group-data-open:rotate-180 motion-reduce:transition-none"

  @content "start-0 top-0 w-max p-2 pe-2.5 " <>
             "group-data-[viewport=true]/navigation-menu:absolute " <>
             "transition-[opacity,translate] duration-(--motion-base) ease-enter motion-reduce:transition-none " <>
             "data-[motion=from-end]:data-starting-style:translate-x-52 " <>
             "data-[motion=from-end]:data-starting-style:rtl:-translate-x-52 " <>
             "data-[motion=from-start]:data-starting-style:-translate-x-52 " <>
             "data-[motion=from-start]:data-starting-style:rtl:translate-x-52 " <>
             "data-[motion=to-end]:data-ending-style:translate-x-52 " <>
             "data-[motion=to-end]:data-ending-style:rtl:-translate-x-52 " <>
             "data-[motion=to-start]:data-ending-style:-translate-x-52 " <>
             "data-[motion=to-start]:data-ending-style:rtl:translate-x-52 " <>
             "data-[motion^=from-]:data-starting-style:opacity-0 " <>
             "data-[motion^=to-]:data-ending-style:opacity-0 " <>
             "group-data-[viewport=false]/navigation-menu:m-0 " <>
             "group-data-[viewport=false]/navigation-menu:origin-(--transform-origin) " <>
             "group-data-[viewport=false]/navigation-menu:overflow-hidden " <>
             "group-data-[viewport=false]/navigation-menu:rounded-md " <>
             "group-data-[viewport=false]/navigation-menu:border " <>
             "group-data-[viewport=false]/navigation-menu:bg-popover " <>
             "group-data-[viewport=false]/navigation-menu:text-popover-foreground " <>
             "group-data-[viewport=false]/navigation-menu:shadow " <>
             "group-data-[viewport=false]/navigation-menu:data-starting-style:scale-95 " <>
             "group-data-[viewport=false]/navigation-menu:data-starting-style:opacity-0 " <>
             "group-data-[viewport=false]/navigation-menu:data-ending-style:scale-95 " <>
             "group-data-[viewport=false]/navigation-menu:data-ending-style:opacity-0"

  @viewport_classes "z-50 m-0 h-(--viewport-height) w-(--viewport-width) origin-(--transform-origin) " <>
                      "overflow-hidden rounded-md border bg-popover text-popover-foreground shadow " <>
                      "transition-[width,height,scale] duration-(--motion-base) ease-enter " <>
                      "data-starting-style:scale-90 data-ending-style:scale-95 motion-reduce:transition-none"

  @link "flex flex-col gap-1 rounded-sm p-2 text-sm transition-all " <>
          "hover:bg-accent hover:text-accent-foreground focus:bg-accent focus:text-accent-foreground " <>
          "aria-[current=page]:bg-accent/50 aria-[current=page]:text-accent-foreground " <>
          "aria-[current=page]:hover:bg-accent aria-[current=page]:focus:bg-accent " <>
          "[&_svg:not([class*='size-'])]:size-4 [&_svg:not([class*='text-'])]:text-muted-foreground"

  # The movement itself is `data-hover` in `moja_ui.css`.
  @hovers ~w(none lift nudge)
  @lift "[--lift:2px] duration-(--motion-base) ease-enter hover:shadow-sm focus-visible:shadow-sm"

  # The registry's `h-1.5` strip under the bar and the 45 degree square on it.
  @indicator "absolute [left:var(--active-item-left)] top-full z-[1] flex h-1.5 w-(--active-item-width) " <>
               "items-end justify-center overflow-hidden opacity-0 transition-[opacity,left,width] " <>
               "duration-(--motion-base) ease-enter data-visible:opacity-100 motion-reduce:transition-none"

  @doc """
  The class string of a trigger, for a top-level link that sits in the bar next
  to the triggers (shadcn's `navigationMenuTriggerStyle()`).

      <.navigation_menu_link for="site-nav" navigate="/docs" class={navigation_menu_trigger_style()}>
        Docs
      </.navigation_menu_link>
  """
  def navigation_menu_trigger_style, do: @trigger_style

  ## Root

  attr :id, :string,
    required: true,
    doc: "The menu's id. Every part takes it as `for` and derives its own id from it."

  attr :value, :any,
    default: nil,
    doc:
      "The `value` of the item whose panel is open (a string or an atom). The server owns it; " <>
        "changing it opens or closes a panel and sends no event back. `nil`: all closed."

  attr :on_change, :any,
    default: nil,
    doc:
      ~s|Event name or `%JS{}`, sent when the person opens or closes a panel: `%{"id" => id, "value" => value}`, | <>
        "with `value` `nil` when everything closed."

  attr :target, :any, default: nil, doc: "`phx-target` for `on_change`."

  attr :label, :string,
    default: nil,
    doc:
      "The navigation's name for assistive technology (`aria-label`). Defaults to the " <>
        "translated word for \"Main\". Give each menu on a page its own."

  attr :viewport, :boolean,
    default: false,
    doc:
      "`false`: each panel is its own box under its trigger, and stays in place, so the server " <>
        "can keep patching it. `true`: panels open in one shared box that resizes between them " <>
        "(shadcn's default); see \"The viewport\"."

  attr :remount, :any,
    default: nil,
    doc:
      "Only with `viewport`. Any term that changes with what the panels show, such as the " <>
        "current route. A new value mounts the menu again (see \"The viewport\"); change it " <>
        "while the menu is closed. `nil`: never."

  attr :open_on_hover, :boolean,
    default: true,
    doc: "Whether resting the pointer on a trigger opens its panel. `false`: a press only."

  attr :delay, :integer,
    default: nil,
    doc: "Milliseconds the pointer rests on a trigger before its panel opens. UI SDK's own: 50."

  attr :close_delay, :integer,
    default: nil,
    doc: "Milliseconds before the panel closes once the pointer leaves. UI SDK's own: 50."

  attr :class, :any, default: nil, doc: "Merged onto the navigation element (`relative flex …`)."
  attr :rest, :global, doc: "Spread on the wrapper, which is `display: contents`."

  slot :inner_block,
    required: true,
    doc: "A `navigation_menu_list`, and optionally a `navigation_menu_indicator`."

  def navigation_menu(assigns) do
    assigns =
      assigns
      |> assign(:value, normalize(assigns.value))
      |> assign(:aria_label, assigns.label || dgettext("moja_ui", "Main"))
      |> assign(:root, @root)
      |> assign(:viewport_class, @viewport_classes)
      |> assign(:strategy, if(assigns.viewport, do: "ignore", else: "attrs"))

    ~H"""
    <.sdk_root
      id={@id}
      strategy={@strategy}
      remount={if @viewport, do: @remount}
      value={@value}
      on_change={@on_change}
      target={@target}
      class="contents"
      {@rest}
    >
      <ui-navigation-menu
        data-moja-el
        id={"#{@id}-nav"}
        aria-label={@aria_label}
        default-value={@value}
        open-on-hover={to_string(@open_on_hover)}
        delay={@delay}
        close-delay={@close_delay}
        data-viewport={to_string(@viewport)}
        class={cn([@root, @class])}
        {MojaUI.SDK.part_attrs()}
      >
        {render_slot(@inner_block)}
        <ui-navigation-menu-viewport
          :if={@viewport}
          hidden
          id={"#{@id}-viewport"}
          side="bottom"
          align="start"
          side-offset="6"
          class={@viewport_class}
          {MojaUI.SDK.part_attrs()}
        >
        </ui-navigation-menu-viewport>
      </ui-navigation-menu>
    </.sdk_root>
    """
  end

  ## List and items

  attr :for, :string,
    required: true,
    doc: "The `id` of the `navigation_menu` this part belongs to."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "The `navigation_menu_item` parts."

  def navigation_menu_list(assigns) do
    assigns = assign(assigns, :list, @list)

    ~H"""
    <ui-navigation-menu-list
      id={"#{@for}-list"}
      class={cn([@list, @class])}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-navigation-menu-list>
    """
  end

  attr :for, :string,
    required: true,
    doc: "The `id` of the `navigation_menu` this part belongs to."

  attr :value, :any,
    required: true,
    doc:
      "Names the item, for `value` and `on_change` and for the ids of its parts. A trigger and " <>
        "its content share it. An item that is only a link needs one too."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "A trigger and its content, or one link."

  def navigation_menu_item(assigns) do
    assigns =
      assigns
      |> assign(:value, normalize(assigns.value))
      |> assign(:item, @item)

    ~H"""
    <ui-navigation-menu-item
      id={"#{@for}-item-#{id_part(@value)}"}
      value={@value}
      class={cn([@item, @class])}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-navigation-menu-item>
    """
  end

  ## Trigger and content

  attr :for, :string,
    required: true,
    doc: "The `id` of the `navigation_menu` this part belongs to."

  attr :value, :any,
    required: true,
    doc: "The `value` of the `navigation_menu_item` this trigger opens."

  attr :disabled, :boolean, default: false, doc: "The trigger cannot open its panel."
  attr :class, :any, default: nil, doc: "Merged onto the trigger's button."
  attr :rest, :global, doc: "Spread on the trigger's button."
  slot :inner_block, required: true, doc: "The button's text. The chevron follows it."

  def navigation_menu_trigger(assigns) do
    assigns =
      assigns
      |> assign(:value, normalize(assigns.value))
      |> assign(:part, "#{assigns.for}-trigger-#{id_part(assigns.value)}")
      |> assign(:style, @trigger_style)
      |> assign(:chevron, @chevron)

    ~H"""
    <ui-navigation-menu-trigger
      id={@part}
      disabled={@disabled}
      class="flex"
      {MojaUI.SDK.part_attrs()}
    >
      <button
        type="button"
        id={"#{@part}-button"}
        disabled={@disabled}
        class={cn([@style, @class])}
        {MojaUI.SDK.part_attrs()}
        {@rest}
      >
        {render_slot(@inner_block)}
        <.icon name="chevron-down" class={@chevron} />
      </button>
    </ui-navigation-menu-trigger>
    """
  end

  attr :for, :string,
    required: true,
    doc: "The `id` of the `navigation_menu` this part belongs to."

  attr :value, :any,
    required: true,
    doc: "The `value` of the `navigation_menu_item` this panel belongs to."

  attr :side_offset, :integer,
    default: 6,
    doc:
      "Pixels between the trigger and the panel (shadcn's `mt-1.5`). Without a viewport only: " <>
        "the viewport's gap is fixed at 6 px too."

  attr :class, :any, default: nil, doc: "Merged with the panel's classes; yours win (`w-96`)."
  attr :rest, :global
  slot :inner_block, required: true, doc: "The links, usually in a `ul`."

  def navigation_menu_content(assigns) do
    assigns =
      assigns
      |> assign(:value, normalize(assigns.value))
      |> assign(:content, @content)

    ~H"""
    <ui-navigation-menu-content
      hidden
      id={"#{@for}-content-#{id_part(@value)}"}
      side="bottom"
      align="start"
      side-offset={@side_offset}
      class={cn([@content, @class])}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-navigation-menu-content>
    """
  end

  ## Links

  attr :for, :string,
    required: true,
    doc: "The `id` of the `navigation_menu` this part belongs to."

  attr :id, :string,
    default: nil,
    doc:
      "Defaults to `\"<for>-link-<where it goes>\"`. Give each further link to the same place " <>
        "its own."

  attr :current, :boolean,
    default: false,
    doc:
      "Whether the link is for the page being shown: `aria-current=\"page\"` and the accent " <>
        "style. The server owns it."

  attr :navigate, :string, doc: "As on `Phoenix.Component.link/1`."
  attr :patch, :string, doc: "As on `Phoenix.Component.link/1`."
  attr :href, :string, doc: "As on `Phoenix.Component.link/1`."

  attr :hover, :string,
    default: "none",
    values: @hovers,
    doc: "Movement under the pointer: the link goes up a little, or its last icon moves on."

  attr :close_on_select, :boolean,
    default: nil,
    doc: "Whether following the link closes the menu. UI SDK's own: yes."

  attr :class, :any,
    default: nil,
    doc: "Merged onto the `<a>`. A top-level link passes `navigation_menu_trigger_style()`."

  attr :rest, :global, doc: "Spread on the `<a>`."
  slot :inner_block, required: true, doc: "The link's content."

  def navigation_menu_link(assigns) do
    assigns =
      assigns
      |> assign(:part, assigns.id || link_id(assigns))
      |> assign(link: @link, lift: @lift)

    ~H"""
    <ui-navigation-menu-link
      id={@part}
      current={@current}
      close-on-select={@close_on_select && "true"}
      {MojaUI.SDK.part_attrs()}
    >
      <.link
        id={"#{@part}-link"}
        navigate={assigns[:navigate]}
        patch={assigns[:patch]}
        href={assigns[:href]}
        aria-current={@current && "page"}
        data-hover={hover(@hover)}
        class={cn([@link, @hover == "lift" && @lift, @class])}
        {MojaUI.SDK.part_attrs()}
        {@rest}
      >
        {render_slot(@inner_block)}
      </.link>
    </ui-navigation-menu-link>
    """
  end

  defp hover("none"), do: nil
  defp hover(hover) when hover in @hovers, do: hover

  defp hover(hover) do
    raise ArgumentError,
          "<.navigation_menu_link> has no hover #{inspect(hover)}; use one of #{inspect(@hovers)}"
  end

  ## Indicator

  attr :for, :string,
    required: true,
    doc: "The `id` of the `navigation_menu` this part belongs to."

  attr :follow_hover, :boolean, default: false, doc: "Follows the trigger under the pointer."
  attr :class, :any, default: nil
  attr :rest, :global

  def navigation_menu_indicator(assigns) do
    assigns = assign(assigns, :indicator, @indicator)

    ~H"""
    <ui-navigation-menu-indicator
      id={"#{@for}-indicator"}
      follow-hover={@follow_hover && "true"}
      class={cn([@indicator, @class])}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      <div class="relative top-[60%] size-2 rotate-45 rounded-tl-sm bg-border shadow-md"></div>
    </ui-navigation-menu-indicator>
    """
  end

  defp link_id(assigns) do
    where = assigns[:navigate] || assigns[:patch] || assigns[:href] || "link"
    "#{assigns.for}-link-#{id_part(where)}"
  end

  defp normalize(nil), do: nil
  defp normalize(value) when is_binary(value), do: value
  defp normalize(value) when is_atom(value) or is_number(value), do: to_string(value)

  defp id_part(value) do
    value
    |> normalize()
    |> to_string()
    |> String.replace(~r/[^A-Za-z0-9_-]+/, "-")
    |> String.trim("-")
  end
end
