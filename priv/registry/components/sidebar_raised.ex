defmodule MojaUI.Components.SidebarRaised do
  @moduledoc """
  An app's page raised as a sheet of paper on the sidebar's ground, with help at the bottom.

  A block. The frame is `sidebar_simple`'s with the sidebar's `inset` look: the
  sidebar and the ground round the page are one colour, and the page lies on
  it with round corners. Items stand in groups with a heading, may have a
  second level, and `secondary` holds the small links at the bottom.

      <.sidebar_raised id="app" brand="Workspace" groups={@groups} secondary={@help}
        current={@page} user={@user}>
        …the page…
      </.sidebar_raised>

  A group is `%{id: "work", label: "Work", items: [...]}`, with items as on
  `sidebar_submenus`; `label` may be left out.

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

  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Sidebar
  import MojaUI.Components.SidebarSimple, only: [sidebar_layout: 1, layout: 2]
  import MojaUI.Components.SidebarSubmenus, only: [nav_skeleton: 1, sub_nav: 1, trail: 2]

  @moja_ui_name "sidebar_raised"

  attr :id, :string,
    required: true,
    doc: "Part ids are derived from it. The sidebar is `<id>-sidebar`."

  attr :groups, :list,
    required: true,
    doc: "`%{id: …, label: …, items: […]}` maps. The items are as on `sidebar_submenus`."

  attr :current, :any, default: nil, doc: "The `id` of the item of the page being shown."

  attr :secondary, :list,
    default: [],
    doc:
      "Small links at the bottom: `%{id: …, label: …, icon: …}` with `navigate`, `patch` or `href`."

  attr :loading, :boolean, default: false, doc: "Placeholders in place of the menu."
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

  def sidebar_raised(assigns) do
    items = Enum.flat_map(assigns.groups, & &1.items) ++ assigns.secondary
    crumbs = assigns.breadcrumb || trail(items, assigns.current)
    assigns = assign(assigns, :frame, layout(Map.put(assigns, :breadcrumb, crumbs), []))

    ~H"""
    <.sidebar_layout {@frame} variant="inset">
      <:nav :let={sb}>
        <.nav_skeleton :if={@loading} />
        <.sidebar_group :for={group <- @groups} :if={!@loading}>
          <.sidebar_group_label :if={group[:label]}>{group.label}</.sidebar_group_label>
          <.sub_nav id={@id} items={group.items} current={@current} sb={sb} />
        </.sidebar_group>
        <.sidebar_group :if={@secondary != []} class="mt-auto">
          <.sidebar_menu>
            <.sidebar_menu_item :for={item <- @secondary}>
              <.sidebar_menu_button
                id={"#{@id}-nav-#{item.id}" <> sb.suffix}
                size="sm"
                navigate={item[:navigate]}
                patch={item[:patch]}
                href={item[:href]}
                current={item.id == @current}
                class="max-md:h-10"
              >
                <.icon :if={item[:icon]} name={item.icon} />
                <span>{item.label}</span>
              </.sidebar_menu_button>
            </.sidebar_menu_item>
          </.sidebar_menu>
        </.sidebar_group>
      </:nav>
      {render_slot(@inner_block)}
    </.sidebar_layout>
    """
  end
end
