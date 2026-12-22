defmodule MojaUI.Components.SidebarIcons do
  @moduledoc """
  An app's page with a sidebar that collapses to a rail of icons with tooltips.

  A block, class A. It is `sidebar_simple` with a sidebar that keeps its icons
  when collapsed: by the trigger, the strip on its edge or `Ctrl + B`. On the
  rail each icon's name shows beside it on hover and on focus. On a phone it is
  the same sheet.

      <.sidebar_icons id="app" brand="Workspace" items={@items} current={@page} user={@user}>
        …the page…
      </.sidebar_icons>

  Give every item an `icon`: on the rail it is all there is.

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

  import MojaUI.Components.SidebarSimple, only: [sidebar_layout: 1, sidebar_nav: 1, layout: 1]

  @moja_ui_name "sidebar_icons"

  attr :id, :string,
    required: true,
    doc: "Part ids are derived from it. The sidebar is `<id>-sidebar`."

  attr :current, :any, default: nil, doc: "The `id` of the item of the page being shown."

  attr :items, :list,
    required: true,
    doc:
      "`%{id: …, label: …, icon: …}` maps with `navigate`, `patch` or `href`, and an optional `count`."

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

  def sidebar_icons(assigns) do
    ~H"""
    <.sidebar_layout
      {layout(assigns)}
      collapsible="icon"
      rail
    >
      <:nav :let={sb}>
        <.sidebar_nav id={@id} items={@items} current={@current} sb={sb} tooltips />
      </:nav>
      {render_slot(@inner_block)}
    </.sidebar_layout>
    """
  end
end
