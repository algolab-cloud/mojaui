defmodule MojaUI.Examples.SidebarIcons.Server do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SidebarIcons
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon
  import MojaUI.Components.Button

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "The server collapses it")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, open: true)}

  @impl true
  def handle_event("open_change", %{"open" => open}, socket),
    do: {:noreply, assign(socket, open: open)}

  def handle_event("server_toggle", _params, socket),
    do: {:noreply, update(socket, :open, &(!&1))}

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :page, assigns[:query]["page"] || "overview")

    ~H"""
    <div id={@id} class="relative h-160 w-full transform-gpu overflow-hidden rounded-xl border">
      <.sidebar_icons
        id={"#{@id}-app"}
        current={@page}
        brand={dgettext("examples", "Workspace")}
        brand_note={dgettext("examples", "Main branch")}
        user={user()}
        items={items()}
        open={@open}
        on_open_change="open_change"
        target={@myself}
        shortcut={false}
        cookie={false}
        class="h-full min-h-0 [&>main]:overflow-auto"
        sidebar_class="absolute h-full"
      >
        <:account_menu>
          <.dropdown_menu_item patch="?page=settings">
            <.icon name="settings" />{dgettext("examples", "Settings")}
          </.dropdown_menu_item>
          <.dropdown_menu_item>
            <.icon name="log-out" />{dgettext("examples", "Sign out")}
          </.dropdown_menu_item>
        </:account_menu>
        <:actions>
          <.button
            id={"#{@id}-server"}
            variant="outline"
            size="sm"
            phx-click="server_toggle"
            phx-target={@myself}
          >
            {if @open, do: dgettext("examples", "Collapse"), else: dgettext("examples", "Expand")}
          </.button>
        </:actions>
        <p class="text-sm text-muted-foreground">{dgettext("examples", "The page goes here.")}</p>
        <dl class="max-w-md divide-y text-sm">
          <div class="flex justify-between gap-4 py-2">
            <dt class="text-muted-foreground">{dgettext("examples", "Open orders")}</dt>
            <dd class="font-medium tabular-nums">12</dd>
          </div>
          <div class="flex justify-between gap-4 py-2">
            <dt class="text-muted-foreground">{dgettext("examples", "Unread messages")}</dt>
            <dd class="font-medium tabular-nums">5</dd>
          </div>
        </dl>
      </.sidebar_icons>
    </div>
    """
  end

  defp user, do: %{name: dgettext("examples", "Alex Morgan"), email: "alex@example.com"}

  defp items do
    [
      %{
        id: "overview",
        label: dgettext("examples", "Overview"),
        icon: "layout-dashboard",
        patch: "?page=overview"
      },
      %{
        id: "orders",
        label: dgettext("examples", "Orders"),
        icon: "list-checks",
        patch: "?page=orders",
        count: 3
      },
      %{
        id: "customers",
        label: dgettext("examples", "Customers"),
        icon: "users",
        patch: "?page=customers"
      },
      %{
        id: "messages",
        label: dgettext("examples", "Messages"),
        icon: "mail",
        patch: "?page=messages",
        count: 5
      },
      %{
        id: "reports",
        label: dgettext("examples", "Reports"),
        icon: "scroll-text",
        patch: "?page=reports"
      }
    ]
  end
end
