defmodule MojaUI.Components.SidebarDropdown do
  @moduledoc """
  An app's page with a short sidebar whose sections open as menus beside it.

  A block. The frame is `sidebar_simple`'s. Each item with `children` is one
  row that opens its pages in a `dropdown_menu`: beside the sidebar, or from
  below on a phone. The sidebar stays short however many pages there are.

      <.sidebar_dropdown id="app" brand="Handbook" items={@items} current={@page}>
        <:note>…a small card at the bottom…</:note>
        …the page…
      </.sidebar_dropdown>

  The items are as on `sidebar_submenus`. The row of the current page is
  marked, and in its menu the page has a tick.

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
  use Gettext, backend: MojaUI.Host.Gettext

  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Sidebar
  import MojaUI.Components.SidebarSimple, only: [sidebar_layout: 1, layout: 2]
  import MojaUI.Components.SidebarSubmenus, only: [nav_skeleton: 1, trail: 2]

  @moja_ui_name "sidebar_dropdown"

  attr :id, :string,
    required: true,
    doc: "Part ids are derived from it. The sidebar is `<id>-sidebar`."

  attr :items, :list,
    required: true,
    doc:
      "`%{id: …, label: …, icon: …}` maps with `navigate`, `patch` or `href`, or with `children`: " <>
        "a list of the same."

  attr :current, :any, default: nil, doc: "The `id` of the item of the page being shown."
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

  slot :note,
    doc:
      "A small card at the bottom of the sidebar. `:let` gives the sidebar's `%{mobile, suffix}`."

  def sidebar_dropdown(assigns) do
    crumbs = assigns.breadcrumb || trail(assigns.items, assigns.current)
    assigns = assign(assigns, :frame, layout(Map.put(assigns, :breadcrumb, crumbs), []))

    ~H"""
    <.sidebar_layout {@frame}>
      <:nav :let={sb}>
        <.nav_skeleton :if={@loading} rows={4} />
        <.sidebar_group :if={!@loading}>
          <.sidebar_menu>
            <.sidebar_menu_item :for={item <- @items}>
              <.sidebar_menu_button
                :if={children(item) == []}
                id={"#{@id}-nav-#{item.id}" <> sb.suffix}
                {to(item)}
                current={item.id == @current}
                class="max-md:h-10"
              >
                <.icon :if={item[:icon]} name={item.icon} />
                <span>{item.label}</span>
              </.sidebar_menu_button>
              <.dropdown_menu
                :if={children(item) != []}
                id={"#{@id}-menu-#{item.id}" <> sb.suffix}
                remount_on={{@current, children(item)}}
                class="block w-full"
              >
                <.dropdown_menu_trigger class="flex w-full">
                  <.sidebar_menu_button
                    id={"#{@id}-nav-#{item.id}" <> sb.suffix}
                    current={within?(item, @current)}
                    class="max-md:h-10"
                  >
                    <.icon :if={item[:icon]} name={item.icon} />
                    <span class="min-w-0 flex-1 truncate">{item.label}</span>
                    <.icon name="ellipsis" class="ms-auto" />
                  </.sidebar_menu_button>
                </.dropdown_menu_trigger>
                <.dropdown_menu_content
                  side={if sb.mobile, do: "bottom", else: "right"}
                  align="start"
                  class="min-w-56"
                >
                  <.dropdown_menu_item :for={child <- children(item)} {to(child)}>
                    {child.label}
                    <.icon :if={child.id == @current} name="check" class="ms-auto" />
                  </.dropdown_menu_item>
                </.dropdown_menu_content>
              </.dropdown_menu>
            </.sidebar_menu_item>
          </.sidebar_menu>
          <p :if={@items == []} class="px-2 py-1 text-sm text-muted-foreground">
            {dgettext("moja_ui", "Nothing here.")}
          </p>
        </.sidebar_group>
      </:nav>
      <:foot :let={sb}>{render_slot(@note, sb)}</:foot>
      {render_slot(@inner_block)}
    </.sidebar_layout>
    """
  end

  defp children(item), do: item[:children] || []
  defp within?(item, current), do: Enum.any?(children(item), &(&1.id == current))
  defp to(item), do: for(k <- [:navigate, :patch, :href], v = item[k], do: {k, v})
end
