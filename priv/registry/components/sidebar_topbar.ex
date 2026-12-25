defmodule MojaUI.Components.SidebarTopbar do
  @moduledoc """
  An app's page with one bar across the top, and the sidebar and the page under it.

  A block. The bar stays while the page scrolls and holds the sidebar's button,
  the brand, the path, a search and your buttons. The menu is that of
  `sidebar_submenus`, with `secondary` links at the bottom.

      <.sidebar_topbar id="app" brand="Workspace" items={@items} current={@page}
        search={@q} on_search="search" user={@user}>
        …the page…
      </.sidebar_topbar>

  The bar's height is `--header-height` (3.5rem). To place something of your own
  under it, use `top-(--header-height)`.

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

  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Separator, only: [separator: 1]
  import MojaUI.Components.Sidebar

  import MojaUI.Components.SidebarSimple,
    only: [account_menu: 1, page_path: 1, sidebar_nav: 1]

  import MojaUI.Components.SidebarSubmenus,
    only: [nav_skeleton: 1, sidebar_search: 1, sub_nav: 1, trail: 2]

  @moja_ui_name "sidebar_topbar"

  attr :id, :string,
    required: true,
    doc: "Part ids are derived from it. The sidebar is `<id>-sidebar`."

  attr :items, :list, required: true, doc: "As on `sidebar_submenus`."
  attr :current, :any, default: nil, doc: "The `id` of the item of the page being shown."

  attr :secondary, :list,
    default: [],
    doc: "Links at the bottom: `%{id: …, label: …, icon: …}` with `navigate`, `patch` or `href`."

  attr :search, :string, default: nil, doc: "What is typed in the search. `nil` draws no search."
  attr :on_search, :any, default: nil, doc: "The search's `phx-change`. Sends `q`."
  attr :search_label, :string, default: nil, doc: "The search's name. Defaults to \"Search\"."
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

  def sidebar_topbar(assigns) do
    crumbs =
      assigns.breadcrumb || trail(assigns.items ++ assigns.secondary, assigns.current)

    assigns =
      assign(assigns, crumbs: crumbs, name: assigns.label || dgettext("moja_ui", "Main menu"))

    ~H"""
    <.sidebar_provider
      class={cn(["flex-col [--header-height:3.5rem]", @class])}
      {@rest}
    >
      <header
        data-slot="topbar"
        class="sticky top-0 z-30 flex h-(--header-height) w-full shrink-0 items-center gap-2 border-b bg-background px-4"
      >
        <.sidebar_trigger for={"#{@id}-sidebar"} class="-ms-1 max-md:size-10" />
        <div :if={@brand} class="flex min-w-0 items-center gap-2 max-sm:hidden">
          <.icon name={@brand_icon} />
          <span class="truncate text-sm font-semibold">{@brand}</span>
        </div>
        <.separator :if={@crumbs != []} orientation="vertical" class="mx-2 max-h-4 max-sm:hidden" />
        <.page_path :if={@crumbs != []} items={@crumbs} />
        <div class="ms-auto flex shrink-0 items-center gap-2">
          <.sidebar_search
            :if={@search != nil}
            id={"#{@id}-search"}
            value={@search}
            on_search={@on_search}
            target={@target}
            label={@search_label}
            class="w-36 sm:w-56"
          />
          {render_slot(@actions)}
        </div>
      </header>
      <div class="flex min-h-0 flex-1">
        <.sidebar
          :let={sb}
          id={"#{@id}-sidebar"}
          open={@open}
          on_open_change={@on_open_change}
          target={@target}
          cookie={@cookie}
          shortcut={@shortcut}
          label={@name}
          class={
            cn(["top-(--header-height) h-[calc(100svh-var(--header-height))]", @sidebar_class])
          }
        >
          <.sidebar_content>
            <nav aria-label={@name} class="contents">
              <.nav_skeleton :if={@loading} />
              <.sidebar_group :if={!@loading}>
                <.sub_nav id={@id} items={@items} current={@current} sb={sb} />
              </.sidebar_group>
              <div :if={@secondary != []} class="mt-auto">
                <.sidebar_nav id={@id} items={@secondary} current={@current} sb={sb} />
              </div>
            </nav>
          </.sidebar_content>
          <.sidebar_footer :if={@user}>
            <.account_menu id={"#{@id}-account" <> sb.suffix} user={@user}>
              {render_slot(@account_menu)}
            </.account_menu>
          </.sidebar_footer>
        </.sidebar>
        <.sidebar_inset class="min-w-0">
          <div data-slot="page" class="flex min-w-0 flex-1 flex-col gap-6 p-4 md:p-6">
            {render_slot(@inner_block)}
          </div>
        </.sidebar_inset>
      </div>
    </.sidebar_provider>
    """
  end
end
