defmodule MojaUI.Components.ContextMenu do
  @moduledoc """
  A menu that opens at the pointer on a right-click or a long press.

  Class C: UI SDK's menu with its context trigger (`import "moja_ui/context_menu"`,
  which loads the same `menu` module as the dropdown menu). Strategy: ignore.
  The menu's inside is fixed once it has mounted: to change its items from the
  server, pass `remount_on` (see `context_menu/1`).

      <.context_menu id="page">
        <.context_menu_trigger class="flex h-36 w-72 items-center justify-center rounded-md border border-dashed text-sm">
          Right-click here
        </.context_menu_trigger>
        <.context_menu_content class="w-52">
          <.context_menu_item on_select="back">Back</.context_menu_item>
          <.context_menu_item disabled>Forward</.context_menu_item>
          <.context_menu_separator />
          <.context_menu_checkbox_item value="bookmarks" checked on_change="toggle">
            Show bookmarks
          </.context_menu_checkbox_item>
        </.context_menu_content>
      </.context_menu>

  The trigger is an area with a tab stop (`tabindex="0"`), so a keyboard user
  can reach it and open the menu without a mouse. The menu opens where the
  pointer is, or at the area when it is opened from the keyboard. Set
  `disabled` on the trigger to leave the browser's own menu in place.

  An item runs `on_select` (an event name or a `%JS{}`) through `phx-click`,
  with `value` sent as `phx-value-value`. Checkbox items, radio groups and
  sub-menus send what `MojaUI.Components.DropdownMenuExtras` describes, with
  the context menu's `id`. A checked state the server changes later travels
  on the wrapper: spread `context_menu_state/1` on `context_menu/1`.

  ## Keyboard

  Pattern: Menu Button

  | Key | Action |
  |---|---|
  | `Shift`+`F10`, `ContextMenu` | On the focused trigger area: opens the menu and focuses the first item |
  | `ArrowDown`, `ArrowUp` | Moves between items, wrapping at the ends |
  | `Home`, `End` | Moves to the first or the last item |
  | `A`–`Z`, `a`–`z` | Typeahead: moves to the next item whose name starts with the typed text |
  | `Enter`, `Space` | Runs the focused item (a checkbox or radio item keeps the menu open) |
  | `ArrowRight` | On a sub-menu item: opens the sub-menu (`ArrowLeft` in right-to-left text) |
  | `ArrowLeft` | In a sub-menu: closes it and returns to its item (`ArrowRight` in right-to-left text) |
  | `Escape` | Closes the sub-menu, or the menu, and returns focus to the trigger area |
  | `Tab` | Closes the menu and moves focus on |

  With a mouse, a right-click opens the menu (a second right-click moves it).
  On a touch screen, a long press does.
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  use Gettext, backend: MojaUI.Host.Gettext

  @moja_ui_name "context_menu"

  @content_classes "z-50 m-0 max-h-(--available-height) min-w-[8rem] origin-(--transform-origin) " <>
                     "overflow-x-hidden overflow-y-auto rounded-md border bg-popover p-1 " <>
                     "text-popover-foreground shadow-md transition-[opacity,scale] duration-100 " <>
                     "data-starting-style:scale-95 data-starting-style:opacity-0 " <>
                     "data-ending-style:scale-95 data-ending-style:opacity-0 " <>
                     "motion-reduce:transition-none"

  @sub_content_classes String.replace(@content_classes, "shadow-md", "shadow-lg")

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
  The menu's root. Renders the wrapper (`MojaUI.SDK.sdk_root/1`, strategy
  `ignore`) and `<ui-menu>`. `id` is the logical id: the wrapper's
  `data-moja-id` and the `id` sent with `on_open_change`. The wrapper's DOM id
  is `id`, or `id` with a hash when `remount_on` is set; the element is always
  `"\#{id}-menu"`.
  """
  attr :id, :string, required: true

  attr :on_open_change, :any,
    default: nil,
    doc: ~s(Event name or `%JS{}`; receives `%{"id" => id, "open" => boolean}`.)

  attr :target, :any, default: nil, doc: "`phx-target` for `on_open_change`."

  attr :remount_on, :any,
    default: nil,
    doc:
      "Any term that changes when the items change on the server. A new value gives the " <>
        "wrapper a new id (`\"\#{id}-\" <> hash`), so LiveView mounts the menu again with the " <>
        "new items. Leave it `nil` for a menu whose items never change."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def context_menu(assigns) do
    ~H"""
    <MojaUI.SDK.sdk_root
      id={@id}
      remount={@remount_on}
      strategy="ignore"
      on_open_change={@on_open_change}
      target={@target}
      class={@class}
      data-slot="context-menu"
      {@rest}
    >
      <ui-menu
        data-moja-el
        id={"#{@id}-menu"}
        class="contents"
        pending-announcement={dgettext("moja_ui", "Loading")}
      >
        {render_slot(@inner_block)}
      </ui-menu>
    </MojaUI.SDK.sdk_root>
    """
  end

  @doc """
  The attributes that carry a checked state from the server to the menu's
  checkbox and radio items. Spread it on `context_menu/1`. Same as
  `MojaUI.Components.DropdownMenuExtras.dropdown_menu_state/1`.
  """
  @spec context_menu_state(keyword() | map()) :: %{String.t() => String.t()}
  def context_menu_state(opts) do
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

  ## Trigger and content

  @doc """
  The area that opens the menu on a right-click, a long press, `Shift`+`F10`
  or the context-menu key. Give it the size and look you want with `class`.
  """
  attr :disabled, :boolean,
    default: false,
    doc: "Leaves the browser's own menu in place for this area."

  attr :tabindex, :any,
    default: "0",
    doc: ~s(The area's tab stop, which lets the keyboard open the menu. `"0"` by default.)

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def context_menu_trigger(assigns) do
    ~H"""
    <ui-menu-context-trigger
      data-slot="context-menu-trigger"
      disabled={@disabled}
      tabindex={@tabindex}
      class={cn(["block", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-menu-context-trigger>
    """
  end

  @doc "The popup that holds the items, at least 8rem wide. It opens at the pointer."
  attr :side_offset, :integer,
    default: 0,
    doc: "The gap between the pointer and the menu, in px."

  attr :side, :string,
    default: "bottom",
    values: ~w(top right bottom left),
    doc: "The side of the pointer it opens on. It flips to the other side when there is no room."

  attr :align, :string,
    default: "start",
    values: ~w(start center end),
    doc: "How it lines up with the pointer. `start` and `end` follow the page's direction."

  attr :align_offset, :integer, default: 0, doc: "Moves it past the pointer, in px."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def context_menu_content(assigns) do
    assigns = assign(assigns, :classes, cn([@content_classes, assigns.class]))

    ~H"""
    <ui-menu-content
      hidden
      data-slot="context-menu-content"
      side={@side}
      align={@align}
      align-offset={@align_offset}
      side-offset={@side_offset}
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

  def context_menu_item(assigns) do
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
        data-slot="context-menu-item"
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
      data-slot="context-menu-item"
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
    doc: "Names the item: the `\"item\"` of `on_change` and the key in `context_menu_state/1`."

  attr :checked, :boolean,
    default: false,
    doc: "Whether the item starts checked. Later changes from the server: `context_menu_state/1`."

  attr :on_change, :any, default: nil, doc: "Event name or `%JS{}`."
  attr :target, :any, default: nil, doc: "`phx-target` for `on_change`."
  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def context_menu_checkbox_item(assigns) do
    assigns =
      assigns
      |> assign(:classes, cn([@choice_classes, assigns.class]))
      |> assign(:push, to_js(assigns.on_change, assigns.target))
      |> assign(:indicator_classes, @indicator_classes)

    ~H"""
    <ui-menu-checkbox-item
      data-slot="context-menu-checkbox-item"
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
    doc: "Names the group: the `\"group\"` of `on_change` and the key in `context_menu_state/1`."

  attr :value, :string,
    default: nil,
    doc: "The value chosen at first. Later changes from the server: `context_menu_state/1`."

  attr :on_change, :any, default: nil, doc: "Event name or `%JS{}`."
  attr :target, :any, default: nil, doc: "`phx-target` for `on_change`."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def context_menu_radio_group(assigns) do
    assigns = assign(assigns, :push, to_js(assigns.on_change, assigns.target))

    ~H"""
    <ui-menu-radio-group
      data-slot="context-menu-radio-group"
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

  @doc "One choice in a `context_menu_radio_group/1`."
  attr :value, :string, required: true
  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def context_menu_radio_item(assigns) do
    assigns =
      assigns
      |> assign(:classes, cn([@choice_classes, assigns.class]))
      |> assign(:indicator_classes, @indicator_classes)

    ~H"""
    <ui-menu-radio-item
      data-slot="context-menu-radio-item"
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

  def context_menu_label(assigns) do
    ~H"""
    <ui-menu-group-label
      data-slot="context-menu-label"
      data-inset={@inset}
      class={cn(["block px-2 py-1.5 text-sm font-medium text-foreground data-inset:ps-8", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-menu-group-label>
    """
  end

  @doc "A line between groups of items. It takes no focus."
  attr :class, :any, default: nil
  attr :rest, :global

  def context_menu_separator(assigns) do
    ~H"""
    <ui-menu-separator
      data-slot="context-menu-separator"
      class={cn(["-mx-1 my-1 block h-px bg-border", @class])}
      {@rest}
    />
    """
  end

  @doc "A keyboard hint at the end of an item, such as `⌘S`. It is only a hint: the host owns the key."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def context_menu_shortcut(assigns) do
    ~H"""
    <span
      data-slot="context-menu-shortcut"
      class={cn(["ms-auto text-xs tracking-widest text-muted-foreground", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </span>
    """
  end

  @doc "A group of related items. Put a `context_menu_label/1` first to name it."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def context_menu_group(assigns) do
    ~H"""
    <ui-menu-group data-slot="context-menu-group" class={cn(["block", @class])} {@rest}>
      {render_slot(@inner_block)}
    </ui-menu-group>
    """
  end

  ## Sub-menu

  @doc "A sub-menu: put a `context_menu_sub_trigger/1` and a `context_menu_sub_content/1` inside."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def context_menu_sub(assigns) do
    ~H"""
    <ui-menu-sub data-slot="context-menu-sub" class={cn(["contents", @class])} {@rest}>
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

  def context_menu_sub_trigger(assigns) do
    assigns = assign(assigns, :classes, cn([@sub_trigger_classes, assigns.class]))

    ~H"""
    <ui-menu-sub-trigger
      data-slot="context-menu-sub-trigger"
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

  def context_menu_sub_content(assigns) do
    assigns = assign(assigns, :classes, cn([@sub_content_classes, assigns.class]))

    ~H"""
    <ui-menu-sub-content
      data-slot="context-menu-sub-content"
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
