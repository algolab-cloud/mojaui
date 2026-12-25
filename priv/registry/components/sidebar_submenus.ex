defmodule MojaUI.Components.SidebarSubmenus do
  @moduledoc """
  An app's page with a sidebar of two levels, and a search over it.

  A block. The frame is `sidebar_simple`'s. An item with `children` holds a
  second level: `submenus="collapsible"` opens and closes it, `submenus="open"`
  shows it all the time.

      <.sidebar_submenus id="app" brand="Handbook" items={@items} current={@page}
        search={@q} on_search="search">
        …the page…
      </.sidebar_submenus>

  An item is `%{id: "setup", label: "Getting started", icon: "folder", children: [...]}`, and
  a child is an item with `navigate`, `patch` or `href`. The submenu of the
  current page starts open; so does one with `open: true`. After that the
  browser keeps what is open.

  ## Search

  Give `search` (what is typed) and `on_search`, which sends `q`. The host
  answers with the `items` that fit. While `search` holds something, every
  submenu shows, so nothing found is hidden. With no items left, it says so.

  `sub_nav`, the menu of two levels, and `sidebar_search` are for other blocks
  too.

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

  import MojaUI.Components.Collapsible
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Input, only: [input: 1]
  import MojaUI.Components.Sidebar
  import MojaUI.Components.SidebarSimple, only: [sidebar_brand: 1, sidebar_layout: 1, layout: 2]

  @moja_ui_name "sidebar_submenus"

  # 40 px to touch on a phone, where the menu is in a sheet.
  @touch "max-md:h-10"

  attr :id, :string,
    required: true,
    doc: "Part ids are derived from it. The sidebar is `<id>-sidebar`."

  attr :items, :list,
    required: true,
    doc:
      "`%{id: …, label: …, icon: …}` maps with `navigate`, `patch` or `href`, or with `children`: " <>
        "a list of the same. Optionally `count` and `open`."

  attr :current, :any, default: nil, doc: "The `id` of the item of the page being shown."

  attr :submenus, :string,
    default: "collapsible",
    values: ~w(collapsible open),
    doc: "Whether the second level opens and closes, or always shows."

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

  def sidebar_submenus(assigns) do
    crumbs = assigns.breadcrumb || trail(assigns.items, assigns.current)
    assigns = assign(assigns, :frame, layout(Map.put(assigns, :breadcrumb, crumbs), []))

    ~H"""
    <.sidebar_layout {@frame}>
      <:head :let={sb}>
        <.sidebar_brand :if={@brand} name={@brand} note={@brand_note} icon={@brand_icon} />
        <.sidebar_search
          :if={@search != nil}
          id={"#{@id}-search" <> sb.suffix}
          value={@search}
          on_search={@on_search}
          target={@target}
          label={@search_label}
        />
      </:head>
      <:nav :let={sb}>
        <.nav_skeleton :if={@loading} />
        <p
          :if={!@loading && @items == []}
          role="status"
          class="px-4 py-2 text-sm text-muted-foreground"
        >
          {if @search in [nil, ""],
            do: dgettext("moja_ui", "Nothing here."),
            else: dgettext("moja_ui", "No page fits \"%{text}\".", text: @search)}
        </p>
        <.sidebar_group :if={!@loading && @items != []}>
          <.sub_nav
            id={@id}
            items={@items}
            current={@current}
            sb={sb}
            submenus={if @search in [nil, ""], do: @submenus, else: "open"}
          />
        </.sidebar_group>
      </:nav>
      {render_slot(@inner_block)}
    </.sidebar_layout>
    """
  end

  @doc false
  # The path to the current item: its parent, then itself.
  def trail(items, current) do
    Enum.find_value(items, [], fn item ->
      cond do
        item.id == current -> [%{label: item.label}]
        child = Enum.find(children(item), &(&1.id == current)) -> [item, child]
        true -> nil
      end
    end)
  end

  defp children(item), do: item[:children] || []

  @doc "A menu of two levels."
  attr :id, :string, required: true
  attr :items, :list, required: true, doc: "As on `sidebar_submenus`."
  attr :current, :any, default: nil
  attr :sb, :map, required: true, doc: "What the `sidebar`'s `:let` gives."
  attr :submenus, :string, default: "collapsible", values: ~w(collapsible open)

  attr :rail, :boolean,
    default: false,
    doc: "For a sidebar that folds to icons: there a submenu opens as a menu beside its icon."

  def sub_nav(assigns) do
    ~H"""
    <.sidebar_menu>
      <.sidebar_menu_item :for={item <- @items}>
        <%= cond do %>
          <% children(item) == [] -> %>
            <.sidebar_menu_button
              id={"#{@id}-nav-#{item.id}" <> @sb.suffix}
              {to(item)}
              current={item.id == @current}
              tooltip={if @rail, do: item.label}
              class={touch()}
            >
              <.icon :if={item[:icon]} name={item.icon} />
              <span>{item.label}</span>
            </.sidebar_menu_button>
            <.sidebar_menu_badge
              :if={item[:count]}
              class="max-md:peer-data-[size=default]/menu-button:top-2.5"
            >
              {item.count}
            </.sidebar_menu_badge>
          <% @submenus == "open" -> %>
            <.sidebar_menu_button
              :if={to(item) != []}
              id={"#{@id}-nav-#{item.id}" <> @sb.suffix}
              {to(item)}
              current={item.id == @current}
              class={["font-medium", touch()]}
            >
              <.icon :if={item[:icon]} name={item.icon} />
              <span>{item.label}</span>
            </.sidebar_menu_button>
            <p
              :if={to(item) == []}
              id={"#{@id}-nav-#{item.id}" <> @sb.suffix}
              class={["flex h-8 items-center gap-2 px-2 text-sm font-medium", touch()]}
            >
              <.icon :if={item[:icon]} name={item.icon} />
              <span class="truncate">{item.label}</span>
            </p>
            <.sub_list id={@id} item={item} current={@current} sb={@sb} />
          <% true -> %>
            <.rail_menu
              :if={@rail && !@sb.mobile}
              id={"#{@id}-rail-#{item.id}"}
              item={item}
              current={@current}
            />
            <.collapsible
              id={"#{@id}-sub-#{item.id}" <> @sb.suffix}
              open={item[:open] == true or within?(item, @current)}
              class={["group/sub", @rail && !@sb.mobile && "group-data-[collapsible=icon]:hidden"]}
            >
              <.collapsible_trigger class={[
                "flex h-8 items-center gap-2 rounded-md px-2 text-sm hover:bg-sidebar-accent hover:text-sidebar-accent-foreground",
                touch()
              ]}>
                <.icon :if={item[:icon]} name={item.icon} />
                <span class="min-w-0 flex-1 truncate">{item.label}</span>
                <.icon
                  name="chevron-right"
                  class="transition-transform motion-reduce:transition-none group-open/sub:rotate-90 rtl:-scale-x-100 rtl:group-open/sub:-rotate-90"
                />
              </.collapsible_trigger>
              <.collapsible_content class="pt-1">
                <.sub_list id={@id} item={item} current={@current} sb={@sb} />
              </.collapsible_content>
            </.collapsible>
        <% end %>
      </.sidebar_menu_item>
    </.sidebar_menu>
    """
  end

  attr :id, :string, required: true
  attr :item, :map, required: true
  attr :current, :any, required: true
  attr :sb, :map, required: true

  defp sub_list(assigns) do
    ~H"""
    <.sidebar_menu_sub>
      <.sidebar_menu_sub_item :for={child <- children(@item)}>
        <.sidebar_menu_sub_button
          id={"#{@id}-nav-#{child.id}" <> @sb.suffix}
          {to(child)}
          current={child.id == @current}
          class={touch()}
        >
          <span class="min-w-0 flex-1">{child.label}</span>
          <span :if={child[:count]} class="ms-auto text-xs tabular-nums">{child.count}</span>
        </.sidebar_menu_sub_button>
      </.sidebar_menu_sub_item>
    </.sidebar_menu_sub>
    """
  end

  attr :id, :string, required: true
  attr :item, :map, required: true
  attr :current, :any, required: true

  # On the rail there is no room for a second level: the icon opens a menu.
  defp rail_menu(assigns) do
    ~H"""
    <.dropdown_menu
      id={@id}
      remount_on={{@current, children(@item)}}
      class="hidden group-data-[collapsible=icon]:block"
    >
      <.dropdown_menu_trigger class="flex">
        <.sidebar_menu_button
          id={"#{@id}-button"}
          current={within?(@item, @current)}
          aria-label={@item.label}
          title={@item.label}
        >
          <.icon name={@item[:icon] || "ellipsis"} />
        </.sidebar_menu_button>
      </.dropdown_menu_trigger>
      <.dropdown_menu_content side="right" align="start" class="min-w-48">
        <.dropdown_menu_label>{@item.label}</.dropdown_menu_label>
        <.dropdown_menu_item :for={child <- children(@item)} {to(child)}>
          {child.label}
          <.icon :if={child.id == @current} name="check" class="ms-auto" />
        </.dropdown_menu_item>
      </.dropdown_menu_content>
    </.dropdown_menu>
    """
  end

  defp within?(item, current), do: Enum.any?(children(item), &(&1.id == current))

  defp to(item), do: for(k <- [:navigate, :patch, :href], v = item[k], do: {k, v})

  defp touch, do: @touch

  @doc "A search field at the top of a sidebar. It hides on the icon rail."
  attr :id, :string, required: true
  attr :value, :string, default: ""
  attr :on_search, :any, default: nil, doc: "The form's `phx-change`. Sends `q`."
  attr :target, :any, default: nil, doc: "`phx-target` for `on_search`."
  attr :label, :string, default: nil, doc: "Its name. Defaults to \"Search\"."
  attr :class, :any, default: nil

  def sidebar_search(assigns) do
    ~H"""
    <form
      id={@id}
      role="search"
      phx-change={@on_search}
      phx-submit={@on_search}
      phx-target={@target}
      class={cn(["relative group-data-[collapsible=icon]:hidden", @class])}
    >
      <.icon
        name="search"
        class="pointer-events-none absolute start-2.5 top-1/2 -translate-y-1/2 text-muted-foreground"
      />
      <.input
        id={"#{@id}-q"}
        type="search"
        name="q"
        value={@value}
        autocomplete="off"
        aria-label={@label || dgettext("moja_ui", "Search")}
        placeholder={@label || dgettext("moja_ui", "Search")}
        phx-debounce="150"
        class="h-8 bg-background ps-8 shadow-none max-md:h-10"
      />
    </form>
    """
  end

  @doc "Placeholder rows while a menu loads."
  attr :rows, :integer, default: 6

  def nav_skeleton(assigns) do
    ~H"""
    <.sidebar_group aria-busy="true">
      <span role="status" class="sr-only">{dgettext("moja_ui", "Loading")}</span>
      <.sidebar_menu_skeleton :for={n <- 1..@rows} show_icon width={"#{45 + rem(n * 23, 40)}%"} />
    </.sidebar_group>
    """
  end
end
