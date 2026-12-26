defmodule MojaUI.Examples.Sidebar.App do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Sidebar
  import MojaUI.Components.Badge
  import MojaUI.Components.Button
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon
  import MojaUI.Components.Separator

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "App sidebar")

  @impl MojaUIDocs.Example
  def description,
    do:
      dgettext(
        "examples",
        "A whole app shell: grouped links with counts, an icon rail, a user menu, and a sheet on the phone."
      )

  # An admin app's sidebar: a brand row and an organisation card at the top,
  # grouped links with counts, the current page, an icon rail, and the
  # signed-in person's menu at the bottom. On a phone it is a sheet.
  #
  # The frame stands in for the browser window: `transform-gpu` makes it the
  # box the fixed sidebar is placed in, and the sidebar takes `absolute
  # h-full` in place of `fixed h-svh`. A real app drops the frame and those
  # two classes.
  @impl true
  def mount(socket), do: {:ok, assign(socket, open: true, changes: 0, page: "overview")}

  @impl true
  def update(assigns, socket) do
    socket = assign(socket, Map.drop(assigns, [:params]))

    socket =
      case assigns do
        %{params: params} -> assign(socket, :page, page(params))
        _ -> socket
      end

    {:ok, socket}
  end

  @impl true
  def handle_event("open_change", %{"open" => open}, socket) do
    {:noreply, assign(socket, open: open, changes: socket.assigns.changes + 1)}
  end

  def handle_event("server_toggle", _params, socket) do
    {:noreply, update(socket, :open, &(!&1))}
  end

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns,
        groups: groups(),
        org_initials: "AC",
        user_initials: "AM",
        user_email: "alex@example.com"
      )

    ~H"""
    <div
      id={@id}
      class="relative h-[max(40rem,calc(100svh-3rem))] w-full transform-gpu overflow-hidden rounded-xl border"
    >
      <.sidebar_provider
        class="h-full min-h-0"
        style="--sidebar-width: 16.25rem; --sidebar: var(--background); --sidebar-accent: var(--accent);"
      >
        <.sidebar
          :let={sb}
          id="app-sidebar"
          collapsible="icon"
          open={@open}
          on_open_change="open_change"
          target={@myself}
          label={dgettext("examples", "Main menu")}
          class="absolute h-full"
        >
          <.sidebar_header class="gap-1 p-3 pb-1 group-data-[collapsible=icon]:p-2">
            <div class="flex items-center gap-2.5 px-2.5 pt-1.5 pb-2 group-data-[collapsible=icon]:hidden">
              <span class="text-lg font-semibold tracking-tight">{dgettext("examples", "Acme")}</span>
              <.badge variant="secondary" class="text-[10px] tracking-wider uppercase">
                {dgettext("examples", "Admin")}
              </.badge>
            </div>
            <div class="flex items-center gap-2.5 rounded-md border px-2.5 py-2 group-data-[collapsible=icon]:border-transparent group-data-[collapsible=icon]:p-0">
              <span class="grid size-7 shrink-0 place-items-center rounded-md bg-muted text-[11px] font-bold">
                {@org_initials}
              </span>
              <div class="min-w-0 group-data-[collapsible=icon]:hidden">
                <p class="truncate text-[13px] leading-tight font-semibold">
                  {dgettext("examples", "Acme Inc")}
                </p>
                <p class="truncate text-xs text-muted-foreground">
                  {dgettext("examples", "Business · 0700 000 100")}
                </p>
              </div>
            </div>
          </.sidebar_header>

          <.sidebar_content class="gap-0 px-1 group-data-[collapsible=icon]:px-0">
            <nav aria-label={dgettext("examples", "Main menu")} class="contents">
              <%= for {group, i} <- Enum.with_index(@groups) do %>
                <.sidebar_separator :if={i > 0} class="mx-3 my-2" />
                <.sidebar_group class="py-1">
                  <.sidebar_group_label class="text-[13px]">{group.label}</.sidebar_group_label>
                  <.sidebar_menu>
                    <.sidebar_menu_item :for={item <- group.items}>
                      <.sidebar_menu_button
                        id={"nav-#{item.id}" <> sb.suffix}
                        patch={"?page=#{item.id}"}
                        current={@page == item.id}
                        tooltip={item.label}
                        class="h-9 gap-2.5 px-2.5 text-muted-foreground hover:bg-transparent hover:text-foreground data-[active=true]:text-foreground data-[active=true]:hover:bg-sidebar-accent"
                      >
                        <.icon name={item.icon} />
                        <span>{item.label}</span>
                      </.sidebar_menu_button>
                      <.sidebar_menu_badge
                        :if={item[:count]}
                        class="top-2 end-2 font-mono text-[11px] font-normal text-muted-foreground"
                      >
                        {item.count}
                      </.sidebar_menu_badge>
                    </.sidebar_menu_item>
                  </.sidebar_menu>
                </.sidebar_group>
              <% end %>
            </nav>
          </.sidebar_content>

          <.sidebar_footer class="mx-3 border-t border-sidebar-border px-0 pt-2 group-data-[collapsible=icon]:mx-2">
            <.sidebar_menu>
              <.sidebar_menu_item>
                <.dropdown_menu id={"user-menu" <> sb.suffix} class="block w-full">
                  <.dropdown_menu_trigger class="flex w-full">
                    <.sidebar_menu_button
                      id={"user-button" <> sb.suffix}
                      size="lg"
                      class="gap-2.5 px-2"
                    >
                      <span class="grid size-7 shrink-0 place-items-center rounded-full bg-muted text-[11px] font-semibold">
                        {@user_initials}
                      </span>
                      <span class="grid min-w-0 flex-1 text-start leading-tight">
                        <span class="truncate text-[13px] font-medium">
                          {dgettext("examples", "Alex Morgan")}
                        </span>
                        <span class="truncate text-xs text-muted-foreground">{@user_email}</span>
                      </span>
                      <.icon name="chevrons-up-down" class="ms-auto size-3.5" />
                    </.sidebar_menu_button>
                  </.dropdown_menu_trigger>
                  <.dropdown_menu_content side="top" class="w-56">
                    <.dropdown_menu_label class="text-xs font-normal text-muted-foreground">
                      {@user_email}
                    </.dropdown_menu_label>
                    <.dropdown_menu_item patch="?page=settings">
                      <.icon name="settings" />{dgettext("examples", "Settings")}
                    </.dropdown_menu_item>
                    <.dropdown_menu_item>
                      <.icon name="log-out" />{dgettext("examples", "Log out")}
                    </.dropdown_menu_item>
                  </.dropdown_menu_content>
                </.dropdown_menu>
              </.sidebar_menu_item>
            </.sidebar_menu>
          </.sidebar_footer>
          <.sidebar_rail />
        </.sidebar>

        <.sidebar_inset tag="div" class="min-w-0">
          <header class="flex h-14 shrink-0 items-center gap-2 border-b px-4">
            <.sidebar_trigger for="app-sidebar" class="-ms-1" />
            <.separator orientation="vertical" class="me-2 max-h-4" />
            <h2 id="app-page-title" class="text-sm font-medium">{page_label(@page)}</h2>
            <.button
              id="app-server-toggle"
              variant="outline"
              size="sm"
              class="ms-auto"
              phx-click="server_toggle"
              phx-target={@myself}
            >
              {if @open,
                do: dgettext("examples", "Collapse from the server"),
                else: dgettext("examples", "Expand from the server")}
            </.button>
          </header>
          <div class="flex flex-1 flex-col gap-4 p-4">
            <p id="app-state" class="text-sm text-muted-foreground" data-changes={@changes}>
              {if @open,
                do: dgettext("examples", "The server has it expanded."),
                else: dgettext("examples", "The server has it collapsed.")}
            </p>
            <div class="grid gap-4 sm:grid-cols-3">
              <div class="aspect-video rounded-xl bg-muted/50"></div>
              <div class="aspect-video rounded-xl bg-muted/50"></div>
              <div class="aspect-video rounded-xl bg-muted/50"></div>
            </div>
            <div class="min-h-40 flex-1 rounded-xl bg-muted/50"></div>
          </div>
        </.sidebar_inset>
      </.sidebar_provider>
    </div>
    """
  end

  defp groups do
    [
      %{
        label: dgettext("examples", "Operations"),
        items: [
          %{id: "overview", icon: "layout-dashboard", label: dgettext("examples", "Overview")},
          %{id: "calls", icon: "phone", label: dgettext("examples", "Calls")},
          %{id: "tasks", icon: "list-checks", label: dgettext("examples", "Tasks"), count: 3},
          %{id: "contacts", icon: "contact", label: dgettext("examples", "Contacts")}
        ]
      },
      %{
        label: dgettext("examples", "Setup"),
        items: [
          %{id: "routes", icon: "route", label: dgettext("examples", "Numbers and routes")},
          %{id: "team", icon: "users", label: dgettext("examples", "Team")},
          %{id: "assistant", icon: "bot", label: dgettext("examples", "AI assistant")}
        ]
      },
      %{
        label: dgettext("examples", "Account"),
        items: [
          %{id: "billing", icon: "credit-card", label: dgettext("examples", "Usage and billing")},
          %{id: "audit", icon: "scroll-text", label: dgettext("examples", "Audit log")},
          %{id: "settings", icon: "settings", label: dgettext("examples", "Settings")}
        ]
      }
    ]
  end

  @pages ~w(overview calls tasks contacts routes team assistant billing audit settings)

  defp page(%{"page" => p}) when p in @pages, do: p
  defp page(_params), do: "overview"

  defp page_label(page) do
    groups()
    |> Enum.flat_map(& &1.items)
    |> Enum.find_value(&(&1.id == page && &1.label))
  end
end
