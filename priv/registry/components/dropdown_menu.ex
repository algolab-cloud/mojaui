defmodule MojaUI.Components.DropdownMenu do
  @moduledoc """
  A menu of actions opened from a button.

  Class C: UI SDK's menu (`import "moja_ui/menu"`). Strategy: ignore. The
  menu's inside is fixed once it has mounted: to change its items from the
  server, pass `remount_on` (see `dropdown_menu/1`).

  Put the parts together as in shadcn/ui:

      <.dropdown_menu id="account">
        <.dropdown_menu_trigger>
          <.button variant="outline">
            Open <.icon name="chevron-down" class="size-4 opacity-50" />
          </.button>
        </.dropdown_menu_trigger>
        <.dropdown_menu_content>
          <.dropdown_menu_label>My account</.dropdown_menu_label>
          <.dropdown_menu_item on_select="open" value="profile">Profile</.dropdown_menu_item>
          <.dropdown_menu_separator />
          <.dropdown_menu_item variant="destructive" on_select="sign_out">Log out</.dropdown_menu_item>
        </.dropdown_menu_content>
      </.dropdown_menu>

  The trigger wraps the caller's own button, like shadcn's `asChild`. A trigger
  that opens a list shows a Lucide `chevron-down` (`size-4 opacity-50`) in its
  button. With no inner block, the trigger draws an icon button with
  `ellipsis`, and then `label` is required.

  An item runs `on_select` (an event name or a `%JS{}`) through `phx-click`,
  with `value` sent as `phx-value-value`. An item with `navigate`, `patch` or
  `href` is a link. Checkbox items, radio items and sub-menus come later.

  ## Keyboard

  Pattern: Menu Button

  | Key | Action |
  |---|---|
  | `Enter`, `Space`, `ArrowDown` | Opens the menu and focuses the first item |
  | `ArrowUp` | Opens the menu and focuses the last item |
  | `ArrowDown`, `ArrowUp` | Moves between items, wrapping at the ends |
  | `Home`, `End` | Moves to the first or the last item |
  | `A`–`Z`, `a`–`z` | Typeahead: moves to the next item whose name starts with the typed text |
  | `Enter`, `Space` | Runs the focused item and closes the menu |
  | `Escape` | Closes the menu and returns focus to the button |
  | `Tab` | Closes the menu and moves focus on |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  use Gettext, backend: MojaUI.Host.Gettext

  @moja_ui_name "dropdown_menu"

  @content_classes "z-50 m-0 max-h-(--available-height) min-w-[8rem] origin-(--transform-origin) " <>
                     "overflow-x-hidden overflow-y-auto rounded-md border bg-popover p-1 " <>
                     "text-popover-foreground shadow-md transition-[opacity,scale] duration-100 " <>
                     "data-starting-style:scale-95 data-starting-style:opacity-0 " <>
                     "data-ending-style:scale-95 data-ending-style:opacity-0 " <>
                     "motion-reduce:transition-none"

  # Items show focus with shadcn's accent background, not the D7 outline:
  # `outline-hidden` and `data-highlighted:bg-accent` (CONVENTIONS.md, "Focus",
  # items inside a listbox or menu). The trigger and the list keep the outline.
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

  @icon_button_classes "inline-flex size-9 shrink-0 items-center justify-center gap-2 rounded-md " <>
                         "text-sm font-medium whitespace-nowrap transition-all " <>
                         "hover:bg-accent hover:text-accent-foreground dark:hover:bg-accent/50 " <>
                         "disabled:pointer-events-none disabled:opacity-50 " <>
                         "[&_svg]:pointer-events-none [&_svg]:shrink-0 " <>
                         "[&_svg:not([class*='size-'])]:size-4"

  ## Root

  @doc """
  The menu's root. Renders the wrapper (`MojaUI.SDK.sdk_root/1`, strategy
  `ignore`) and `<ui-menu>`. `id` is the logical id: the wrapper's
  `data-moja-id` and the `id` sent with `on_open_change`. The wrapper's DOM id
  is `id`, or `id` with a hash when `remount_on` is set; the element is always
  `"\#{id}-menu"`.
  """
  attr :id, :string, required: true

  attr :open, :boolean,
    default: false,
    doc: "Whether the menu is open. The server may open or close it."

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

  def dropdown_menu(assigns) do
    ~H"""
    <MojaUI.SDK.sdk_root
      id={@id}
      remount={@remount_on}
      strategy="ignore"
      open={@open}
      on_open_change={@on_open_change}
      target={@target}
      class={cn(["inline-block", @class])}
      data-slot="dropdown-menu"
      {@rest}
    >
      <ui-menu
        data-moja-el
        id={"#{@id}-menu"}
        class="contents"
        presentation="auto"
        pending-announcement={dgettext("moja_ui", "Loading")}
      >
        {render_slot(@inner_block)}
      </ui-menu>
    </MojaUI.SDK.sdk_root>
    """
  end

  ## Trigger

  @doc """
  The button that opens the menu. Put your own button inside it (like shadcn's
  `asChild`). With no inner block it draws an icon button with `ellipsis`,
  and `label` is required: it is the button's accessible name.
  """
  attr :label, :string,
    default: nil,
    doc: "The accessible name of the icon button drawn when there is no inner block."

  attr :disabled, :boolean, default: false, doc: "Disables the icon button."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block

  def dropdown_menu_trigger(%{inner_block: []} = assigns) do
    if blank?(assigns.label) do
      raise ArgumentError,
            "dropdown_menu_trigger with no inner block draws an icon-only button, " <>
              "so it needs a `label`: the button's accessible name, translated by the caller"
    end

    assigns = assign(assigns, :button_classes, cn([@icon_button_classes, assigns.class]))

    ~H"""
    <ui-menu-trigger data-slot="dropdown-menu-trigger" class="inline-flex" {@rest}>
      <button type="button" class={@button_classes} aria-label={@label} disabled={@disabled}>
        <MojaUI.Components.Icon.icon name="ellipsis" />
      </button>
    </ui-menu-trigger>
    """
  end

  def dropdown_menu_trigger(assigns) do
    ~H"""
    <ui-menu-trigger
      data-slot="dropdown-menu-trigger"
      class={cn(["inline-flex", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-menu-trigger>
    """
  end

  defp blank?(nil), do: true
  defp blank?(text) when is_binary(text), do: String.trim(text) == ""
  defp blank?(_), do: false

  ## Content

  @doc """
  The popup that holds the items. It sits 4 px from the trigger, its start
  edge lined up with the trigger's (`align="start"`), at least 8rem wide.
  """
  attr :align, :string, default: "start", values: ~w(start center end)
  attr :side, :string, default: "bottom", values: ~w(top right bottom left)
  attr :side_offset, :integer, default: 4, doc: "The gap between the trigger and the menu, in px."

  attr :align_offset, :integer, default: 0, doc: "Moves it along that edge, in px."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def dropdown_menu_content(assigns) do
    assigns = assign(assigns, :classes, cn([@content_classes, assigns.class]))

    ~H"""
    <ui-menu-content
      hidden
      data-slot="dropdown-menu-content"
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

  def dropdown_menu_item(assigns) do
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
        data-slot="dropdown-menu-item"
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
      data-slot="dropdown-menu-item"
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

  @doc "A heading inside the menu, such as the account name."
  attr :inset, :boolean, default: false
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def dropdown_menu_label(assigns) do
    ~H"""
    <ui-menu-group-label
      data-slot="dropdown-menu-label"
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

  def dropdown_menu_separator(assigns) do
    ~H"""
    <ui-menu-separator
      data-slot="dropdown-menu-separator"
      class={cn(["-mx-1 my-1 block h-px bg-border", @class])}
      {@rest}
    />
    """
  end

  @doc "A keyboard hint at the end of an item, such as `⌘S`. It is only a hint: the host owns the key."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def dropdown_menu_shortcut(assigns) do
    ~H"""
    <span
      data-slot="dropdown-menu-shortcut"
      class={cn(["ms-auto text-xs tracking-widest text-muted-foreground", @class])}
      {@rest}
    >
      {render_slot(@inner_block)}
    </span>
    """
  end

  @doc "A group of related items. Put a `dropdown_menu_label/1` first to name it."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def dropdown_menu_group(assigns) do
    ~H"""
    <ui-menu-group data-slot="dropdown-menu-group" class={cn(["block", @class])} {@rest}>
      {render_slot(@inner_block)}
    </ui-menu-group>
    """
  end
end
