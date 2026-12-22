defmodule MojaUI.Components.SidebarGrouped do
  @moduledoc """
  An app's page with a sidebar whose groups open and close, with counts.

  A block, class A. It is `sidebar_simple` with its items in groups. A group's
  heading opens and closes it; closed, it shows the sum of its items' counts. A
  group with the current page in it starts open.

      <.sidebar_grouped id="app" groups={@groups} current={@page} user={@user}>
        …the page…
      </.sidebar_grouped>

  A group is `%{id: "work", label: "Work", items: [...]}`, with `open: false`
  to start closed. The browser keeps what is open. With `on_group_open_change`
  the host keeps it: the event sends `id` and `open`, and `open` of each group
  is followed. The `id` it sends is `<id>-group-<group>`, with `-mobile` from
  the sheet.

  ## Keyboard

  Pattern: none

  | Key | Action |
  |---|---|
  | `Ctrl + B`, `⌘ + B` | Collapses or expands the sidebar; on a phone, opens or closes the sheet |
  | `Tab` | Moves through the trigger, the breadcrumb, the sidebar's links and the account button |
  | `Enter`, `Space` | On the account button, opens its menu |
  | `Escape` | Closes the account menu, or the sheet on a phone |
  """
  use MojaUI.Component
  import MojaUI.Components.Collapsible
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Sidebar, only: [sidebar_group: 1]

  import MojaUI.Components.SidebarSimple, only: [sidebar_layout: 1, sidebar_nav: 1, layout: 2]

  @moja_ui_name "sidebar_grouped"

  attr :id, :string,
    required: true,
    doc: "Part ids are derived from it. The sidebar is `<id>-sidebar`."

  attr :current, :any, default: nil, doc: "The `id` of the item of the page being shown."

  attr :groups, :list,
    required: true,
    doc: "`%{id: …, label: …, items: […]}` maps, with an optional `open`."

  attr :on_group_open_change, :any,
    default: nil,
    doc: "Sends `id` and `open` when a group is pressed."

  attr :brand, :string, default: nil, doc: "The name at the top of the sidebar."
  attr :brand_note, :string, default: nil, doc: "A small line under `brand`."
  attr :brand_icon, :string, default: "layout-dashboard", doc: "The icon beside `brand`."

  attr :user, :map,
    default: nil,
    doc: "Who is signed in: `%{name: …, email: …}`. Shows the account button."

  attr :breadcrumb, :list,
    default: nil,
    doc:
      "The path in the header: `%{label: …}` maps with `navigate`, `patch` or `href`. " <>
        "The last one is the current page. Defaults to the current item."

  attr :open, :boolean, default: true, doc: "Expanded or collapsed, as on `sidebar`."
  attr :on_open_change, :any, default: nil, doc: "As on `sidebar`."
  attr :target, :any, default: nil, doc: "`phx-target` for the events."
  attr :cookie, :any, default: "sidebar_state", doc: "As on `sidebar`; `false` keeps none."
  attr :shortcut, :any, default: "b", doc: "As on `sidebar`; `false` for none."
  attr :label, :string, default: nil, doc: "The navigation's name. Defaults to \"Main menu\"."
  attr :sidebar_class, :any, default: nil, doc: "Merged onto the sidebar's container."
  attr :class, :any, default: nil, doc: "Merged into the classes of the whole block."
  attr :rest, :global

  slot :account_menu, doc: "`dropdown_menu_item`s of the account button."
  slot :actions, doc: "Buttons at the end of the header."
  slot :inner_block, required: true, doc: "The page."

  def sidebar_grouped(assigns) do
    ~H"""
    <.sidebar_layout {layout(assigns, Enum.flat_map(@groups, & &1.items))}>
      <:nav :let={sb}>
        <.nav_group
          :for={group <- @groups}
          id={"#{@id}-group-#{group.id}" <> sb.suffix}
          root={@id}
          group={group}
          current={@current}
          sb={sb}
          on_open_change={@on_group_open_change}
          target={@target}
        />
      </:nav>
      {render_slot(@inner_block)}
    </.sidebar_layout>
    """
  end

  attr :id, :string, required: true
  attr :root, :string, required: true
  attr :group, :map, required: true
  attr :current, :any, required: true
  attr :sb, :map, required: true
  attr :on_open_change, :any, required: true
  attr :target, :any, required: true

  defp nav_group(assigns) do
    items = assigns.group.items
    counts = for item <- items, item[:count], do: item.count
    current? = Enum.any?(items, &(&1.id == assigns.current))

    assigns =
      assign(assigns,
        total: if(counts != [], do: Enum.sum(counts)),
        open:
          if(assigns.on_open_change,
            do: Map.get(assigns.group, :open, true),
            else: current? or Map.get(assigns.group, :open, true)
          )
      )

    ~H"""
    <.sidebar_group class="py-1">
      <.collapsible
        :let={c}
        id={@id}
        open={@open}
        on_open_change={@on_open_change}
        target={@target}
        class="group/nav"
      >
        <.collapsible_trigger
          {c}
          class="flex h-8 items-center gap-2 rounded-md px-2 text-xs font-medium text-sidebar-foreground/70 hover:bg-sidebar-accent hover:text-sidebar-accent-foreground max-md:h-10"
        >
          <.icon
            name="chevron-right"
            class="size-3.5 transition-transform motion-reduce:transition-none group-open/nav:rotate-90 rtl:-scale-x-100 rtl:group-open/nav:-rotate-90"
          />
          <span class="min-w-0 truncate">{@group.label}</span>
          <span
            :if={@total}
            data-slot="group-count"
            class="ms-auto tabular-nums group-open/nav:hidden"
          >
            {@total}
          </span>
        </.collapsible_trigger>
        <.collapsible_content class="pt-1">
          <.sidebar_nav id={@root} items={@group.items} current={@current} sb={@sb} grouped />
        </.collapsible_content>
      </.collapsible>
    </.sidebar_group>
    """
  end
end
