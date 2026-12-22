defmodule MojaUI.Components.SidebarEnd do
  @moduledoc """
  An app's page between the main menu and a second sidebar with the details of what is open.

  A block, class A. The frame and the menu are `sidebar_simple`'s. A second
  sidebar at the end side (the right, or the left in a right-to-left page)
  holds `:details`. Each has its own button in the header and its own state;
  `Ctrl + B` is the menu's. On a phone each is a sheet of its own.

      <.sidebar_end id="app" items={@items} current={@page} user={@user} details_title="Order">
        <:details>…about what is open…</:details>
        …the page…
      </.sidebar_end>

  `:details` is drawn twice, beside the page and in the sheet. Its `:let` gives
  `%{mobile, suffix}`: add `suffix` to any `id` in it.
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

  import MojaUI.Components.Sidebar
  import MojaUI.Components.SidebarSimple, only: [sidebar_layout: 1, sidebar_nav: 1, layout: 1]

  @moja_ui_name "sidebar_end"

  attr :id, :string,
    required: true,
    doc: "Part ids are derived from it. The sidebar is `<id>-sidebar`."

  attr :items, :list,
    required: true,
    doc:
      "`%{id: …, label: …, icon: …}` maps with `navigate`, `patch` or `href`, and an optional `count`."

  attr :current, :any, default: nil, doc: "The `id` of the item of the page being shown."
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

  attr :details_title, :string,
    default: nil,
    doc: "The second sidebar's heading. Defaults to \"Details\"."

  attr :details_open, :boolean, default: true, doc: "The second sidebar, expanded or not."

  attr :on_details_open_change, :any,
    default: nil,
    doc: "As `on_open_change`, for the second sidebar."

  attr :details_cookie, :any, default: "sidebar_end_state", doc: "Its cookie; `false` keeps none."
  attr :rest, :global

  slot :account_menu, doc: "`dropdown_menu_item`s of the account button."
  slot :actions, doc: "Buttons at the end of the header."
  slot :inner_block, required: true, doc: "The page."
  slot :details, required: true, doc: "What the second sidebar holds."

  def sidebar_end(assigns) do
    assigns = assign(assigns, :heading, assigns.details_title || dgettext("moja_ui", "Details"))

    ~H"""
    <.sidebar_layout {layout(assigns)}>
      <:nav :let={sb}>
        <.sidebar_nav id={@id} items={@items} current={@current} sb={sb} />
      </:nav>
      <:actions>
        {render_slot(@actions)}
        <.sidebar_trigger
          for={"#{@id}-details"}
          label={dgettext("moja_ui", "Toggle details")}
          class="-me-1 max-md:size-10 [&_svg]:-scale-x-100 rtl:[&_svg]:scale-x-100"
        />
      </:actions>
      <:beside>
        <.sidebar
          :let={sb}
          id={"#{@id}-details"}
          side="end"
          open={@details_open}
          on_open_change={@on_details_open_change}
          target={@target}
          cookie={@details_cookie}
          shortcut={false}
          label={@heading}
          class={@sidebar_class}
        >
          <div class="flex min-h-14 shrink-0 items-center border-b border-sidebar-border px-4">
            <h2 class="truncate text-sm font-medium">{@heading}</h2>
          </div>
          <.sidebar_content class="gap-4 p-4 text-sm">
            {render_slot(@details, sb)}
          </.sidebar_content>
        </.sidebar>
      </:beside>
      {render_slot(@inner_block)}
    </.sidebar_layout>
    """
  end
end
