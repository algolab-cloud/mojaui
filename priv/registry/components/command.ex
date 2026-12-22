defmodule MojaUI.Components.Command do
  @moduledoc """
  A search field over a list of commands, filtered while typing — inline, or
  in a dialog as a command palette.

  Class C: UI SDK's command (`import "moja_ui/command"`). Strategy: attrs
  (`docs/decisions/M0-01-container-strategy.md`). A command has no server-owned
  `value` or `open` — the highlight and the search text belong to the person —
  so its root is a plain `data-moja-root` wrapper that carries only
  `on_select`. Everything inside stays patchable: the server can change items,
  headings and texts while the list is in use.

      <.command id="palette" on_select="run">
        <.command_input for="palette" />
        <.command_empty for="palette" />
        <.command_list for="palette">
          <.command_group for="palette" key="suggestions" heading="Suggestions">
            <.command_item for="palette" value="calendar" icon="calendar">
              Calendar
            </.command_item>
          </.command_group>
        </.command_list>
      </.command>

  Typing filters the list with a fuzzy, accent-insensitive match.
  `on_select` (an event name or a `%JS{}`) receives
  `%{"id" => id, "value" => value}` for every way a command runs: a click,
  `Enter` on the highlighted item, or the item's own `shortcut` (pressed
  anywhere while the list is in the page). A command is an action, not a form
  field: nothing submits and nothing is sent back. An item with `navigate`,
  `patch` or `href` is a link instead.

  `command_dialog` puts the same list in a modal `dialog`, opened by its
  button or by `shortcut` — `"mod+k"` is Command-K on Apple platforms and
  Control-K elsewhere. The shortcut fires even while another field has focus,
  but only with its modifier held, so plain typing never opens it. Focus
  returns to whatever had it before the dialog opened:

      <.command_dialog id="palette" shortcut="mod+k" open={@palette}
        on_open_change="palette" on_select="run">
        <:trigger>Search commands…</:trigger>
        <.command_input for="palette" autofocus />
        <.command_list for="palette">…</.command_list>
      </.command_dialog>

  Every part takes `for`, the `id` of its `command` or `command_dialog`, and
  derives its own id from it, like `dialog`'s parts do.

  ## Keyboard

  Pattern: Combobox

  | Key | Action |
  |---|---|
  | Printable characters | Filters the list |
  | `ArrowDown`, `ArrowUp` | Moves the highlight to the next or the previous command, wrapping at the ends; focus stays in the field |
  | `Home`, `End` | In the field: keeps the caret (UI SDK steps to the ends with `Control`/`Command`+`ArrowUp`/`ArrowDown`) |
  | `Enter` | Runs the highlighted command |
  | `Escape` | Clears the search text, then goes back a page; with neither, an enclosing dialog closes |
  | `Backspace` on an empty field | Goes back a page |
  | A command's `shortcut` | Runs it while the list is in the page |
  | `command_dialog`'s `shortcut` | Opens the dialog, from anywhere on the page |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.Button, only: [button_variants: 1]

  import MojaUI.Components.Dialog,
    only: [dialog_content: 1, dialog_title: 1, dialog_description: 1]

  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.SDK, only: [sdk_root: 1]

  alias Phoenix.LiveView.JS

  @moja_ui_name "command"

  # shadcn's Command box.
  @command_class "flex h-full w-full flex-col overflow-hidden rounded-md " <>
                   "bg-popover text-popover-foreground"

  # shadcn's CommandDialog gives the command taller rows and bigger icons.
  @command_dialog_class "**:data-[slot=command-input-wrapper]:h-12 " <>
                          "[&_[data-slot=command-input]]:h-12 " <>
                          "[&_[data-slot=command-input-wrapper]_svg]:size-5 " <>
                          "[&_[data-slot=command-item]]:px-2 " <>
                          "[&_[data-slot=command-item]]:py-3 " <>
                          "[&_[data-slot=command-item]_svg]:size-5 " <>
                          "[&_[data-slot=command-group]]:px-2 " <>
                          "[&_[data-slot=command-group-heading]]:px-2 " <>
                          "[&_[data-slot=command-group-heading]]:font-medium " <>
                          "[&_[data-slot=command-group-heading]]:text-muted-foreground " <>
                          "[&_[data-slot='command-group']:not([hidden])_~_[data-slot='command-group']]:pt-0"

  # CommandInput: the row and the field. The row is the field's visible box,
  # so it carries the focus line of a text field, as the combobox's does
  # (CONVENTIONS.md, "Focus").
  @search_row_class "flex h-9 shrink-0 items-center gap-2 border-b px-3 " <>
                      "has-[input:focus-visible]:border-ring"
  @search_class "flex h-10 w-full min-w-0 rounded-md bg-transparent py-3 text-sm " <>
                  "outline-hidden placeholder:text-muted-foreground " <>
                  "disabled:cursor-not-allowed disabled:opacity-50"

  # CommandList; CommandGroup carries the padding, so items line up with the
  # empty message.
  # UI SDK's elements are inline until they are defined: those that hold rows
  # are `block` here, so nothing shifts when the script arrives.
  @list_class "block max-h-[300px] scroll-py-1 overflow-x-hidden overflow-y-auto"
  @group_class "block overflow-hidden p-1 text-foreground"
  @group_label_class "block px-2 py-1.5 text-xs font-medium text-muted-foreground"

  # CommandEmpty. UI SDK keeps the part in the page and marks it `data-empty`
  # while nothing matches.
  @empty_class "hidden py-6 text-center text-sm data-empty:block"

  # CommandItem, highlighted by UI SDK's `data-highlighted` (not shadcn's
  # `data-[selected=true]` — CONVENTIONS.md, "Focus").
  @item_class "relative flex cursor-default items-center gap-2 rounded-sm px-2 py-1.5 " <>
                "text-sm outline-hidden select-none data-highlighted:bg-accent " <>
                "data-highlighted:text-accent-foreground data-disabled:pointer-events-none " <>
                "data-disabled:opacity-50 [&_svg]:pointer-events-none [&_svg]:shrink-0 " <>
                "[&_svg:not([class*='size-'])]:size-4 " <>
                "[&_svg:not([class*='text-'])]:text-muted-foreground"

  @separator_class "-mx-1 block h-px bg-border"
  @shortcut_class "ms-auto text-xs tracking-widest text-muted-foreground"
  @trigger_shortcut_class "ms-auto shrink-0 text-xs text-muted-foreground"

  ## Command

  @doc """
  The command's root. Renders `data-moja-root` around `<ui-command>` (the
  element's id is `"<id>-command"`): `on_select` receives
  `%{"id" => id, "value" => value}` when a command runs.
  """
  attr :id, :string, required: true

  attr :on_select, :any,
    default: nil,
    doc: ~s(Event name or `%JS{}`; receives `%{"id" => id, "value" => value}`.)

  attr :target, :any, default: nil, doc: "`phx-target` for `on_select`."
  attr :class, :any, default: nil, doc: "Merged onto `<ui-command>`."
  attr :rest, :global, doc: "Spread on the wrapper."
  slot :inner_block, required: true, doc: "The parts: `command_input`, `command_list`…"

  def command(assigns) do
    assigns =
      assigns
      |> assign(:on_select_js, to_js(assigns.on_select, assigns.target))
      |> assign(:box_classes, cn([@command_class, assigns.class]))

    ~H"""
    <div
      id={@id}
      data-moja-id={@id}
      data-moja-root="attrs"
      data-moja-on-select={@on_select_js}
      class="contents"
      {@rest}
    >
      <ui-command
        data-moja-el
        data-slot="command"
        id={"#{@id}-command"}
        class={@box_classes}
        {MojaUI.SDK.part_attrs()}
      >
        {render_slot(@inner_block)}
      </ui-command>
    </div>
    """
  end

  ## Command dialog

  @doc """
  The command palette: `dialog` holding a command, opened by its button or by
  `shortcut`. `shortcut` is a UI SDK key combination — `"mod+k"` is Command-K
  on Apple platforms and Control-K elsewhere, and it fires inside a text field
  only with its modifier held. `open`, `on_open_change`, `on_select` and
  `target` work as on `dialog` and `command`.
  """
  attr :id, :string, required: true

  attr :open, :boolean,
    default: false,
    doc: "Whether the dialog is open. The server owns it; changing it sends no event back."

  attr :on_open_change, :any,
    default: nil,
    doc:
      ~s|Event name or `%JS{}`, sent when the person opens or closes it: `%{"id" => id, "open" => boolean}`.|

  attr :on_select, :any,
    default: nil,
    doc: ~s(Event name or `%JS{}`; receives `%{"id" => id, "value" => value}`.)

  attr :target, :any,
    default: nil,
    doc: "`phx-target` for `on_open_change` and `on_select`."

  attr :shortcut, :string,
    default: nil,
    doc:
      ~s|The key combination that opens the dialog, such as `"mod+k"`. Put it on the trigger too.|

  attr :label, :string,
    default: nil,
    doc:
      "The dialog's accessible name, shown only to assistive technology. " <>
        ~s|Defaults to the translated "Command palette".|

  attr :description, :string,
    default: nil,
    doc:
      "Describes the dialog to assistive technology. " <>
        ~s|Defaults to the translated "Search for a command to run".|

  attr :trigger_class, :any,
    default: nil,
    doc: "Merged onto the trigger button."

  attr :content_class, :any,
    default: nil,
    doc: "Merged onto the dialog's content."

  attr :class, :any, default: nil
  attr :rest, :global, doc: "Spread on the wrapper."

  slot :trigger,
    doc: "The trigger button's content. Defaults to a search icon and \"Search…\"."

  slot :inner_block, required: true, doc: "The command's parts (`for` is the dialog's `id`)."

  def command_dialog(assigns) do
    assigns =
      assigns
      |> assign(:open_js, to_js(assigns.on_open_change, assigns.target))
      |> assign(:select_js, to_js(assigns.on_select, assigns.target))
      |> assign(:label, assigns.label || dgettext("moja_ui", "Command palette"))
      |> assign(
        :description,
        assigns.description || dgettext("moja_ui", "Search for a command to run")
      )
      |> assign(
        :trigger_classes,
        cn([
          button_variants(variant: "outline"),
          "w-full justify-between font-normal text-muted-foreground",
          assigns.trigger_class
        ])
      )
      |> assign(:box_classes, cn([@command_class, @command_dialog_class]))
      |> assign(:trigger_hint_class, @trigger_shortcut_class)

    ~H"""
    <.sdk_root
      id={@id}
      strategy="attrs"
      open={@open}
      on_open_change={@open_js}
      class="contents"
      data-moja-on-select={@select_js}
      {@rest}
    >
      <ui-dialog
        class="contents"
        data-moja-el
        id={"#{@id}-dialog"}
        pending-announcement={dgettext("moja_ui", "Loading")}
        {MojaUI.SDK.part_attrs()}
      >
        <ui-dialog-trigger
          class="contents"
          id={"#{@id}-trigger"}
          shortcut={@shortcut}
          {MojaUI.SDK.part_attrs()}
        >
          <button
            type="button"
            id={"#{@id}-trigger-button"}
            class={@trigger_classes}
            {MojaUI.SDK.part_attrs()}
          >
            <span class="inline-flex min-w-0 items-center gap-2">
              <.icon name="search" class="size-4 shrink-0 opacity-50" />
              <span class="truncate">
                {if @trigger == [],
                  do: dgettext("moja_ui", "Search…"),
                  else: render_slot(@trigger)}
              </span>
            </span>
            <ui-dialog-shortcut
              :if={@shortcut}
              phx-no-format
              id={"#{@id}-trigger-shortcut"}
              class={@trigger_hint_class}
              phx-update="ignore"
              {MojaUI.SDK.part_attrs()}
            ></ui-dialog-shortcut>
          </button>
        </ui-dialog-trigger>
        <.dialog_content
          for={@id}
          show_close={false}
          class={cn(["overflow-hidden p-0", @content_class])}
        >
          <.dialog_title for={@id} class="sr-only">{@label}</.dialog_title>
          <.dialog_description for={@id} class="sr-only">{@description}</.dialog_description>
          <ui-command
            data-slot="command"
            id={"#{@id}-command"}
            class={@box_classes}
            {MojaUI.SDK.part_attrs()}
          >
            {render_slot(@inner_block)}
          </ui-command>
        </.dialog_content>
      </ui-dialog>
    </.sdk_root>
    """
  end

  ## Input

  @doc """
  The search field, with its icon. `label` names the field for assistive
  technology; it defaults to `placeholder`, which itself defaults to the
  translated "Type a command or search…". `autofocus` makes a dialog's
  initial focus land on it (`command_dialog`'s input should set it).
  """
  attr :for, :string, required: true, doc: "The `id` of the `command` or `command_dialog`."
  attr :placeholder, :string, default: nil

  attr :label, :string,
    default: nil,
    doc: "The field's accessible name. Defaults to `placeholder`."

  attr :autofocus, :boolean, default: false
  attr :disabled, :boolean, default: false
  attr :class, :any, default: nil
  attr :rest, :global, doc: "Spread on the `<input>`."

  def command_input(assigns) do
    placeholder = assigns.placeholder || dgettext("moja_ui", "Type a command or search…")

    assigns =
      assigns
      |> assign(:placeholder, placeholder)
      |> assign(:label, assigns.label || placeholder)
      |> assign(:search_row, @search_row_class)
      |> assign(:search, cn([@search_class, assigns.class]))

    ~H"""
    <div data-slot="command-input-wrapper" class={@search_row}>
      <.icon name="search" class="size-4 shrink-0 opacity-50" />
      <ui-command-input
        id={"#{@for}-command-input-wrap"}
        class="contents"
        {MojaUI.SDK.part_attrs()}
      >
        <input
          id={"#{@for}-command-input"}
          data-slot="command-input"
          type="text"
          autocomplete="off"
          autocapitalize="none"
          spellcheck="false"
          aria-label={@label}
          placeholder={@placeholder}
          autofocus={@autofocus}
          disabled={@disabled}
          class={@search}
          {MojaUI.SDK.part_attrs()}
          {@rest}
        />
      </ui-command-input>
    </div>
    """
  end

  ## List and empty

  @doc "The scrollable list that holds groups, separators and items."
  attr :for, :string, required: true, doc: "The `id` of the `command` or `command_dialog`."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def command_list(assigns) do
    assigns = assign(assigns, :classes, cn([@list_class, assigns.class]))

    ~H"""
    <ui-command-list
      id={"#{@for}-command-list"}
      data-slot="command-list"
      class={@classes}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-command-list>
    """
  end

  @doc """
  Shown while nothing matches ("No results" by default). A sibling of
  `command_list`, before it — a status message must not sit inside a listbox.
  UI SDK keeps it in the page and marks it `data-empty` when the list is
  empty, so it is an `aria-live` status message.
  """
  attr :for, :string, required: true, doc: "The `id` of the `command` or `command_dialog`."
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, doc: "The message; defaults to the translated \"No results\"."

  def command_empty(assigns) do
    assigns = assign(assigns, :classes, cn([@empty_class, assigns.class]))

    ~H"""
    <ui-command-empty
      id={"#{@for}-command-empty"}
      data-slot="command-empty"
      class={@classes}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      {if @inner_block == [], do: dgettext("moja_ui", "No results"), else: render_slot(@inner_block)}
    </ui-command-empty>
    """
  end

  ## Group

  @doc """
  A group of related items. `key` identifies the group; `heading` gives it a
  heading and names it for assistive technology.
  """
  attr :for, :string, required: true, doc: "The `id` of the `command` or `command_dialog`."

  attr :key, :string,
    required: true,
    doc: "The group's key; unique inside the command."

  attr :heading, :string,
    default: nil,
    doc: "The group's heading. Leave it out for an unnamed group."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "The group's `command_item`s."

  def command_group(assigns) do
    assigns =
      assigns
      |> assign(:classes, cn([@group_class, assigns.class]))
      |> assign(:heading_class, @group_label_class)

    ~H"""
    <ui-command-group
      id={group_id(@for, @key)}
      data-slot="command-group"
      class={@classes}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      <ui-command-group-label
        :if={@heading}
        id={group_label_id(@for, @key)}
        data-slot="command-group-heading"
        class={@heading_class}
        {MojaUI.SDK.part_attrs()}
      >
        {@heading}
      </ui-command-group-label>
      {render_slot(@inner_block)}
    </ui-command-group>
    """
  end

  ## Item

  @doc """
  One command. `value` identifies it: it is the item's key, the
  `aria-activedescendant` id's tail and the `value` `on_select` sends.

  `icon` is a built-in `icon` name drawn before the text. `keywords` is a
  space- or comma-separated list of extra words the filter matches. `shortcut`
  is a key combination — `"mod+p"`, `"shift+enter"` — that runs the command
  anywhere while the list is in the page; it is shown at the end of the item
  and announced as `aria-keyshortcuts`. With `navigate`, `patch` or `href` the
  item is a link: `Enter` and a press follow it.
  """
  attr :for, :string, required: true, doc: "The `id` of the `command` or `command_dialog`."
  attr :value, :string, required: true, doc: "The command's value; sent with `on_select`."

  attr :label, :string,
    default: nil,
    doc: "The text the filter matches. Defaults to the item's text."

  attr :icon, :string, default: nil, doc: "A built-in `icon` name, drawn before the text."

  attr :keywords, :string,
    default: nil,
    doc: "Extra words the filter matches, separated by spaces or commas."

  attr :shortcut, :string,
    default: nil,
    doc: ~s|A key combination that runs the command, such as `"mod+p"`.|

  attr :hint, :string,
    default: nil,
    doc:
      ~s|A key combination only shown at the end of the item, for a key the host owns — it binds nothing.|

  attr :disabled, :boolean, default: false
  attr :navigate, :string, default: nil, doc: "Makes the item a `navigate` link."
  attr :patch, :string, default: nil, doc: "Makes the item a `patch` link."
  attr :href, :any, default: nil, doc: "Makes the item an `href` link."
  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(method download target rel replace)
  slot :inner_block, required: true, doc: "The item's text."

  def command_item(assigns) do
    assigns =
      assigns
      |> assign(:item_id, option_id(assigns.for, assigns.value))
      |> assign(:classes, cn([@item_class, assigns.class]))
      |> assign(:key_class, @shortcut_class)
      |> assign(:link?, not is_nil(assigns.navigate || assigns.patch || assigns.href))

    ~H"""
    <ui-command-item
      :if={@link?}
      as-child
      value={@value}
      label={@label}
      keywords={@keywords}
      disabled={@disabled}
      shortcut={@shortcut}
      class="contents"
      {MojaUI.SDK.part_attrs()}
    >
      <.link
        id={@item_id}
        navigate={@navigate}
        patch={@patch}
        href={@href}
        data-slot="command-item"
        class={@classes}
        {MojaUI.SDK.part_attrs()}
        {@rest}
      >
        <.command_item_body
          item_id={@item_id}
          icon={@icon}
          shortcut={@shortcut}
          hint={@hint}
          shortcut_class={@key_class}
        >
          {render_slot(@inner_block)}
        </.command_item_body>
      </.link>
    </ui-command-item>
    <ui-command-item
      :if={!@link?}
      id={@item_id}
      data-slot="command-item"
      value={@value}
      label={@label}
      keywords={@keywords}
      disabled={@disabled}
      shortcut={@shortcut}
      class={@classes}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      <.command_item_body
        item_id={@item_id}
        icon={@icon}
        shortcut={@shortcut}
        hint={@hint}
        shortcut_class={@key_class}
      >
        {render_slot(@inner_block)}
      </.command_item_body>
    </ui-command-item>
    """
  end

  attr :item_id, :string, required: true
  attr :icon, :string, default: nil
  attr :shortcut, :string, default: nil
  attr :hint, :string, default: nil
  attr :shortcut_class, :string, required: true
  slot :inner_block, required: true

  defp command_item_body(assigns) do
    ~H"""
    <ui-command-item-icon
      :if={@icon}
      id={"#{@item_id}-icon"}
      {MojaUI.SDK.part_attrs()}
    >
      <.icon name={@icon} />
    </ui-command-item-icon>
    <ui-command-item-text id={"#{@item_id}-text"} {MojaUI.SDK.part_attrs()}>
      {render_slot(@inner_block)}
    </ui-command-item-text>
    <ui-command-shortcut
      :if={@shortcut}
      phx-no-format
      id={"#{@item_id}-shortcut"}
      class={@shortcut_class}
      phx-update="ignore"
      {MojaUI.SDK.part_attrs()}
    ></ui-command-shortcut>
    <ui-command-shortcut
      :if={@hint}
      phx-no-format
      id={"#{@item_id}-hint"}
      shortcut={@hint}
      class={@shortcut_class}
      phx-update="ignore"
      {MojaUI.SDK.part_attrs()}
    ></ui-command-shortcut>
    """
  end

  ## Separator

  @doc "A line between items or groups. It takes no focus and is hidden while filtered."
  attr :for, :string, required: true, doc: "The `id` of the `command` or `command_dialog`."

  attr :id, :string,
    default: nil,
    doc:
      ~s|Defaults to `"<for>-command-separator"`. Give each further separator in one command its own.|

  attr :class, :any, default: nil
  attr :rest, :global

  def command_separator(assigns) do
    assigns = assign(assigns, :classes, cn([@separator_class, assigns.class]))

    ~H"""
    <ui-command-separator
      id={@id || "#{@for}-command-separator"}
      data-slot="command-separator"
      class={@classes}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    />
    """
  end

  ## Ids

  # The ids UI SDK gives the parts itself: the option of `value`, a group's
  # element and its label's id (UI SDK: `${root}-option-${idPart(key)}` and
  # `${root}-group-${idPart(group)}`). They must match, or a patch removes the
  # element id `aria-activedescendant`/`aria-labelledby` point at.
  defp command_el_id(for_), do: "#{for_}-command"
  defp option_id(for_, value), do: "#{command_el_id(for_)}-option-#{id_part(value)}"
  defp group_id(for_, key), do: "#{command_el_id(for_)}-group-#{id_part(key)}"

  defp group_label_id(for_, key),
    do: "#{command_el_id(for_)}-group-#{id_part(group_id(for_, key))}"

  # UI SDK's `idPart`: every space and percent is percent-encoded
  # (`encodeURIComponent`), so an id stays one token.
  defp id_part(value) when is_binary(value),
    do: Regex.replace(~r/[\s%]/, value, &URI.encode/1)

  defp to_js(nil, _target), do: nil
  defp to_js(%JS{} = js, _target), do: js
  defp to_js(event, nil) when is_binary(event), do: JS.push(event)
  defp to_js(event, target) when is_binary(event), do: JS.push(event, target: target)

  defp to_js(other, _target) do
    raise ArgumentError,
          "command expects on_select and on_open_change as an event name or a %JS{}, " <>
            "got: #{inspect(other)}"
  end
end
