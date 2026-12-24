defmodule MojaUI.Examples.SidebarGrouped.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.SidebarGrouped
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.Icon

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Groups that open and close")

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :page, assigns[:query]["page"] || "overview")

    ~H"""
    <div id={@id} class="relative h-160 w-full transform-gpu overflow-hidden rounded-xl border">
      <.sidebar_grouped
        id={"#{@id}-app"}
        current={@page}
        brand={dgettext("examples", "Workspace")}
        brand_note={dgettext("examples", "Main branch")}
        user={user()}
        groups={groups()}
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
        <div aria-hidden="true" class="grid gap-4 md:grid-cols-3">
          <div :for={_ <- 1..3} class="aspect-video rounded-xl bg-muted/60"></div>
        </div>
        <div aria-hidden="true" class="h-80 rounded-xl bg-muted/60"></div>
      </.sidebar_grouped>
    </div>
    """
  end

  defp user, do: %{name: dgettext("examples", "Alex Morgan"), email: "alex@example.com"}

  defp groups do
    [
      %{
        id: "work",
        label: dgettext("examples", "Work"),
        items: [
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
          }
        ]
      },
      %{
        id: "talk",
        label: dgettext("examples", "Talk"),
        items: [
          %{
            id: "calls",
            label: dgettext("examples", "Calls"),
            icon: "phone",
            patch: "?page=calls"
          },
          %{
            id: "messages",
            label: dgettext("examples", "Messages"),
            icon: "mail",
            patch: "?page=messages",
            count: 5
          }
        ]
      },
      %{
        id: "account",
        label: dgettext("examples", "Account"),
        open: false,
        items: [
          %{
            id: "team",
            label: dgettext("examples", "Team"),
            icon: "contact",
            patch: "?page=team"
          },
          %{
            id: "billing",
            label: dgettext("examples", "Billing"),
            icon: "credit-card",
            patch: "?page=billing"
          },
          %{
            id: "settings",
            label: dgettext("examples", "Settings"),
            icon: "settings",
            patch: "?page=settings"
          }
        ]
      }
    ]
  end
end
