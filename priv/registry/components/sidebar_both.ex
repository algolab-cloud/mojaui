defmodule MojaUI.Components.SidebarBoth do
  @moduledoc """
  An app's page between a menu of pages and a day planner: a calendar and what is on that day.

  A block. The frame is `sidebar_simple`'s. At the start side stand the main
  links, the favourites and the folders of pages; at the end side a second
  sidebar holds a small `calendar` and the chosen day's events. Each has its own
  button and state, and on a phone each is a sheet of its own.

      <.sidebar_both id="app" brand="Notes" items={@items} favourites={@favourites}
        folders={@folders} current={@page} day={@day} on_day="day" events={@events}>
        …the page…
      </.sidebar_both>

  An event is `%{time: "09:30", title: "Stock count", note: "Main store"}`. `on_day` sends
  the day as `value`; the host changes `day` and `events`.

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

  import MojaUI.Components.Calendar,
    only: [calendar: 1, format_date: 2, date_pattern: 0, iso_date: 1]

  import MojaUI.Components.Sidebar
  import MojaUI.Components.SidebarSimple, only: [sidebar_layout: 1, sidebar_nav: 1, layout: 2]
  import MojaUI.Components.SidebarSubmenus, only: [nav_skeleton: 1, sub_nav: 1, trail: 2]
  import MojaUI.Components.Skeleton, only: [skeleton: 1]

  @moja_ui_name "sidebar_both"

  attr :id, :string,
    required: true,
    doc: "Part ids are derived from it. The sidebar is `<id>-sidebar`."

  attr :items, :list,
    required: true,
    doc:
      "`%{id: …, label: …, icon: …}` maps with `navigate`, `patch` or `href`, and an optional `count`."

  attr :current, :any, default: nil, doc: "The `id` of the item of the page being shown."
  attr :favourites, :list, default: [], doc: "Items under a heading of their own."
  attr :favourites_title, :string, default: nil, doc: "Defaults to \"Favourites\"."
  attr :folders, :list, default: [], doc: "Items with `children`, as on `sidebar_submenus`."
  attr :folders_title, :string, default: nil, doc: "Defaults to \"Folders\"."

  attr :day, :any, required: true, doc: "The chosen day: a `Date` or `\"2026-10-16\"`."
  attr :on_day, :any, default: nil, doc: "As `on_change` of `calendar`; sends `value`."
  attr :events, :list, default: [], doc: "`%{time: …, title: …}` maps, with an optional `note`."

  attr :planner_title, :string,
    default: nil,
    doc: "The second sidebar's name. Defaults to \"Planner\"."

  attr :planner_open, :boolean, default: true, doc: "The second sidebar, expanded or not."

  attr :on_planner_open_change, :any,
    default: nil,
    doc: "As `on_open_change`, for the second sidebar."

  attr :planner_cookie, :any,
    default: "sidebar_planner_state",
    doc: "Its cookie; `false` keeps none."

  attr :loading, :boolean, default: false, doc: "Placeholders in both sidebars."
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

  slot :planner_foot,
    doc: "Under the day's events, such as a button to add one. `:let` gives `%{mobile, suffix}`."

  def sidebar_both(assigns) do
    items = assigns.items ++ assigns.favourites ++ assigns.folders
    crumbs = assigns.breadcrumb || trail(items, assigns.current)

    assigns =
      assign(assigns,
        frame: layout(Map.put(assigns, :breadcrumb, crumbs), []),
        planner: assigns.planner_title || dgettext("moja_ui", "Planner"),
        day_text: format_date(iso_date(assigns.day), date_pattern())
      )

    ~H"""
    <.sidebar_layout {@frame}>
      <:nav :let={sb}>
        <.nav_skeleton :if={@loading} rows={8} />
        <%= if !@loading do %>
          <.sidebar_nav id={@id} items={@items} current={@current} sb={sb} />
          <.sidebar_group :if={@favourites != []} class="py-0">
            <.sidebar_group_label>
              {@favourites_title || dgettext("moja_ui", "Favourites")}
            </.sidebar_group_label>
            <.sidebar_nav id={@id} items={@favourites} current={@current} sb={sb} grouped />
          </.sidebar_group>
          <.sidebar_group :if={@folders != []}>
            <.sidebar_group_label>
              {@folders_title || dgettext("moja_ui", "Folders")}
            </.sidebar_group_label>
            <.sub_nav id={@id} items={@folders} current={@current} sb={sb} />
          </.sidebar_group>
        <% end %>
      </:nav>
      <:actions>
        {render_slot(@actions)}
        <.sidebar_trigger
          for={"#{@id}-planner"}
          label={dgettext("moja_ui", "Toggle planner")}
          class="-me-1 max-md:size-10 [&_svg]:-scale-x-100 rtl:[&_svg]:scale-x-100"
        />
      </:actions>
      <:beside>
        <.sidebar
          :let={sb}
          id={"#{@id}-planner"}
          side="end"
          open={@planner_open}
          on_open_change={@on_planner_open_change}
          target={@target}
          cookie={@planner_cookie}
          shortcut={false}
          label={@planner}
          class={@sidebar_class}
        >
          <div class="flex min-h-14 shrink-0 items-center border-b border-sidebar-border px-4">
            <h2 class="truncate text-sm font-medium">{@planner}</h2>
          </div>
          <.sidebar_content class="gap-0">
            <div class="border-b border-sidebar-border p-2">
              <.calendar
                id={"#{@id}-calendar" <> sb.suffix}
                value={@day}
                on_change={@on_day}
                target={@target}
                class="mx-auto bg-transparent p-0"
              />
            </div>
            <section aria-labelledby={"#{@id}-day" <> sb.suffix} class="p-4 text-sm">
              <h3 id={"#{@id}-day" <> sb.suffix} class="mb-2 font-medium">{@day_text}</h3>
              <div :if={@loading} class="space-y-3">
                <.skeleton :for={_ <- 1..3} class="h-9 w-full" />
              </div>
              <p :if={!@loading && @events == []} class="text-muted-foreground">
                {dgettext("moja_ui", "Nothing on this day.")}
              </p>
              <ol :if={!@loading && @events != []} class="space-y-3">
                <li :for={event <- @events} class="flex gap-3">
                  <span class="w-10 shrink-0 text-muted-foreground tabular-nums">{event.time}</span>
                  <span class="grid min-w-0 border-s-2 border-primary ps-3 leading-snug">
                    <span class="font-medium">{event.title}</span>
                    <span :if={event[:note]} class="text-muted-foreground">{event.note}</span>
                  </span>
                </li>
              </ol>
            </section>
          </.sidebar_content>
          <.sidebar_footer :if={@planner_foot != []} class="border-t border-sidebar-border">
            {render_slot(@planner_foot, sb)}
          </.sidebar_footer>
        </.sidebar>
      </:beside>
      {render_slot(@inner_block)}
    </.sidebar_layout>
    """
  end
end
