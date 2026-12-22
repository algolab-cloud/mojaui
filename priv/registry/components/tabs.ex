defmodule MojaUI.Components.Tabs do
  @moduledoc """
  Panels of content in one place, shown one at a time by a row of tabs.

  Class C: UI SDK's tabs (`import "moja_ui/tabs"`). Strategy: attrs. The panels
  stay live, so forms, streams and server updates inside them keep working
  (`docs/decisions/M0-01-container-strategy.md`).

      <.tabs id="account-tabs" value={@tab} on_change="tab">
        <.tabs_list for="account-tabs" label="Account settings">
          <.tabs_trigger for="account-tabs" value="account">Account</.tabs_trigger>
          <.tabs_trigger for="account-tabs" value="password">Password</.tabs_trigger>
        </.tabs_list>
        <.tabs_content for="account-tabs" value="account">…</.tabs_content>
        <.tabs_content for="account-tabs" value="password">…</.tabs_content>
      </.tabs>

  Every part takes `for`, the `id` of its `tabs`. Function components share no
  context, and UI SDK needs a stable server-rendered `id` on every part, so each
  part derives its own from it: `account-tabs-list`,
  `account-tabs-trigger-account`, `account-tabs-trigger-account-button`,
  `account-tabs-content-account`. A trigger and its panel share one `value`,
  which also goes into those ids, so keep values to letters, digits, `-` and
  `_` (anything else becomes `-`).

  ## The selected tab

  - The server owns `value`. Changing it selects that tab without an event
    coming back (`pushCount` stays the same).
  - When the person selects a tab (a click, or an arrow key with automatic
    activation), `on_change` receives `%{"id" => "account-tabs", "value" => "password"}`,
    so the server's state can follow. Without `on_change` the server is not
    told, and the selection lives in the browser.
  - `activation="manual"` moves focus with the arrow keys and selects on
    `Enter` or `Space`, for panels that are slow to show.
  - Before the LiveView has connected, UI SDK's elements are not defined yet:
    the triggers show no selection, but the panel of `value` is already there
    (without a `value`, the first panel).

  ## Links that look like tabs

  A row of links that change the URL (`patch` or `navigate`) is navigation, not
  a tab list: each link loads its own page. Use `nav_tabs/1` for it. It
  renders a `<nav>` with plain links in the same shape, marks the current one
  with `aria-current="page"`, and is reached with `Tab` like any other link.

  ## Keyboard

  Pattern: Tabs

  | Key | Action |
  |---|---|
  | `Tab` | Moves focus into the tab list, onto the selected tab; from there, into the selected panel |
  | `ArrowRight`, `ArrowLeft` | Move focus to the next or previous tab and select it (horizontal tabs). Focus wraps at both ends |
  | `ArrowDown`, `ArrowUp` | Move focus to the next or previous tab and select it (vertical tabs) |
  | `Home`, `End` | Move focus to the first or last tab and select it |
  | `Enter`, `Space` | Select the focused tab (with `activation="manual"`) |
  """
  use MojaUI.Component, sdk: "0.1.0-beta.25"
  import MojaUI.SDK, only: [sdk_root: 1]

  @moja_ui_name "tabs"

  # Class strings of the shadcn/ui new-york v4 `tabs` registry item, in order.
  # Changed on purpose:
  # - Radix's `data-[state=active]` is UI SDK's `data-selected`, which UI SDK
  #   writes on the tab's button. A disabled tab stays focusable (APG), so UI
  #   SDK marks it `data-disabled` rather than `disabled`; both are styled.
  # - The focus ring follows D7 (CONVENTIONS.md, "Focus"): the trigger's
  #   `focus-visible:border-ring focus-visible:ring-[3px]
  #   focus-visible:ring-ring/50 focus-visible:outline-1 focus-visible:outline-ring`
  #   and the panel's `outline-none` are gone.
  # - Logical direction: the vertical underline's `after:-right-1` is
  #   `after:-end-1`.
  @root "group/tabs flex gap-2 data-[orientation=horizontal]:flex-col"

  @list "group/tabs-list inline-flex w-fit items-center justify-center rounded-lg p-[3px] " <>
          "text-muted-foreground group-data-[orientation=horizontal]/tabs:h-9 " <>
          "group-data-[orientation=vertical]/tabs:h-fit " <>
          "group-data-[orientation=vertical]/tabs:flex-col data-[variant=line]:rounded-none"

  @list_variants %{"default" => "bg-muted", "line" => "gap-1 bg-transparent"}

  @trigger [
    "relative inline-flex h-[calc(100%-1px)] flex-1 items-center justify-center gap-1.5 " <>
      "rounded-md border border-transparent px-2 py-1 text-sm font-medium whitespace-nowrap " <>
      "text-foreground/60 transition-all group-data-[orientation=vertical]/tabs:w-full " <>
      "group-data-[orientation=vertical]/tabs:justify-start hover:text-foreground " <>
      "disabled:pointer-events-none disabled:opacity-50 " <>
      "data-disabled:pointer-events-none data-disabled:opacity-50 " <>
      "group-data-[variant=default]/tabs-list:data-selected:shadow-sm " <>
      "group-data-[variant=line]/tabs-list:data-selected:shadow-none " <>
      "dark:text-muted-foreground dark:hover:text-foreground " <>
      "[&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4",
    "group-data-[variant=line]/tabs-list:bg-transparent " <>
      "group-data-[variant=line]/tabs-list:data-selected:bg-transparent " <>
      "dark:group-data-[variant=line]/tabs-list:data-selected:border-transparent " <>
      "dark:group-data-[variant=line]/tabs-list:data-selected:bg-transparent",
    "data-selected:bg-background data-selected:text-foreground " <>
      "dark:data-selected:border-input dark:data-selected:bg-input/30 " <>
      "dark:data-selected:text-foreground",
    "after:absolute after:bg-foreground after:opacity-0 after:transition-opacity " <>
      "group-data-[orientation=horizontal]/tabs:after:inset-x-0 " <>
      "group-data-[orientation=horizontal]/tabs:after:bottom-[-5px] " <>
      "group-data-[orientation=horizontal]/tabs:after:h-0.5 " <>
      "group-data-[orientation=vertical]/tabs:after:inset-y-0 " <>
      "group-data-[orientation=vertical]/tabs:after:-end-1 " <>
      "group-data-[orientation=vertical]/tabs:after:w-0.5 " <>
      "group-data-[variant=line]/tabs-list:data-selected:after:opacity-100"
  ]

  # `block`: UI SDK's element is inline until it is defined. `[hidden]` wins.
  @content "block flex-1"

  ## Root

  attr :id, :string,
    required: true,
    doc: "The tabs' id. Every part takes it as `for` and derives its own id from it."

  attr :value, :any,
    default: nil,
    doc:
      "The selected tab's `value` (a string or an atom). The server owns it; changing it " <>
        "selects that tab and sends no event back. `nil` selects the first enabled tab."

  attr :on_change, :any,
    default: nil,
    doc:
      ~s|Event name or `%JS{}`, sent when the person selects a tab: `%{"id" => id, "value" => value}`.|

  attr :target, :any, default: nil, doc: "`phx-target` for `on_change`."

  attr :orientation, :string,
    default: "horizontal",
    values: ~w(horizontal vertical),
    doc:
      "Which arrow keys move between the tabs, and the layout: a row above the panels, " <>
        "or a column beside them."

  attr :activation, :string,
    default: "automatic",
    values: ~w(automatic manual),
    doc:
      "`automatic` selects a tab as the arrow keys reach it. `manual` waits for `Enter` or `Space`."

  attr :class, :any,
    default: nil,
    doc: "Merged onto the tabs element, which lays out the list and panels."

  attr :rest, :global, doc: "Spread on the wrapper, which is `display: contents`."
  slot :inner_block, required: true, doc: "One `tabs_list` and the `tabs_content` panels."

  def tabs(assigns) do
    choice!("tabs", :orientation, assigns.orientation, ~w(horizontal vertical))
    choice!("tabs", :activation, assigns.activation, ~w(automatic manual))

    assigns =
      assigns
      |> assign(:value, normalize(assigns.value))
      |> assign(:root, @root)

    # The parts render after this, in the same process. They read which panel to
    # show until UI SDK takes over; `:first` is the first panel.
    Process.put({__MODULE__, assigns.id}, assigns.value || :first)

    ~H"""
    <.sdk_root
      id={@id}
      strategy="attrs"
      value={@value}
      on_change={@on_change}
      target={@target}
      class="contents"
      {@rest}
    >
      <ui-tabs
        data-moja-el
        id={"#{@id}-tabs"}
        default-value={@value}
        orientation={@orientation}
        activation={@activation}
        data-orientation={@orientation}
        class={cn([@root, @class])}
        {MojaUI.SDK.part_attrs()}
      >
        {render_slot(@inner_block)}
      </ui-tabs>
    </.sdk_root>
    """
  end

  ## List and triggers

  attr :for, :string, required: true, doc: "The `id` of the `tabs` this part belongs to."

  attr :label, :string,
    default: nil,
    doc:
      "The tab list's name for assistive technology (`aria-label`). Give one when the page " <>
        "has no heading that names the tabs."

  attr :variant, :string,
    default: "default",
    values: ~w(default line),
    doc:
      "`default`: the selected tab sits raised on a muted track. `line`: an underline marks it."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true, doc: "The `tabs_trigger` parts."

  def tabs_list(assigns) do
    choice!("tabs_list", :variant, assigns.variant, Map.keys(@list_variants))
    assigns = assign(assigns, :classes, cn([@list, Map.fetch!(@list_variants, assigns.variant)]))

    ~H"""
    <ui-tabs-list
      id={"#{@for}-list"}
      aria-label={@label}
      data-variant={@variant}
      class={cn([@classes, @class])}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-tabs-list>
    """
  end

  attr :for, :string, required: true, doc: "The `id` of the `tabs` this part belongs to."

  attr :value, :any,
    required: true,
    doc: "Pairs the tab with the `tabs_content` of the same value (a string or an atom)."

  attr :disabled, :boolean,
    default: false,
    doc: "The tab cannot be selected. It stays reachable with the arrow keys, as APG asks."

  attr :class, :any, default: nil, doc: "Merged onto the tab's button."
  attr :rest, :global, doc: "Spread on the tab's button."
  slot :inner_block, required: true, doc: "The tab's text, with an optional icon."

  def tabs_trigger(assigns) do
    assigns =
      assigns
      |> assign(:value, normalize(assigns.value))
      |> assign(:part, "#{assigns.for}-trigger-#{id_part(assigns.value)}")
      |> assign(:trigger, @trigger)

    ~H"""
    <ui-tabs-tab
      class="contents"
      id={@part}
      value={@value}
      disabled={@disabled}
      {MojaUI.SDK.part_attrs()}
    >
      <button
        type="button"
        id={"#{@part}-button"}
        class={cn([@trigger, @class])}
        {MojaUI.SDK.part_attrs()}
        {@rest}
      >
        {render_slot(@inner_block)}
      </button>
    </ui-tabs-tab>
    """
  end

  ## Panels

  attr :for, :string, required: true, doc: "The `id` of the `tabs` this part belongs to."

  attr :value, :any,
    required: true,
    doc: "The `value` of the `tabs_trigger` this panel belongs to."

  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def tabs_content(assigns) do
    assigns =
      assigns
      |> assign(:value, normalize(assigns.value))
      |> assign(:content, @content)

    # Without a `value` on `tabs`, the first panel is the one that shows.
    if selected(assigns.for) == :first,
      do: Process.put({__MODULE__, assigns.for}, assigns.value)

    assigns = assign(assigns, :hidden, selected(assigns.for) != assigns.value)

    # `keep-mounted`: a hidden panel stays in the page, so the server keeps
    # patching it and a form inside keeps its state. All but the selected one
    # are `hidden`; the attribute is UI SDK's after mount.
    ~H"""
    <ui-tabs-panel
      id={"#{@for}-content-#{id_part(@value)}"}
      value={@value}
      keep-mounted
      hidden={@hidden}
      class={cn([@content, @class])}
      {MojaUI.SDK.part_attrs()}
      {@rest}
    >
      {render_slot(@inner_block)}
    </ui-tabs-panel>
    """
  end

  ## Navigation in the shape of tabs

  attr :id, :string, default: nil

  attr :label, :string,
    required: true,
    doc: "The navigation's name for assistive technology (`aria-label` on the `<nav>`)."

  attr :value, :any,
    default: nil,
    doc: "The `value` of the current item, which gets `aria-current=\"page\"`."

  attr :variant, :string,
    default: "default",
    values: ~w(default line),
    doc: "As on `tabs_list`."

  attr :class, :any, default: nil, doc: "Merged onto the row of links."
  attr :rest, :global, doc: "Spread on the `<nav>`."

  slot :item, required: true, doc: "One link." do
    attr :value, :any, required: true, doc: "Compared with the `value` of `nav_tabs`."
    attr :navigate, :string, doc: "As on `Phoenix.Component.link/1`."
    attr :patch, :string, doc: "As on `Phoenix.Component.link/1`."
    attr :href, :string, doc: "As on `Phoenix.Component.link/1`."
    attr :class, :any
  end

  @doc """
  A row of links in the shape of a tab list, for tabs that change the URL.

  Class A: markup only. Each item is a `Phoenix.Component.link/1` with
  `navigate`, `patch` or `href`; the item whose `value` equals the `value` of
  `nav_tabs` gets `aria-current="page"` and the selected style. It is a
  `<nav>`, not a `tablist`: the links are reached with `Tab`, and `Enter`
  follows one.

      <.nav_tabs label="Settings" value={@live_action}>
        <:item value={:account} patch={~p"/settings/account"}>Account</:item>
        <:item value={:password} patch={~p"/settings/password"}>Password</:item>
      </.nav_tabs>
  """
  def nav_tabs(assigns) do
    choice!("nav_tabs", :variant, assigns.variant, Map.keys(@list_variants))

    assigns =
      assigns
      |> assign(:value, normalize(assigns.value))
      |> assign(:classes, cn([@list, Map.fetch!(@list_variants, assigns.variant)]))
      |> assign(:trigger, @trigger)

    ~H"""
    <nav id={@id} aria-label={@label} data-orientation="horizontal" class="group/tabs" {@rest}>
      <div data-variant={@variant} class={cn([@classes, @class])}>
        <.link
          :for={item <- @item}
          navigate={item[:navigate]}
          patch={item[:patch]}
          href={item[:href]}
          aria-current={current?(item, @value) && "page"}
          data-selected={current?(item, @value)}
          class={cn([@trigger, item[:class]])}
        >
          {render_slot(item)}
        </.link>
      </div>
    </nav>
    """
  end

  defp selected(id), do: Process.get({__MODULE__, id})

  defp choice!(component, name, value, allowed) do
    unless value in allowed do
      raise ArgumentError,
            "#{component}: unknown #{name} #{inspect(value)}, expected one of #{inspect(allowed)}"
    end
  end

  defp current?(item, value), do: value != nil and normalize(item.value) == value

  defp normalize(nil), do: nil
  defp normalize(value) when is_binary(value), do: value
  defp normalize(value) when is_atom(value) or is_number(value), do: to_string(value)

  defp id_part(value) do
    value |> normalize() |> to_string() |> String.replace(~r/[^A-Za-z0-9_-]/, "-")
  end
end
