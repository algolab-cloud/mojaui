defmodule MojaUI.Components.Menubar do
  @moduledoc """
  A bar of menus, as in a desktop application: File, Edit, View.

  Class C: UI SDK's menubar and menu (`import "moja_ui/menubar"`, which also
  loads the `menu` module). Strategy: ignore. The bar's inside is fixed once it
  has mounted: to change its menus from the server, pass `remount_on` (see
  `menubar/1`).

      <.menubar id="app" label="Application">
        <.menubar_menu>
          <.menubar_trigger>File</.menubar_trigger>
          <.menubar_content>
            <.menubar_item on_select="new">New <.menubar_shortcut>⌘N</.menubar_shortcut></.menubar_item>
            <.menubar_separator />
            <.menubar_sub>
              <.menubar_sub_trigger>Share</.menubar_sub_trigger>
              <.menubar_sub_content>
                <.menubar_item>Email link</.menubar_item>
              </.menubar_sub_content>
            </.menubar_sub>
          </.menubar_content>
        </.menubar_menu>
        <.menubar_menu>
          <.menubar_trigger>Edit</.menubar_trigger>
          <.menubar_content>…</.menubar_content>
        </.menubar_menu>
      </.menubar>

  The bar is one tab stop. `menubar_menu/1` is a `<ui-menu>` inside the bar's
  `<ui-menubar>`, so UI SDK joins them: the arrow keys move between the
  triggers and, with a menu open, between the menus. Pointing at another
  trigger while a menu is open opens that one instead.

  An item runs `on_select` (an event name or a `%JS{}`) through `phx-click`,
  with `value` sent as `phx-value-value`. Checkbox items, radio groups and
  sub-menus send what `MojaUI.Components.DropdownMenuExtras` describes, with
  the menubar's `id`. A checked state the server changes later travels on the
  wrapper: spread `menubar_state/1` on `menubar/1`.

  The triggers keep the focus outline of every MojaUI control; an open
  menu's trigger shows shadcn's accent background.

  ## Keyboard

  Pattern: Menubar

  | Key | Action |
  |---|---|
  | `Tab` | Moves focus into the bar (one tab stop, on the trigger used last) and out of it |
  | `ArrowRight`, `ArrowLeft` | On a trigger: moves to the next or previous trigger (reversed in right-to-left text) |
  | `ArrowRight`, `ArrowLeft` | In an open menu: moves to the next or previous menu, or enters or leaves a sub-menu |
  | `Home`, `End` | On a trigger: the first or the last trigger. In a menu: the first or the last item |
  | `Enter`, `Space`, `ArrowDown` | On a trigger: opens its menu and focuses the first item |
  | `ArrowUp` | On a trigger: opens its menu and focuses the last item |
  | `ArrowDown`, `ArrowUp` | In a menu: moves between items, wrapping at the ends |
  | `A`–`Z`, `a`–`z` | Typeahead: finds a trigger, or an item in an open menu, by its name |
  | `Enter`, `Space` | In a menu: runs the focused item (a checkbox or radio item keeps the menu open) |
  | `Escape` | Closes the sub-menu, or the menu, and returns focus to its trigger |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  use Gettext, backend: MojaUI.Host.Gettext

  @moja_ui_name "menubar"

  @bar_classes "flex h-9 items-center gap-1 rounded-md border bg-background p-1 shadow-xs"

  @trigger_classes "flex items-center rounded-sm px-2 py-1 text-sm font-medium select-none " <>
                     "aria-expanded:bg-accent aria-expanded:text-accent-foreground " <>
                     "aria-disabled:pointer-events-none aria-disabled:opacity-50"

  @content_classes "z-50 m-0 max-h-(--available-height) min-w-[12rem] origin-(--transform-origin) " <>
                     "overflow-x-hidden overflow-y-auto rounded-md border bg-popover p-1 " <>
                     "text-popover-foreground shadow-md transition-[opacity,scale] duration-100 " <>
                     "data-starting-style:scale-95 data-starting-style:opacity-0 " <>
                     "data-ending-style:scale-95 data-ending-style:opacity-0 " <>
                     "motion-reduce:transition-none"

  @sub_content_classes String.replace(@content_classes, "min-w-[12rem]", "min-w-[8rem]")
                       |> String.replace("shadow-md", "shadow-lg")

  @item_classes "relative flex cursor-default items-center gap-2 rounded-sm px-2 py-1.5 text-sm " <>
                  "outline-hidden select-none data-highlighted:bg-accent data-highlighted:text-accent-foreground " <>
                  "data-disabled:pointer-events-none data-disabled:opacity-50 data-inset:ps-8 " <>
                  "data-[variant=destructive]:text-destructive " <>
                  "data-[variant=destructive]:data-highlighted:bg-destructive/10 " <>
                  "data-[variant=destructive]:data-highlighted:text-destructive " <>
                  "dark:data-[variant=destructive]:data-highlighted:bg-destructive/20 " <>
                  "[&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4 " <>
                  "[&_svg:not([class*='text-'])]:text-muted-foreground " <>
                  "data-[variant=destructive]:*:[svg]:text-destructive!"

  @choice_classes "relative flex cursor-default items-center gap-2 rounded-sm py-1.5 ps-8 pe-2 text-sm " <>
                    "outline-hidden select-none data-highlighted:bg-accent data-highlighted:text-accent-foreground " <>
                    "data-disabled:pointer-events-none data-disabled:opacity-50 " <>
                    "[&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4"

  @indicator_classes "pointer-events-none absolute start-2 flex size-3.5 items-center justify-center"

  @sub_trigger_classes "flex cursor-default items-center gap-2 rounded-sm px-2 py-1.5 text-sm outline-hidden select-none " <>
                         "data-highlighted:bg-accent data-highlighted:text-accent-foreground " <>
                         "data-open:bg-accent data-open:text-accent-foreground " <>
                         "data-disabled:pointer-events-none data-disabled:opacity-50 data-inset:ps-8 " <>
                         "[&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4 " <>
                         "[&_svg:not([class*='text-'])]:text-muted-foreground"

  ## Root

  @doc """
  The bar's root. Renders the wrapper (`MojaUI.SDK.sdk_root/1`, strategy
  `ignore`) and `<ui-menubar>`. `id` is the logical id: the wrapper's
  `data-moja-id` and the `id` sent with `on_open_change`. The wrapper's DOM id
  is `id`, or `id` with a hash when `remount_on` is set; the element is always
  `"\#{id}-bar"`.
  """
  attr :id, :string, required: true

  attr :label, :string,
    default: nil,
    doc:
      "The bar's accessible name (`aria-label`), from `dgettext`. Name it when a page has more than one."

  attr :on_open_change, :any,
    default: nil,
    doc:
      ~s(Event name or `%JS{}`; receives `%{"id" => id, "open" => boolean}` each time a menu of the bar opens or closes.)

  attr :target, :any, default: nil, doc: "`phx-target` for `on_open_change`."

  attr :remount_on, :any,
    default: nil,
    doc:
      "Any term that changes when the menus change on the server. A new value gives the " <>
        "wrapper a new id (`\"\#{id}-\" <> hash`), so LiveView mounts the bar again with the " <>
        "new menus. Leave it `nil` for a bar whose menus never change."

  attr :class, :any, default: nil, doc: "Classes of the bar itself, merged last."
  attr :rest, :global
  slot :inner_block, required: true

  def menubar(assigns) do
    assigns = assign(assigns, :bar_classes, cn([@bar_classes, assigns.class]))

    ~H"""
    <MojaUI.SDK.sdk_root
      id={@id}
      remount={@remount_on}
      strategy="ignore"
      on_open_change={@on_open_change}
      target={@target}
      data-slot="menubar-root"
      {@rest}
    >
      <ui-menubar
        data-moja-el
        id={"#{@id}-bar"}
        aria-label={@label}
        data-slot="menubar"
        class={@bar_classes}
      >
        {render_slot(@inner_block)}
      </ui-menubar>
    </MojaUI.SDK.sdk_root>
    """
  end

  @doc """
  The attributes that carry a checked state from the server to the bar's
  checkbox and radio items. Spread it on `menubar/1`. Same as
  `MojaUI.Components.DropdownMenuExtras.dropdown_menu_state/1`.
  """
  @spec menubar_state(keyword() | map()) :: %{String.t() => String.t()}
  def menubar_state(opts) do
    opts = Map.new(opts)

    %{}
    |> put_state("data-moja-menu-checked", Map.get(opts, :checked), &(&1 in [true, "true"]))
    |> put_state("data-moja-menu-values", Map.get(opts, :values), &to_text/1)
  end

  defp put_state(attrs, _name, nil, _fun), do: attrs

  defp put_state(attrs, name, map, fun) do
    encoded =
      map |> Map.new(fn {key, value} -> {to_string(key), fun.(value)} end) |> JSON.encode!()

    Map.put(attrs, name, encoded)
  end

  defp to_text(nil), do: nil
  defp to_text(value), do: to_string(value)

  ## Menu, trigger and content

  @doc "One menu of the bar: put a `menubar_trigger/1` and a `menubar_content/1` inside."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def menubar_menu(assigns) do
    ~H"""
    <ui-menu
      data-slot="menubar-menu"
      class={cn(["contents", @class])}
      pending-announcement={dgettext("moja_ui", "Loading")}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-menu>
    """
  end

  @doc "The button in the bar that opens a menu."
  attr :disabled, :boolean,
    default: false,
    doc: "Stops the menu from opening. The button stays focusable, with `aria-disabled`."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def menubar_trigger(assigns) do
    assigns = assign(assigns, :classes, cn([@trigger_classes, assigns.class]))

    ~H"""
    <ui-menu-trigger disabled={@disabled} class="contents">
      <button type="button" data-slot="menubar-trigger" class={@classes} {@rest}>
        {render_slot(@inner_block)}
      </button>
    </ui-menu-trigger>
    """
  end

  @doc """
  The popup of a menu. It sits 8 px below its trigger, 4 px to the start of it
  (shadcn's `sideOffset` and `alignOffset`), at least 12rem wide.
  """
  attr :align, :string, default: "start", values: ~w(start center end)
  attr :side, :string, default: "bottom", values: ~w(top right bottom left)
  attr :side_offset, :integer, default: 8, doc: "The gap between the trigger and the menu, in px."
  attr :align_offset, :integer, default: -4, doc: "The shift along the trigger, in px."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def menubar_content(assigns) do
    assigns = assign(assigns, :classes, cn([@content_classes, assigns.class]))

    ~H"""
    <ui-menu-content
      hidden
      data-slot="menubar-content"
      side={@side}
      align={@align}
      side-offset={@side_offset}
      align-offset={@align_offset}
      class={@classes}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-menu-content>
    """
  end

  ## Items

  @doc """
  One action. `on_select` runs on a click or on `Enter`/`Space`, with `value`
  as `phx-value-value`. With `navigate`, `patch` or `href` the item is a link,
  as on `Phoenix.Component.link/1`.
  """
  attr :on_select, :any,
    default: nil,
    doc: ~s(Event name or `%JS{}`, sent through `phx-click`; receives `%{"value" => value}`.)

  attr :value, :any, default: nil, doc: "Sent with `on_select` as `phx-value-value`."
  attr :target, :any, default: nil, doc: "`phx-target` for `on_select`."
  attr :variant, :string, default: "default", values: ~w(default destructive)
  attr :disabled, :boolean, default: false

  attr :inset, :boolean,
    default: false,
    doc: "Indents the text, to line up with items that have an icon."

  attr :navigate, :string, default: nil
  attr :patch, :string, default: nil
  attr :href, :any, default: nil
  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(method download target rel replace)
  slot :inner_block, required: true

  def menubar_item(assigns) do
    assigns =
      assigns
      |> assign(:value, if(is_nil(assigns.value), do: nil, else: to_string(assigns.value)))
      |> assign(:classes, cn([@item_classes, assigns.class]))
      |> assign(:link?, not is_nil(assigns.navigate || assigns.patch || assigns.href))

    ~H"""
    <ui-menu-item
      :if={@link?}
      as-child
      value={@value}
      disabled={@disabled}
      class="contents"
    >
      <.link
        navigate={@navigate}
        patch={@patch}
        href={@href}
        data-slot="menubar-item"
        data-variant={@variant}
        data-inset={@inset}
        class={@classes}
        phx-click={@on_select}
        phx-value-value={@on_select && @value}
        phx-target={@on_select && @target}
        {@rest}
      >
        {render_slot(@inner_block)}
      </.link>
    </ui-menu-item>
    <ui-menu-item
      :if={!@link?}
      data-slot="menubar-item"
      data-variant={@variant}
      data-inset={@inset}
      value={@value}
      disabled={@disabled}
      class={@classes}
      phx-click={@on_select}
      phx-value-value={@on_select && @value}
      phx-target={@on_select && @target}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-menu-item>
    """
  end

  @doc """
  An item that is on or off. It toggles on a click or on `Enter`/`Space` and
  keeps the menu open. Sends `%{"id" => menu_id, "item" => value, "checked" => boolean}`.
  """
  attr :value, :string,
    required: true,
    doc: "Names the item: the `\"item\"` of `on_change` and the key in `menubar_state/1`."

  attr :checked, :boolean,
    default: false,
    doc: "Whether the item starts checked. Later changes from the server: `menubar_state/1`."

  attr :on_change, :any, default: nil, doc: "Event name or `%JS{}`."
  attr :target, :any, default: nil, doc: "`phx-target` for `on_change`."
  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def menubar_checkbox_item(assigns) do
    assigns =
      assigns
      |> assign(:classes, cn([@choice_classes, assigns.class]))
      |> assign(:push, to_js(assigns.on_change, assigns.target))
      |> assign(:indicator_classes, @indicator_classes)

    ~H"""
    <ui-menu-checkbox-item
      data-slot="menubar-checkbox-item"
      value={@value}
      default-checked={@checked}
      disabled={@disabled}
      class={@classes}
      data-moja-on-change={@push}
      {@rest}
    >
      <span class={@indicator_classes}>
        <ui-menu-item-indicator>
          <MojaUI.Components.Icon.icon name="check" class="size-4" />
        </ui-menu-item-indicator>
      </span>
      {render_slot(@inner_block)}
    </ui-menu-checkbox-item>
    """
  end

  @doc """
  A group of radio items: one of them is chosen. Sends
  `%{"id" => menu_id, "group" => name, "value" => value}`.
  """
  attr :name, :string,
    required: true,
    doc: "Names the group: the `\"group\"` of `on_change` and the key in `menubar_state/1`."

  attr :value, :string,
    default: nil,
    doc: "The value chosen at first. Later changes from the server: `menubar_state/1`."

  attr :on_change, :any, default: nil, doc: "Event name or `%JS{}`."
  attr :target, :any, default: nil, doc: "`phx-target` for `on_change`."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def menubar_radio_group(assigns) do
    assigns = assign(assigns, :push, to_js(assigns.on_change, assigns.target))

    ~H"""
    <ui-menu-radio-group
      data-slot="menubar-radio-group"
      data-moja-group={@name}
      default-value={@value}
      class={cn(["block", @class])}
      data-moja-on-change={@push}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-menu-radio-group>
    """
  end

  @doc "One choice in a `menubar_radio_group/1`."
  attr :value, :string, required: true
  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def menubar_radio_item(assigns) do
    assigns =
      assigns
      |> assign(:classes, cn([@choice_classes, assigns.class]))
      |> assign(:indicator_classes, @indicator_classes)

    ~H"""
    <ui-menu-radio-item
      data-slot="menubar-radio-item"
      value={@value}
      disabled={@disabled}
      class={@classes}
      {@rest}
    >
      <span class={@indicator_classes}>
        <ui-menu-item-indicator>
          <MojaUI.Components.Icon.icon name="circle" class="size-2 fill-current" />
        </ui-menu-item-indicator>
      </span>
      {render_slot(@inner_block)}
    </ui-menu-radio-item>
    """
  end

  @doc "A heading inside the menu."
  attr :inset, :boolean, default: false
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def menubar_label(assigns) do
    ~H"""
    <ui-menu-group-label
      data-slot="menubar-label"
      data-inset={@inset}
      class={cn(["block px-2 py-1.5 text-sm font-medium data-inset:ps-8", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-menu-group-label>
    """
  end

  @doc "A line between groups of items. It takes no focus."
  attr :class, :any, default: nil
  attr :rest, :global

  def menubar_separator(assigns) do
    ~H"""
    <ui-menu-separator
      data-slot="menubar-separator"
      class={cn(["-mx-1 my-1 block h-px bg-border", @class])}
      {@rest}
    />
    """
  end

  @doc "A keyboard hint at the end of an item, such as `⌘S`. It is only a hint: the host owns the key."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def menubar_shortcut(assigns) do
    ~H"""
    <span
      data-slot="menubar-shortcut"
      class={cn(["ms-auto text-xs tracking-widest text-muted-foreground", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </span>
    """
  end

  @doc "A group of related items. Put a `menubar_label/1` first to name it."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def menubar_group(assigns) do
    ~H"""
    <ui-menu-group data-slot="menubar-group" class={cn(["block", @class])} {@rest}>
      {render_slot(@inner_block)}
    </ui-menu-group>
    """
  end

  ## Sub-menu

  @doc "A sub-menu: put a `menubar_sub_trigger/1` and a `menubar_sub_content/1` inside."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def menubar_sub(assigns) do
    ~H"""
    <ui-menu-sub data-slot="menubar-sub" class={cn(["contents", @class])} {@rest}>
      {render_slot(@inner_block)}
    </ui-menu-sub>
    """
  end

  @doc "The item that opens a sub-menu, ending in a Lucide `chevron-right` (turned around in right-to-left text)."
  attr :inset, :boolean, default: false
  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def menubar_sub_trigger(assigns) do
    assigns = assign(assigns, :classes, cn([@sub_trigger_classes, assigns.class]))

    ~H"""
    <ui-menu-sub-trigger
      data-slot="menubar-sub-trigger"
      data-inset={@inset}
      disabled={@disabled}
      class={@classes}
      {@rest}
    >
      {render_slot(@inner_block)}
      <MojaUI.Components.Icon.icon name="chevron-right" class="ms-auto size-4 rtl:rotate-180" />
    </ui-menu-sub-trigger>
    """
  end

  @doc "The popup of a sub-menu. It opens beside its item, its first item level with the trigger."
  attr :side_offset, :integer,
    default: 0,
    doc: "The gap between the trigger and the sub-menu, in px."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def menubar_sub_content(assigns) do
    assigns = assign(assigns, :classes, cn([@sub_content_classes, assigns.class]))

    ~H"""
    <ui-menu-sub-content
      data-slot="menubar-sub-content"
      side-offset={@side_offset}
      class={@classes}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-menu-sub-content>
    """
  end

  ## Private

  defp to_js(nil, _target), do: nil
  defp to_js(%JS{} = js, _target), do: js
  defp to_js(event, nil) when is_binary(event), do: JS.push(event)
  defp to_js(event, target) when is_binary(event), do: JS.push(event, target: target)

  defp to_js(other, _target) do
    raise ArgumentError,
          "on_change expects an event name or a %JS{}, got: #{inspect(other)}"
  end
end
