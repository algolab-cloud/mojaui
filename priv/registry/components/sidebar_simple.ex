defmodule MojaUI.Components.SidebarSimple do
  @moduledoc """
  An app's page with a sidebar, a header with a breadcrumb and an account menu.

  A block. It is made of `sidebar`, `breadcrumb`, `dropdown_menu` and `avatar`.
  From 768 px the sidebar sits beside the page and `sidebar_trigger` moves it
  off; below that it is a sheet. The host gives the items, the current one and
  the person signed in, and answers the links.

      <.sidebar_simple id="app" brand="Workspace" items={@items} current={@page} user={@user}>
        <:account_menu>
          <.dropdown_menu_item href="/sign-out">Sign out</.dropdown_menu_item>
        </:account_menu>
        …the page…
      </.sidebar_simple>

  `sidebar_grouped`, `sidebar_icons` and `sidebar_floating` use the same frame,
  `sidebar_layout`, and the same menu, `sidebar_nav`.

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

  import MojaUI.Components.Avatar
  import MojaUI.Components.Breadcrumb
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon, only: [icon: 1]
  import MojaUI.Components.Separator, only: [separator: 1]
  import MojaUI.Components.Sidebar

  @moja_ui_name "sidebar_simple"

  # 40 px to touch on a phone, where the menu is in a sheet.
  @button "max-md:h-10"
  # `sidebar_menu_badge` places itself by the button's size, so the taller row
  # needs the same condition to win.
  @badge "max-md:peer-data-[size=default]/menu-button:top-2.5"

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

  attr :page_tag, :string,
    default: "main",
    values: ~w(main div),
    doc: "`div` inside a layout that has a `<main>` already: a page may hold only one."

  attr :class, :any, default: nil, doc: "Merged into the classes of the whole block."
  attr :rest, :global

  slot :account_menu, doc: "`dropdown_menu_item`s of the account button."
  slot :actions, doc: "Buttons at the end of the header."
  slot :inner_block, required: true, doc: "The page."

  def sidebar_simple(assigns) do
    ~H"""
    <.sidebar_layout {layout(assigns)}>
      <:nav :let={sb}>
        <.sidebar_nav id={@id} items={@items} current={@current} sb={sb} />
      </:nav>
      {render_slot(@inner_block)}
    </.sidebar_layout>
    """
  end

  @layout ~w(id brand brand_note brand_icon user breadcrumb open on_open_change target cookie shortcut label sidebar_class page_tag class rest account_menu actions)a

  @doc false
  # What a sidebar block passes on to `sidebar_layout`, with the default path.
  def layout(assigns, items \\ nil) do
    items = items || assigns.items

    assigns
    |> Map.take(@layout)
    |> Map.put(:breadcrumb, assigns.breadcrumb || path(items, assigns.current))
  end

  defp path(items, current) do
    case Enum.find(items, &(&1.id == current)) do
      nil -> []
      item -> [%{label: item.label}]
    end
  end

  @doc "The frame: the sidebar, and the page with its header."
  attr :collapsible, :string, default: "offcanvas", values: ~w(offcanvas icon)
  attr :variant, :string, default: "sidebar", values: ~w(sidebar floating inset)
  attr :rail, :boolean, default: false, doc: "A strip on the sidebar's edge that toggles it."
  attr :landmark, :boolean, default: true, doc: "`false` when the menu names its own `<nav>`."
  attr :width, :string, default: nil, doc: "The sidebar's width, if not 16rem."

  attr :id, :string,
    required: true,
    doc: "Part ids are derived from it. The sidebar is `<id>-sidebar`."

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

  attr :page_tag, :string,
    default: "main",
    values: ~w(main div),
    doc: "`div` inside a layout that has a `<main>` already: a page may hold only one."

  attr :class, :any, default: nil, doc: "Merged into the classes of the whole block."
  attr :rest, :global

  slot :account_menu, doc: "`dropdown_menu_item`s of the account button."
  slot :actions, doc: "Buttons at the end of the header."
  slot :inner_block, required: true, doc: "The page."

  slot :beside, doc: "What stands after the page, such as a second sidebar."

  slot :head,
    doc:
      "The top of the sidebar, in place of `brand`. `:let` gives the sidebar's `%{mobile, suffix}`."

  slot :foot,
    doc:
      "Above the account button, at the bottom. `:let` gives the sidebar's `%{mobile, suffix}`."

  slot :nav, required: true, doc: "The menu. `:let` gives the sidebar's `%{mobile, suffix}`."

  def sidebar_layout(assigns) do
    ~H"""
    <.sidebar_provider class={@class} style={@width && "--sidebar-width: #{@width};"} {@rest}>
      <.sidebar
        :let={sb}
        id={"#{@id}-sidebar"}
        collapsible={@collapsible}
        variant={@variant}
        open={@open}
        on_open_change={@on_open_change}
        target={@target}
        cookie={@cookie}
        shortcut={@shortcut}
        label={@label || dgettext("moja_ui", "Main menu")}
        class={@sidebar_class}
      >
        <.sidebar_header :if={@head != []}>{render_slot(@head, sb)}</.sidebar_header>
        <.sidebar_header :if={@brand && @head == []}>
          <.sidebar_brand name={@brand} note={@brand_note} icon={@brand_icon} />
        </.sidebar_header>
        <.sidebar_content>
          <nav
            :if={@landmark}
            aria-label={@label || dgettext("moja_ui", "Main menu")}
            class="contents"
          >
            {render_slot(@nav, sb)}
          </nav>
          {if !@landmark, do: render_slot(@nav, sb)}
        </.sidebar_content>
        <.sidebar_footer :if={@user || @foot != []}>
          {render_slot(@foot, sb)}
          <.account_menu :if={@user} id={"#{@id}-account" <> sb.suffix} user={@user}>
            {render_slot(@account_menu)}
          </.account_menu>
        </.sidebar_footer>
        <.sidebar_rail :if={@rail} />
      </.sidebar>

      <.sidebar_inset tag={@page_tag} class="min-w-0">
        <header class="flex min-h-14 shrink-0 items-center gap-2 border-b px-4">
          <.sidebar_trigger for={"#{@id}-sidebar"} class="-ms-1 max-md:size-10" />
          <.separator
            :if={@breadcrumb not in [nil, []]}
            orientation="vertical"
            class="me-2 max-h-4"
          />
          <.page_path :if={@breadcrumb not in [nil, []]} items={@breadcrumb} />
          <div :if={@actions != []} class="ms-auto flex shrink-0 items-center gap-2">
            {render_slot(@actions)}
          </div>
        </header>
        <div data-slot="page" class="flex min-w-0 flex-1 flex-col gap-6 p-4 md:p-6">
          {render_slot(@inner_block)}
        </div>
      </.sidebar_inset>
      {render_slot(@beside)}
    </.sidebar_provider>
    """
  end

  @doc "The app's mark, its name and a small line under it."
  attr :name, :string, required: true
  attr :note, :string, default: nil
  attr :icon, :string, default: "layout-dashboard"

  def sidebar_brand(assigns) do
    ~H"""
    <div data-slot="sidebar-brand" class="flex h-10 items-center gap-2 overflow-hidden">
      <span class="grid size-8 shrink-0 place-items-center rounded-md bg-sidebar-primary text-sidebar-primary-foreground group-data-[collapsible=icon]:mx-auto">
        <.icon name={@icon} />
      </span>
      <span class="grid min-w-0 flex-1 leading-tight group-data-[collapsible=icon]:hidden">
        <span class="truncate text-sm font-semibold">{@name}</span>
        <span :if={@note} class="truncate text-xs text-muted-foreground">{@note}</span>
      </span>
    </div>
    """
  end

  @doc "The path in the header. On a phone only the current page shows."
  attr :items, :list, required: true, doc: "As `breadcrumb` of the block."

  def page_path(assigns) do
    assigns = assign(assigns, :last, length(assigns.items) - 1)

    ~H"""
    <.breadcrumb class="min-w-0">
      <.breadcrumb_list class="flex-nowrap">
        <%= for {item, i} <- Enum.with_index(@items) do %>
          <.breadcrumb_separator :if={i > 0} class="max-sm:hidden" />
          <.breadcrumb_item class={if(i < @last, do: "max-sm:hidden", else: "min-w-0")}>
            <.breadcrumb_page :if={i == @last} class="truncate">{item.label}</.breadcrumb_page>
            <span :if={i < @last && !linked?(item)}>{item.label}</span>
            <.breadcrumb_link
              :if={i < @last && linked?(item)}
              navigate={item[:navigate]}
              patch={item[:patch]}
              href={item[:href]}
            >
              {item.label}
            </.breadcrumb_link>
          </.breadcrumb_item>
        <% end %>
      </.breadcrumb_list>
    </.breadcrumb>
    """
  end

  defp linked?(item), do: item[:navigate] || item[:patch] || item[:href]

  @doc "The person signed in, as a button that opens their menu."
  attr :id, :string, required: true
  attr :user, :map, required: true
  slot :inner_block

  def account_menu(assigns) do
    ~H"""
    <.sidebar_menu>
      <.sidebar_menu_item>
        <.dropdown_menu id={@id} class="block w-full">
          <.dropdown_menu_trigger class="flex w-full">
            <.sidebar_menu_button id={"#{@id}-button"} size="lg">
              <.avatar class="size-8" aria-hidden="true">
                <.avatar_fallback class="text-xs">{initials(@user.name)}</.avatar_fallback>
              </.avatar>
              <span class="grid min-w-0 flex-1 text-start leading-tight">
                <span class="truncate text-sm font-medium">{@user.name}</span>
                <span class="truncate text-xs text-muted-foreground">{@user[:email]}</span>
              </span>
              <.icon name="chevrons-up-down" class="ms-auto" />
            </.sidebar_menu_button>
          </.dropdown_menu_trigger>
          <.dropdown_menu_content side="top" class="w-56">
            <.dropdown_menu_label class="truncate text-xs font-normal text-muted-foreground">
              {@user[:email] || @user.name}
            </.dropdown_menu_label>
            {render_slot(@inner_block)}
          </.dropdown_menu_content>
        </.dropdown_menu>
      </.sidebar_menu_item>
    </.sidebar_menu>
    """
  end

  defp initials(name) do
    name |> String.split() |> Enum.take(2) |> Enum.map_join(&String.first/1) |> String.upcase()
  end

  @doc "One list of the menu."
  attr :id, :string, required: true
  attr :items, :list, required: true
  attr :current, :any, default: nil
  attr :sb, :map, required: true, doc: "What the `sidebar`'s `:let` gives."
  attr :tooltips, :boolean, default: false, doc: "Each item's name beside it on the icon rail."
  attr :grouped, :boolean, default: false, doc: "Inside a group of its own already."

  def sidebar_nav(%{grouped: false} = assigns) do
    ~H"""
    <.sidebar_group>
      <.sidebar_nav {%{assigns | grouped: true}} />
    </.sidebar_group>
    """
  end

  def sidebar_nav(assigns) do
    assigns = assign(assigns, button: @button, badge: @badge)

    ~H"""
    <.sidebar_menu>
      <.sidebar_menu_item :for={item <- @items}>
        <.sidebar_menu_button
          id={"#{@id}-nav-#{item.id}" <> @sb.suffix}
          navigate={item[:navigate]}
          patch={item[:patch]}
          href={item[:href]}
          current={item.id == @current}
          tooltip={if @tooltips, do: item.label}
          class={@button}
        >
          <.icon :if={item[:icon]} name={item.icon} />
          <span>{item.label}</span>
        </.sidebar_menu_button>
        <.sidebar_menu_badge :if={item[:count]} class={@badge}>{item.count}</.sidebar_menu_badge>
      </.sidebar_menu_item>
    </.sidebar_menu>
    """
  end
end
