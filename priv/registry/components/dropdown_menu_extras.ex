defmodule MojaUI.Components.DropdownMenuExtras do
  @moduledoc """
  Checkbox items, radio items and sub-menus for `MojaUI.Components.DropdownMenu`.

  Class C: UI SDK's menu (`import "moja_ui/menu_extras"`, which loads the same
  `menu` module as the dropdown menu and adds the two small pieces below).
  Strategy: ignore, because these parts live inside `dropdown_menu/1`'s wrapper.
  They are separate function components so `dropdown_menu.ex` stays as it is.
  `dropdown_menu_shortcut/1` is not repeated here: it already is in
  `MojaUI.Components.DropdownMenu`.

      <.dropdown_menu id="view" {dropdown_menu_state(checked: %{"ruler" => @ruler})}>
        <.dropdown_menu_trigger>
          <.button variant="outline">View</.button>
        </.dropdown_menu_trigger>
        <.dropdown_menu_content class="w-56">
          <.dropdown_menu_checkbox_item value="ruler" checked={@ruler} on_change="toggle">
            Show ruler
          </.dropdown_menu_checkbox_item>
          <.dropdown_menu_separator />
          <.dropdown_menu_radio_group name="theme" value="system" on_change="theme">
            <.dropdown_menu_radio_item value="light">Light</.dropdown_menu_radio_item>
            <.dropdown_menu_radio_item value="dark">Dark</.dropdown_menu_radio_item>
            <.dropdown_menu_radio_item value="system">System</.dropdown_menu_radio_item>
          </.dropdown_menu_radio_group>
          <.dropdown_menu_sub>
            <.dropdown_menu_sub_trigger>More</.dropdown_menu_sub_trigger>
            <.dropdown_menu_sub_content>
              <.dropdown_menu_item>Item</.dropdown_menu_item>
            </.dropdown_menu_sub_content>
          </.dropdown_menu_sub>
        </.dropdown_menu_content>
      </.dropdown_menu>

  ## What the server sees

  `on_change` takes an event name or a `%JS{}`, as everywhere in MojaUI, and
  `target` is its `phx-target`.

    * A checkbox item sends `%{"id" => menu_id, "item" => value, "checked" => boolean}`.
    * A radio group sends `%{"id" => menu_id, "group" => name, "value" => value}`.

  `id` is the logical id of the surrounding `dropdown_menu/1` (or of a
  context menu or a menubar). The menu stays open after either choice, as in
  shadcn/ui.

  ## Setting the state from the server

  A menu's inside is fixed once it has mounted, so a checked state the server
  changes later travels on the wrapper: spread `dropdown_menu_state/1` on
  `dropdown_menu/1`. The browser writes it to the items as attributes, which fire
  no event, so the server never gets its own change back. Without it, an item
  keeps whatever the user last chose (`checked` and `value` are then only the
  starting state).

  ## Keyboard

  Pattern: Menu Button

  | Key | Action |
  |---|---|
  | `ArrowDown`, `ArrowUp` | Moves between items, wrapping at the ends |
  | `Home`, `End` | Moves to the first or the last item |
  | `Enter`, `Space` | On a checkbox or radio item: toggles or chooses it and keeps the menu open |
  | `ArrowRight` | On a sub-menu item: opens the sub-menu and focuses its first item (`ArrowLeft` in right-to-left text) |
  | `ArrowLeft` | In a sub-menu: closes it and returns to its item (`ArrowRight` in right-to-left text) |
  | `Escape` | Closes the sub-menu, or the menu from the top level, and returns focus |
  | `A`–`Z`, `a`–`z` | Typeahead: moves to the next item whose name starts with the typed text |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"

  @moja_ui_name "dropdown_menu_extras"

  # These parts only ever sit inside `dropdown_menu/1`'s wrapper (`mix moja_ui.lint`).
  Module.register_attribute(__MODULE__, :moja_ui_parts_of, persist: true)
  @moja_ui_parts_of "dropdown_menu"

  # The popup box of a sub-menu: the dropdown's content box with shadcn's
  # sub-content shadow (`shadow-lg`).
  @sub_content_classes "z-50 m-0 max-h-(--available-height) min-w-[8rem] origin-(--transform-origin) " <>
                         "overflow-x-hidden overflow-y-auto rounded-md border bg-popover p-1 " <>
                         "text-popover-foreground shadow-lg transition-[opacity,scale] duration-100 " <>
                         "data-starting-style:scale-95 data-starting-style:opacity-0 " <>
                         "data-ending-style:scale-95 data-ending-style:opacity-0 " <>
                         "motion-reduce:transition-none"

  # shadcn's checkbox and radio item (focus: the accent highlight, CONVENTIONS.md "Focus").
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

  ## The state helper

  @doc """
  The attributes that carry a checked state from the server to the menu's
  items. Spread it on `dropdown_menu/1`:

      <.dropdown_menu id="view" {dropdown_menu_state(checked: %{"ruler" => @ruler}, values: %{"theme" => @theme})}>

  `checked` maps a checkbox item's `value` to `true` or `false`. `values` maps a
  radio group's `name` to its chosen value (`nil` chooses none). Items the maps
  do not name keep their own state.
  """
  @spec dropdown_menu_state(keyword() | map()) :: %{String.t() => String.t()}
  def dropdown_menu_state(opts) do
    opts = Map.new(opts)

    %{}
    |> put_state("data-moja-menu-checked", Map.get(opts, :checked), &to_bool/1)
    |> put_state("data-moja-menu-values", Map.get(opts, :values), &to_text/1)
  end

  defp put_state(attrs, _name, nil, _fun), do: attrs

  defp put_state(attrs, name, map, fun) do
    encoded =
      map |> Map.new(fn {key, value} -> {to_string(key), fun.(value)} end) |> JSON.encode!()

    Map.put(attrs, name, encoded)
  end

  defp to_bool(value), do: value in [true, "true"]
  defp to_text(nil), do: nil
  defp to_text(value), do: to_string(value)

  ## Checkbox item

  @doc """
  An item that is on or off. It toggles on a click or on `Enter`/`Space` and
  keeps the menu open.
  """
  attr :value, :string,
    required: true,
    doc: "Names the item: the `\"item\"` of `on_change` and the key in `dropdown_menu_state/1`."

  attr :checked, :boolean,
    default: false,
    doc:
      "Whether the item starts checked. Later changes from the server: `dropdown_menu_state/1`."

  attr :on_change, :any,
    default: nil,
    doc:
      ~s(Event name or `%JS{}`; receives `%{"id" => menu_id, "item" => value, "checked" => boolean}`.)

  attr :target, :any, default: nil, doc: "`phx-target` for `on_change`."
  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def dropdown_menu_checkbox_item(assigns) do
    assigns =
      assigns
      |> assign(:classes, cn([@choice_classes, assigns.class]))
      |> assign(:push, to_js(assigns.on_change, assigns.target))
      |> assign(:indicator_classes, @indicator_classes)

    ~H"""
    <ui-menu-checkbox-item
      data-slot="dropdown-menu-checkbox-item"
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

  ## Radio group and radio item

  @doc """
  A group of radio items: one of them is chosen. Put a
  `dropdown_menu_label/1` first to name the group.
  """
  attr :name, :string,
    required: true,
    doc: "Names the group: the `\"group\"` of `on_change` and the key in `dropdown_menu_state/1`."

  attr :value, :string,
    default: nil,
    doc: "The value chosen at first. Later changes from the server: `dropdown_menu_state/1`."

  attr :on_change, :any,
    default: nil,
    doc:
      ~s(Event name or `%JS{}`; receives `%{"id" => menu_id, "group" => name, "value" => value}`.)

  attr :target, :any, default: nil, doc: "`phx-target` for `on_change`."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def dropdown_menu_radio_group(assigns) do
    assigns = assign(assigns, :push, to_js(assigns.on_change, assigns.target))

    ~H"""
    <ui-menu-radio-group
      data-slot="dropdown-menu-radio-group"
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

  @doc "One choice in a `dropdown_menu_radio_group/1`."
  attr :value, :string, required: true
  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def dropdown_menu_radio_item(assigns) do
    assigns =
      assigns
      |> assign(:classes, cn([@choice_classes, assigns.class]))
      |> assign(:indicator_classes, @indicator_classes)

    ~H"""
    <ui-menu-radio-item
      data-slot="dropdown-menu-radio-item"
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

  ## Sub-menu

  @doc "A sub-menu: put a `dropdown_menu_sub_trigger/1` and a `dropdown_menu_sub_content/1` inside."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def dropdown_menu_sub(assigns) do
    ~H"""
    <ui-menu-sub data-slot="dropdown-menu-sub" class={cn(["contents", @class])} {@rest}>
      {render_slot(@inner_block)}
    </ui-menu-sub>
    """
  end

  @doc """
  The item that opens a sub-menu. It ends with a Lucide `chevron-right`
  (turned around in right-to-left text).
  """
  attr :inset, :boolean,
    default: false,
    doc: "Indents the text, to line up with items that have an icon."

  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def dropdown_menu_sub_trigger(assigns) do
    assigns = assign(assigns, :classes, cn([@sub_trigger_classes, assigns.class]))

    ~H"""
    <ui-menu-sub-trigger
      data-slot="dropdown-menu-sub-trigger"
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

  @doc """
  The popup of a sub-menu. It opens beside its item, its first item level
  with the trigger.
  """
  attr :side_offset, :integer,
    default: 0,
    doc: "The gap between the trigger and the sub-menu, in px."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def dropdown_menu_sub_content(assigns) do
    assigns = assign(assigns, :classes, cn([@sub_content_classes, assigns.class]))

    ~H"""
    <ui-menu-sub-content
      data-slot="dropdown-menu-sub-content"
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
